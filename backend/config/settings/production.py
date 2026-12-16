"""Production: HTTPS only, strict hosts, mandatory strong secret."""

from django.core.exceptions import ImproperlyConfigured

from .base import *  # noqa: F403
from .base import (
    ALLOWED_HOSTS,
    JWT_KEY_ID,
    JWT_PRIVATE_KEY_B64,
    OTP_PEPPER,
    PII_HASH_KEY,
    PUSH_PROVIDER,
    SECRET_KEY,
    SMS_PROVIDER,
    env,
)

DEBUG = False

if len(SECRET_KEY) < 50:
    raise ImproperlyConfigured("DJANGO_SECRET_KEY must be set (>= 50 characters).")
if not ALLOWED_HOSTS:
    raise ImproperlyConfigured("DJANGO_ALLOWED_HOSTS must be set.")
if not JWT_KEY_ID or not JWT_PRIVATE_KEY_B64:
    raise ImproperlyConfigured("JWT_KEY_ID and JWT_PRIVATE_KEY_B64 must be set.")
if len(OTP_PEPPER) < 32 or len(PII_HASH_KEY) < 32 or OTP_PEPPER == PII_HASH_KEY:
    raise ImproperlyConfigured("OTP_PEPPER and PII_HASH_KEY must be distinct, >= 32 characters.")
# Development/test providers print or keep codes in memory: never here.
if SMS_PROVIDER not in ("disabled",) or PUSH_PROVIDER not in ("disabled",):
    raise ImproperlyConfigured("Only approved SMS/push providers may be used outside dev.")

SECURE_SSL_REDIRECT = True
SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
SECURE_HSTS_SECONDS = env.int("SECURE_HSTS_SECONDS", default=31536000)
SECURE_HSTS_INCLUDE_SUBDOMAINS = True
SECURE_HSTS_PRELOAD = False  # enable only after the domain is confirmed
SESSION_COOKIE_SECURE = True
CSRF_COOKIE_SECURE = True
CSRF_TRUSTED_ORIGINS = env.list("CSRF_TRUSTED_ORIGINS", default=[])
# Health checks are served over the internal network without the redirect.
SECURE_REDIRECT_EXEMPT = [r"^api/v1/health/"]
