"""`/api/v1/auth/*` and `/api/v1/me*` (docs/API_SPECIFICATION.md §2.1)."""

from typing import ClassVar

from django.conf import settings
from django.utils import timezone
from drf_spectacular.utils import OpenApiResponse, extend_schema, inline_serializer
from rest_framework import serializers, status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.audit import services as audit
from apps.core.exceptions import ApiError
from apps.core.throttling import IpThrottle, OtpRequestThrottle, UserScopedThrottle

from ..authentication import JWTAuthentication
from ..models import Device, OtpPurpose
from ..permissions import IsGuestOrLearner, IsLearner, IsLearnerAnyStatus
from ..services import accounts, otp, tokens
from ..services.crypto import phone_hash
from ..sms import SmsUnavailable
from . import serializers as s

PROBLEM = OpenApiResponse(description="RFC 9457 problem details")


class PublicView(APIView):
    authentication_classes: ClassVar[list] = []
    permission_classes: ClassVar[list] = [AllowAny]
    throttle_classes: ClassVar[list] = [IpThrottle]


class AuthedView(APIView):
    authentication_classes: ClassVar[list] = [JWTAuthentication]
    throttle_classes: ClassVar[list] = [UserScopedThrottle]


def _invalid_credentials():
    return ApiError(401, "invalid_credentials", "Code or token is not valid.")


class GuestView(PublicView):
    throttle_scope = "guest_create"

    @extend_schema(request=s.GuestSerializer, responses={201: s.TokenPairSerializer, 400: PROBLEM})
    def post(self, request):
        ser = s.GuestSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        pair = accounts.create_guest(
            ser.validated_data["device"], lang=ser.validated_data["lang"], request=request
        )
        return Response(pair.as_dict(), status=201)


class OtpRequestView(PublicView):
    throttle_classes: ClassVar[list] = []  # checked after validation (needs the phone)

    @extend_schema(
        request=s.OtpRequestSerializer,
        responses={202: s.OtpChallengeSerializer, 400: PROBLEM, 429: PROBLEM, 503: PROBLEM},
    )
    def post(self, request):
        ser = s.OtpRequestSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        phone = ser.validated_data["phone"]
        request.phone_hash_for_throttle = phone_hash(phone)
        self.throttle_classes = [OtpRequestThrottle]
        self.check_throttles(request)
        try:
            ch = otp.create_challenge(
                phone,
                lang=ser.validated_data["lang"],
                ip_hash=audit.hash_ip(audit.client_ip(request)),
            )
        except SmsUnavailable:
            raise ApiError(503, "sms_unavailable", "SMS delivery is not available.") from None
        # Same answer whether or not the phone has an account.
        return Response(
            {
                "challenge_id": str(ch.id),
                "expires_in": settings.OTP_TTL,
                "code_length": settings.OTP_LENGTH,
            },
            status=202,
        )


class OtpVerifyView(PublicView):
    throttle_scope = "otp_verify_ip"

    @extend_schema(
        request=s.OtpVerifySerializer,
        responses={200: s.TokenPairSerializer, 400: PROBLEM, 401: PROBLEM},
    )
    def post(self, request):
        ser = s.OtpVerifySerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        d = ser.validated_data
        try:
            otp.verify(
                d["challenge_id"], d["code"], purpose=OtpPurpose.LOGIN, phone_e164=d["phone"]
            )
        except otp.OtpInvalid:
            audit.record(
                "auth.otp_failed",
                request=request,
                target_type="otp_challenge",
                target_id=d["challenge_id"],
            )
            raise _invalid_credentials() from None
        guest = accounts.guest_from_refresh(d.get("guest_refresh_token"))
        try:
            pair, _user, created = accounts.sign_in_with_phone(
                d["phone"], d["device"], lang=d["lang"], guest=guest, request=request
            )
        except tokens.TokenError:
            raise _invalid_credentials() from None
        return Response({**pair.as_dict(), "new_account": created})


class RefreshView(PublicView):
    throttle_scope = "refresh"

    @extend_schema(
        request=s.RefreshSerializer, responses={200: s.TokenPairSerializer, 401: PROBLEM}
    )
    def post(self, request):
        ser = s.RefreshSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        try:
            pair = tokens.rotate(ser.validated_data["refresh_token"], request=request)
        except tokens.TokenError:
            raise _invalid_credentials() from None
        return Response(pair.as_dict())


class LogoutView(AuthedView):
    permission_classes: ClassVar[list] = [IsGuestOrLearner]

    @extend_schema(request=None, responses={204: None})
    def post(self, request):
        accounts.logout(request.user, request.device.id, request=request)
        return Response(status=204)


class MeView(AuthedView):
    permission_classes: ClassVar[list] = [IsLearnerAnyStatus]

    @extend_schema(responses={200: s.MeSerializer})
    def get(self, request):
        return Response(s.MeSerializer(request.user).data)

    @extend_schema(request=s.MeUpdateSerializer, responses={200: s.MeSerializer})
    def patch(self, request):
        ser = s.MeUpdateSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        for k, v in ser.validated_data.items():
            setattr(request.user, k, v)
        if ser.validated_data:
            request.user.save(update_fields=list(ser.validated_data))
        return Response(s.MeSerializer(request.user).data)


class DeletionOtpView(AuthedView):
    """Send a re-authentication code to the account's own phone."""

    permission_classes: ClassVar[list] = [IsLearner]
    throttle_scope = "deletion_otp"

    @extend_schema(request=None, responses={202: s.OtpChallengeSerializer, 503: PROBLEM})
    def post(self, request):
        try:
            ch = otp.create_challenge(
                request.user.phone_e164,
                purpose=OtpPurpose.DELETION,
                user=request.user,
                lang=request.user.preferred_lang,
            )
        except SmsUnavailable:
            raise ApiError(503, "sms_unavailable", "SMS delivery is not available.") from None
        return Response(
            {
                "challenge_id": str(ch.id),
                "expires_in": settings.OTP_TTL,
                "code_length": settings.OTP_LENGTH,
            },
            status=202,
        )


class DeletionView(AuthedView):
    permission_classes: ClassVar[list] = [IsLearnerAnyStatus]

    @extend_schema(
        request=s.DeletionConfirmSerializer,
        responses={202: s.MeSerializer, 401: PROBLEM, 409: PROBLEM},
    )
    def post(self, request):
        ser = s.DeletionConfirmSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        if request.user.status != "active":
            raise ApiError(409, "deletion_already_requested")
        try:
            ch = otp.verify(
                ser.validated_data["challenge_id"],
                ser.validated_data["code"],
                purpose=OtpPurpose.DELETION,
                phone_e164=request.user.phone_e164,
            )
        except otp.OtpInvalid:
            raise _invalid_credentials() from None
        if ch.user_id != request.user.id:
            raise _invalid_credentials()
        user = accounts.request_deletion(request.user, request=request)
        return Response(s.MeSerializer(user).data, status=202)

    @extend_schema(request=None, responses={200: s.MeSerializer})
    def delete(self, request):
        return Response(
            s.MeSerializer(accounts.cancel_deletion(request.user, request=request)).data
        )


class ExportView(AuthedView):
    permission_classes: ClassVar[list] = [IsLearnerAnyStatus]
    throttle_scope = "export"

    @extend_schema(responses={200: OpenApiResponse(description="Personal data (JSON)")})
    def get(self, request):
        audit.record("account.exported", actor=request.user, request=request)
        resp = Response(accounts.export_data(request.user))
        resp["Content-Disposition"] = 'attachment; filename="pravago-export.json"'
        resp["Cache-Control"] = "no-store"
        return resp


class DeviceView(AuthedView):
    """Register this device's FCM token and reminder preference."""

    permission_classes: ClassVar[list] = [IsLearner]

    @extend_schema(
        request=s.DeviceRegisterSerializer,
        responses={
            200: inline_serializer(
                "DeviceRegistered",
                {
                    "device_id": serializers.UUIDField(),
                    "reminders_enabled": serializers.BooleanField(),
                    "reminder_hour": serializers.IntegerField(),
                },
            )
        },
    )
    def post(self, request):
        ser = s.DeviceRegisterSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        d = ser.validated_data
        dev: Device = request.device
        token = d["fcm_token"]
        if token:
            # A push token belongs to one installation: detach it elsewhere.
            Device.objects.filter(fcm_token=token).exclude(pk=dev.pk).update(fcm_token="")
        dev.fcm_token = token
        dev.fcm_token_updated_at = timezone.now()
        fields = ["fcm_token", "fcm_token_updated_at"]
        for k in ("reminders_enabled", "reminder_hour"):
            if k in d:
                setattr(dev, k, d[k])
                fields.append(k)
        dev.save(update_fields=fields)
        return Response(
            {
                "device_id": str(dev.id),
                "reminders_enabled": dev.reminders_enabled,
                "reminder_hour": dev.reminder_hour,
            },
            status=status.HTTP_200_OK,
        )
