"""Local development only. Never used by staging or production."""

from django.core.management.utils import get_random_secret_key

from apps.accounts.services.jwt_keys import generate_private_pem_b64
from config.logging import build_logging

from .base import *  # noqa: F403
from .base import LOG_LEVEL, env

DEBUG = True
# No secret in the repo: a random per-process key unless one is provided.
SECRET_KEY = env("DJANGO_SECRET_KEY", default="") or get_random_secret_key()
ALLOWED_HOSTS = env.list(
    "DJANGO_ALLOWED_HOSTS",
    default=["localhost", "127.0.0.1", "10.0.2.2", "0.0.0.0"],  # noqa: S104
)
# Throw-away per-process secrets unless provided in .env.
JWT_KEY_ID = env("JWT_KEY_ID", default="") or "dev-local"
JWT_PRIVATE_KEY_B64 = env("JWT_PRIVATE_KEY_B64", default="") or generate_private_pem_b64()
PII_HASH_KEY = env("PII_HASH_KEY", default="") or get_random_secret_key()
# Without a bot, "Telegram" login signs in one fixed development learner
# (TELEGRAM_LOGIN_PROVIDER=telegram + bot settings use the real one).
# Production refuses the fake provider.
TELEGRAM_LOGIN_PROVIDER = env("TELEGRAM_LOGIN_PROVIDER", default="fake")
TELEGRAM_REDIRECT_URI = env("TELEGRAM_REDIRECT_URI", default="uz.pravago.app.dev://telegram-login")
TELEGRAM_FAKE_DEV_SUB = "dev-learner-1"
TELEGRAM_FAKE_DEV_PHONE = "998900000001"
ALLOW_SYNTHETIC_CONTENT = True
# Placeholder AI answers at no cost; production refuses this provider.
AI_PROVIDER = env("AI_PROVIDER", default="fake")
EXPOSE_API_SCHEMA = True

LOGGING = build_logging(level=LOG_LEVEL, json=env.bool("LOG_JSON", default=False))
