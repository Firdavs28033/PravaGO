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
OTP_PEPPER = env("OTP_PEPPER", default="") or get_random_secret_key()
PII_HASH_KEY = env("PII_HASH_KEY", default="") or get_random_secret_key()
# Codes are printed to this terminal; production refuses this provider.
SMS_PROVIDER = env("SMS_PROVIDER", default="dev_console")
EXPOSE_API_SCHEMA = True

LOGGING = build_logging(level=LOG_LEVEL, json=env.bool("LOG_JSON", default=False))
