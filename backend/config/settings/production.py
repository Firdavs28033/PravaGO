"""Production: HTTPS only, strict hosts, mandatory strong secret."""

from django.core.exceptions import ImproperlyConfigured

from .base import *  # noqa: F403
from .base import (
    AI_EFFORT,
    AI_MODEL,
    AI_MONTHLY_BUDGET_USD,
    AI_PROVIDER,
    ALLOWED_HOSTS,
    ANTHROPIC_API_KEY,
    JWT_KEY_ID,
    JWT_PRIVATE_KEY_B64,
    PII_HASH_KEY,
    PUSH_PROVIDER,
    SECRET_KEY,
    TELEGRAM_CLIENT_ID,
    TELEGRAM_CLIENT_SECRET,
    TELEGRAM_LOGIN_PROVIDER,
    TELEGRAM_REDIRECT_URI,
    env,
)

DEBUG = False

if len(SECRET_KEY) < 50:
    raise ImproperlyConfigured("DJANGO_SECRET_KEY must be set (>= 50 characters).")
if not ALLOWED_HOSTS:
    raise ImproperlyConfigured("DJANGO_ALLOWED_HOSTS must be set.")
if not JWT_KEY_ID or not JWT_PRIVATE_KEY_B64:
    raise ImproperlyConfigured("JWT_KEY_ID and JWT_PRIVATE_KEY_B64 must be set.")
if len(PII_HASH_KEY) < 32:
    raise ImproperlyConfigured("PII_HASH_KEY must be >= 32 characters.")
# The fake login provider signs anyone in: development and tests only.
if TELEGRAM_LOGIN_PROVIDER not in ("disabled", "telegram"):
    raise ImproperlyConfigured("TELEGRAM_LOGIN_PROVIDER must be 'telegram' or 'disabled'.")
if TELEGRAM_LOGIN_PROVIDER == "telegram" and not (
    TELEGRAM_CLIENT_ID and TELEGRAM_CLIENT_SECRET and TELEGRAM_REDIRECT_URI
):
    raise ImproperlyConfigured("Telegram login needs client id, client secret and redirect URI.")
if PUSH_PROVIDER not in ("disabled",):
    raise ImproperlyConfigured("Only approved push providers may be used outside dev.")
# The fake AI provider writes placeholder text: development and tests only.
if AI_PROVIDER not in ("disabled", "anthropic"):
    raise ImproperlyConfigured("AI_PROVIDER must be 'anthropic' or 'disabled'.")
if AI_PROVIDER == "anthropic":
    from apps.ai_tutor.providers.anthropic import PRICES

    if AI_MODEL not in PRICES:
        raise ImproperlyConfigured(f"AI_MODEL must be one of {sorted(PRICES)}.")
    if AI_EFFORT not in ("low", "medium", "high"):
        raise ImproperlyConfigured("AI_EFFORT must be low, medium or high.")
    if not ANTHROPIC_API_KEY or AI_MONTHLY_BUDGET_USD <= 0:
        raise ImproperlyConfigured(
            "A paid AI provider needs ANTHROPIC_API_KEY and AI_MONTHLY_BUDGET_USD > 0."
        )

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
