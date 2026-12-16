from rest_framework import serializers

from apps.core.serializers import StrictSerializer

from ..models import Lang, Platform, User
from ..services import phone as phone_svc


class DeviceInfoSerializer(StrictSerializer):
    platform = serializers.ChoiceField(choices=Platform.choices)
    app_version = serializers.RegexField(r"^[0-9A-Za-z.+\-]{1,32}$")


class GuestSerializer(StrictSerializer):
    device = DeviceInfoSerializer()
    lang = serializers.ChoiceField(choices=Lang.choices, default=Lang.UZ_LATN)


class PhoneField(serializers.CharField):
    def to_internal_value(self, data):
        try:
            return phone_svc.normalize(super().to_internal_value(data))
        except phone_svc.InvalidPhone:
            raise serializers.ValidationError("Invalid phone.", code="invalid_phone") from None


class OtpRequestSerializer(StrictSerializer):
    phone = PhoneField(max_length=32)
    lang = serializers.ChoiceField(choices=Lang.choices, default=Lang.UZ_LATN)


class OtpVerifySerializer(StrictSerializer):
    challenge_id = serializers.UUIDField()
    phone = PhoneField(max_length=32)
    code = serializers.CharField(max_length=6, min_length=6)
    device = DeviceInfoSerializer()
    guest_refresh_token = serializers.CharField(max_length=200, required=False)
    lang = serializers.ChoiceField(choices=Lang.choices, default=Lang.UZ_LATN)


class RefreshSerializer(StrictSerializer):
    refresh_token = serializers.CharField(max_length=200)


class TokenPairSerializer(serializers.Serializer):
    access_token = serializers.CharField()
    refresh_token = serializers.CharField()
    token_type = serializers.CharField()
    expires_in = serializers.IntegerField()
    refresh_expires_at = serializers.DateTimeField()


class OtpChallengeSerializer(serializers.Serializer):
    challenge_id = serializers.UUIDField()
    expires_in = serializers.IntegerField()
    code_length = serializers.IntegerField()


class MeSerializer(serializers.ModelSerializer):
    phone = serializers.CharField(source="phone_e164", read_only=True)
    deletion_scheduled_for = serializers.SerializerMethodField()

    class Meta:
        model = User
        fields = [
            "id",
            "phone",
            "display_name",
            "preferred_lang",
            "region_code",
            "status",
            "deletion_scheduled_for",
            "date_joined",
        ]
        read_only_fields = ["id", "phone", "status", "deletion_scheduled_for", "date_joined"]

    def get_deletion_scheduled_for(self, obj) -> str | None:
        from ..services.accounts import deletion_due_at

        due = deletion_due_at(obj)
        return due.isoformat().replace("+00:00", "Z") if due else None


class MeUpdateSerializer(StrictSerializer):
    display_name = serializers.CharField(max_length=60, required=False, allow_blank=True)
    preferred_lang = serializers.ChoiceField(choices=Lang.choices, required=False)
    region_code = serializers.RegexField(r"^[A-Z0-9-]{0,8}$", required=False, allow_blank=True)


class DeletionConfirmSerializer(StrictSerializer):
    challenge_id = serializers.UUIDField()
    code = serializers.CharField(max_length=6, min_length=6)


class DeviceRegisterSerializer(StrictSerializer):
    fcm_token = serializers.RegexField(r"^[A-Za-z0-9:_\-]{20,4096}$", allow_blank=True)
    reminders_enabled = serializers.BooleanField(required=False)
    reminder_hour = serializers.IntegerField(min_value=0, max_value=23, required=False)
