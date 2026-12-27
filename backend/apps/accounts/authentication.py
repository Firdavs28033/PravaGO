"""DRF authentication with EdDSA access JWTs (``Authorization: Bearer``)."""

from django.utils import timezone
from drf_spectacular.extensions import OpenApiAuthenticationExtension
from rest_framework import authentication, exceptions

from .models import Device, User
from .services.tokens import TokenError, decode_access


class JWTAuthentication(authentication.BaseAuthentication):
    keyword = "Bearer"

    def authenticate(self, request):
        header = request.headers.get("Authorization", "")
        if not header:
            return None
        parts = header.split()
        if len(parts) != 2 or parts[0] != self.keyword or len(parts[1]) > 2048:
            raise exceptions.AuthenticationFailed("invalid_token")
        try:
            claims = decode_access(parts[1])
        except TokenError:
            raise exceptions.AuthenticationFailed("invalid_token") from None
        user = User.objects.filter(pk=claims["sub"]).first()
        if user is None or not user.can_sign_in:
            raise exceptions.AuthenticationFailed("invalid_token")
        device = Device.objects.filter(pk=claims["device_id"], user=user).first()
        if device is None or device.revoked_at is not None:
            raise exceptions.AuthenticationFailed("invalid_token")
        request.device = device
        # Cheap presence tracking, at most once a minute per device.
        if (timezone.now() - device.last_seen_at).total_seconds() > 60:
            Device.objects.filter(pk=device.pk).update(last_seen_at=timezone.now())
        return user, claims

    def authenticate_header(self, request):
        return self.keyword


class JWTAuthenticationScheme(OpenApiAuthenticationExtension):
    target_class = "apps.accounts.authentication.JWTAuthentication"
    name = "bearerAuth"

    def get_security_definition(self, auto_schema):
        return {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"}
