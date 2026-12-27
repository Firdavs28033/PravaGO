"""pytest settings: real PostgreSQL and Redis (local services or CI containers)."""

from django.core.management.utils import get_random_secret_key

from .base import *  # noqa: F403

DEBUG = False
SECRET_KEY = get_random_secret_key()
ALLOWED_HOSTS = ["testserver", "localhost"]
PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]  # speed only

from apps.accounts.services.jwt_keys import generate_private_pem_b64  # noqa: E402

JWT_KEY_ID = "test-1"
JWT_PRIVATE_KEY_B64 = generate_private_pem_b64()
PII_HASH_KEY = get_random_secret_key()
TELEGRAM_LOGIN_PROVIDER = "fake"
TELEGRAM_CLIENT_ID = "1234567"
TELEGRAM_REDIRECT_URI = "uz.pravago.app.dev://telegram-login"
PUSH_PROVIDER = "memory"
ALLOW_SYNTHETIC_CONTENT = True
AI_PROVIDER = "fake"
EXPOSE_API_SCHEMA = True
# Separate Redis database so tests never clobber a dev cache.
REDIS_URL = env("TEST_REDIS_URL", default="redis://localhost:6379/15")  # noqa: F405
CACHES["default"]["LOCATION"] = REDIS_URL  # noqa: F405
