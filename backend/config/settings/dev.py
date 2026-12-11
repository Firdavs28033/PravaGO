"""Local development only. Never used by staging or production."""

from django.core.management.utils import get_random_secret_key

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
LOGGING = build_logging(level=LOG_LEVEL, json=env.bool("LOG_JSON", default=False))
