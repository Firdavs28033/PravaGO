"""Shared settings. Secure by default: anything permissive lives in dev.py."""

from pathlib import Path

import environ

BASE_DIR = Path(__file__).resolve().parents[2]

env = environ.Env()
# Optional local .env (never committed; see .env.example).
environ.Env.read_env(BASE_DIR / ".env", overwrite=False)

SECRET_KEY = env("DJANGO_SECRET_KEY", default="")
DEBUG = False
ALLOWED_HOSTS: list[str] = env.list("DJANGO_ALLOWED_HOSTS", default=[])

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "rest_framework",
    "drf_spectacular",
    "django.contrib.postgres",
    "apps.core",
    "apps.accounts",
    "apps.audit",
    "apps.content",
    "apps.learning",
    "apps.notifications",
    "apps.knowledge",
    "apps.ai_tutor",
]

AUTH_USER_MODEL = "accounts.User"

MIDDLEWARE = [
    "apps.core.middleware.RequestIdMiddleware",
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "config.urls"
WSGI_APPLICATION = "config.wsgi.application"
ASGI_APPLICATION = "config.asgi.application"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

DATABASES = {
    "default": env.db(
        "DATABASE_URL",
        default="postgres://pravago@localhost:5432/pravago",
    ),
}
DATABASES["default"]["CONN_MAX_AGE"] = env.int("DB_CONN_MAX_AGE", default=60)
DATABASES["default"]["CONN_HEALTH_CHECKS"] = True

REDIS_URL = env("REDIS_URL", default="redis://localhost:6379/0")
CACHES = {
    "default": {
        "BACKEND": "django.core.cache.backends.redis.RedisCache",
        "LOCATION": REDIS_URL,
        "TIMEOUT": 300,
    }
}

AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {
        "NAME": "django.contrib.auth.password_validation.MinimumLengthValidator",
        "OPTIONS": {"min_length": 12},
    },
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

LANGUAGE_CODE = "uz"
TIME_ZONE = "Asia/Tashkent"
USE_I18N = True
USE_TZ = True

STATIC_URL = "static/"
STATIC_ROOT = BASE_DIR / "staticfiles"
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

# API: deny by default; endpoints opt in to anonymous access explicitly.
REST_FRAMEWORK = {
    "DEFAULT_PERMISSION_CLASSES": ["rest_framework.permissions.IsAuthenticated"],
    "DEFAULT_AUTHENTICATION_CLASSES": ["apps.accounts.authentication.JWTAuthentication"],
    "DEFAULT_RENDERER_CLASSES": ["rest_framework.renderers.JSONRenderer"],
    "DEFAULT_PARSER_CLASSES": ["rest_framework.parsers.JSONParser"],
    "DEFAULT_THROTTLE_CLASSES": ["apps.core.throttling.UserScopedThrottle"],
    "DEFAULT_SCHEMA_CLASS": "drf_spectacular.openapi.AutoSchema",
    "EXCEPTION_HANDLER": "apps.core.exceptions.problem_exception_handler",
    "UNAUTHENTICATED_USER": None,
}

SPECTACULAR_SETTINGS = {
    "TITLE": "PravaGO API",
    "VERSION": "1.0.0",
    "DESCRIPTION": "PravaGO REST API v1 (docs/API_SPECIFICATION.md).",
    "SERVE_INCLUDE_SCHEMA": False,
    "SCHEMA_PATH_PREFIX": r"/api/v1",
    "OAS_VERSION": "3.1.0",
    "COMPONENT_SPLIT_REQUEST": True,
    "ENUM_NAME_OVERRIDES": {"LangEnum": "apps.accounts.models.Lang"},
}
# The schema endpoint is served outside production only (API_SPECIFICATION §2.9).
EXPOSE_API_SCHEMA = env.bool("EXPOSE_API_SCHEMA", default=False)

# Rate limits (docs/API_SPECIFICATION.md §3). Counters live in Redis.
RATE_LIMITS = {
    "user": env("RATE_USER", default="300/min"),
    "anon": env("RATE_ANON", default="60/min"),
    "guest_create": env("RATE_GUEST_CREATE", default="10/hour"),
    "telegram_start": env("RATE_TELEGRAM_START_IP", default="30/hour"),
    "telegram_complete": env("RATE_TELEGRAM_COMPLETE_IP", default="30/hour"),
    "refresh": env("RATE_REFRESH", default="60/hour"),
    "sync": env("RATE_SYNC", default="60/min"),
    "ai": env("RATE_AI", default="10/min"),
    "deletion_reauth": "5/hour",
    "export": "10/hour",
}
# Number of trusted reverse proxies in front of the app (X-Forwarded-For).
NUM_PROXIES = env.int("NUM_PROXIES", default=0)

# Authentication (docs/SECURITY.md §2). Keys come from the secret manager;
# dev and test generate throw-away keys per process.
JWT_ISSUER = env("JWT_ISSUER", default="pravago")
JWT_AUDIENCE = env("JWT_AUDIENCE", default="pravago-app")
JWT_ACCESS_TTL = 15 * 60
JWT_REFRESH_TTL = 30 * 24 * 3600
JWT_KEY_ID = env("JWT_KEY_ID", default="")
JWT_PRIVATE_KEY_B64 = env("JWT_PRIVATE_KEY_B64", default="")
JWT_PREVIOUS_PUBLIC_KEYS = env("JWT_PREVIOUS_PUBLIC_KEYS", default="{}")
PII_HASH_KEY = env("PII_HASH_KEY", default="")
ACCOUNT_DELETION_GRACE_DAYS = 7
# Learners sign in with Telegram (free OIDC login; no SMS provider, PO decision
# 2026-12-17). The client secret comes from the secret manager.
TELEGRAM_LOGIN_PROVIDER = env("TELEGRAM_LOGIN_PROVIDER", default="disabled")
TELEGRAM_CLIENT_ID = env("TELEGRAM_CLIENT_ID", default="")
TELEGRAM_CLIENT_SECRET = env("TELEGRAM_CLIENT_SECRET", default="")
TELEGRAM_REDIRECT_URI = env("TELEGRAM_REDIRECT_URI", default="")
TELEGRAM_FAKE_DEV_SUB = ""
TELEGRAM_FAKE_DEV_PHONE = ""
# No paid push provider is approved yet (docs/BUDGET.md).
PUSH_PROVIDER = env("PUSH_PROVIDER", default="disabled")

# Synthetic rules and questions are for development and tests only.
ALLOW_SYNTHETIC_CONTENT = False

# AI tutor (docs/ARCHITECTURE.md §7). "disabled" until the PO approves a paid
# provider (docs/BUDGET.md): learners then get reviewed text and rule clauses.
AI_PROVIDER = env("AI_PROVIDER", default="disabled")
AI_MODEL = env("AI_MODEL", default="")
AI_EFFORT = env("AI_EFFORT", default="low")
ANTHROPIC_API_KEY = env("ANTHROPIC_API_KEY", default="")
AI_TIMEOUT_S = env.float("AI_TIMEOUT_S", default=20.0)
# Includes the model's thinking.
AI_MAX_OUTPUT_TOKENS = env.int("AI_MAX_OUTPUT_TOKENS", default=6000)
# Hard cap for all provider calls in a calendar month; 0 refuses paid calls.
AI_MONTHLY_BUDGET_USD = env.float("AI_MONTHLY_BUDGET_USD", default=0.0)
# AI answers per learner per day (docs/MONETIZATION.md §1, proposal).
AI_DAILY_QUOTA = {
    "guest": env.int("AI_DAILY_QUOTA_GUEST", default=0),
    "free": env.int("AI_DAILY_QUOTA_FREE", default=3),
}
# Smallest share of a question's words that must occur in a rule clause.
AI_MIN_CONFIDENCE = env.float("AI_MIN_CONFIDENCE", default=0.5)

# Security headers that apply everywhere (HTTPS-specific ones: production.py).
SECURE_CONTENT_TYPE_NOSNIFF = True
SECURE_REFERRER_POLICY = "same-origin"
SECURE_CROSS_ORIGIN_OPENER_POLICY = "same-origin"
X_FRAME_OPTIONS = "DENY"
SESSION_COOKIE_HTTPONLY = True
CSRF_COOKIE_HTTPONLY = True
DATA_UPLOAD_MAX_MEMORY_SIZE = 1 * 1024 * 1024

# Structured logging (structlog). JSON in production, readable in dev.
LOG_LEVEL = env("LOG_LEVEL", default="INFO")
LOG_JSON = env.bool("LOG_JSON", default=True)

from config.logging import build_logging  # noqa: E402

LOGGING = build_logging(level=LOG_LEVEL, json=LOG_JSON)
