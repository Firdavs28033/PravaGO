"""Guards on the settings split: production must fail closed."""

import importlib
import sys

import pytest
from django.conf import settings
from django.core.exceptions import ImproperlyConfigured

STRONG_KEY = "k" * 20 + "Q9x!" * 10  # test-only value, not a real secret


def _prod_env(**over):
    from apps.accounts.services.jwt_keys import generate_private_pem_b64

    env = {
        "DJANGO_SECRET_KEY": STRONG_KEY,
        "DJANGO_ALLOWED_HOSTS": "api.example.uz",
        "JWT_KEY_ID": "jwt-test",
        "JWT_PRIVATE_KEY_B64": generate_private_pem_b64(),
        "PII_HASH_KEY": "h" * 40,
    }
    env.update(over)
    return {k: v for k, v in env.items() if v is not None}


_ENV_KEYS = [
    "DJANGO_SECRET_KEY",
    "DJANGO_ALLOWED_HOSTS",
    "JWT_KEY_ID",
    "JWT_PRIVATE_KEY_B64",
    "PII_HASH_KEY",
    "PUSH_PROVIDER",
    "TELEGRAM_LOGIN_PROVIDER",
    "TELEGRAM_CLIENT_ID",
    "TELEGRAM_CLIENT_SECRET",
    "TELEGRAM_REDIRECT_URI",
    "AI_PROVIDER",
    "AI_MODEL",
    "AI_EFFORT",
    "ANTHROPIC_API_KEY",
    "AI_MONTHLY_BUDGET_USD",
]


def _load_production(monkeypatch, **env):
    for k in _ENV_KEYS:
        monkeypatch.delenv(k, raising=False)
    for k, v in env.items():
        monkeypatch.setenv(k, v)
    for mod in ["config.settings.production", "config.settings.base"]:
        sys.modules.pop(mod, None)
    return importlib.import_module("config.settings.production")


def test_production_refuses_missing_secret(monkeypatch):
    with pytest.raises(ImproperlyConfigured):
        _load_production(monkeypatch, **_prod_env(DJANGO_SECRET_KEY=None))


def test_production_refuses_missing_hosts(monkeypatch):
    with pytest.raises(ImproperlyConfigured):
        _load_production(monkeypatch, **_prod_env(DJANGO_ALLOWED_HOSTS=None))


@pytest.mark.parametrize(
    "over",
    [
        {"JWT_PRIVATE_KEY_B64": None},
        {"JWT_KEY_ID": None},
        {"PII_HASH_KEY": None},
        {"PII_HASH_KEY": "short"},
        {"TELEGRAM_LOGIN_PROVIDER": "fake"},
        {"TELEGRAM_LOGIN_PROVIDER": "telegram"},  # without client id/secret/redirect
        {
            "TELEGRAM_LOGIN_PROVIDER": "telegram",
            "TELEGRAM_CLIENT_ID": "123",
            "TELEGRAM_REDIRECT_URI": "uz.pravago.app://telegram-login",
        },  # without the client secret
        {"PUSH_PROVIDER": "memory"},
    ],
)
def test_production_refuses_weak_auth_configuration(monkeypatch, over):
    with pytest.raises(ImproperlyConfigured):
        _load_production(monkeypatch, **_prod_env(**over))


def test_production_accepts_configured_telegram_login(monkeypatch):
    prod = _load_production(
        monkeypatch,
        **_prod_env(
            TELEGRAM_LOGIN_PROVIDER="telegram",
            TELEGRAM_CLIENT_ID="123",
            TELEGRAM_CLIENT_SECRET="c" * 30,
            TELEGRAM_REDIRECT_URI="uz.pravago.app://telegram-login",
        ),
    )
    assert prod.TELEGRAM_LOGIN_PROVIDER == "telegram"


_AI = {
    "AI_PROVIDER": "anthropic",
    "AI_MODEL": "claude-haiku-5-5",
    "ANTHROPIC_API_KEY": "test-only",
    "AI_MONTHLY_BUDGET_USD": "10",
}


@pytest.mark.parametrize(
    "over",
    [
        {"AI_PROVIDER": "fake"},
        {**_AI, "ANTHROPIC_API_KEY": ""},
        {**_AI, "AI_MONTHLY_BUDGET_USD": "0"},
        {**_AI, "AI_MODEL": "unknown-model"},
        {**_AI, "AI_EFFORT": "max"},
    ],
)
def test_production_refuses_unsafe_ai_configuration(monkeypatch, over):
    with pytest.raises(ImproperlyConfigured):
        _load_production(monkeypatch, **_prod_env(**over))


def test_ai_is_off_in_production_unless_configured(monkeypatch):
    s = _load_production(monkeypatch, **_prod_env())
    assert s.AI_PROVIDER == "disabled" and s.ALLOW_SYNTHETIC_CONTENT is False
    assert _load_production(monkeypatch, **_prod_env(**_AI)).AI_PROVIDER == "anthropic"


def test_production_hides_api_schema_by_default(monkeypatch):
    assert _load_production(monkeypatch, **_prod_env()).EXPOSE_API_SCHEMA is False


def test_production_is_https_only(monkeypatch):
    prod = _load_production(monkeypatch, **_prod_env())
    assert prod.DEBUG is False
    assert prod.SECURE_SSL_REDIRECT is True
    assert prod.SECURE_HSTS_SECONDS >= 31536000
    assert prod.SESSION_COOKIE_SECURE is True
    assert prod.CSRF_COOKIE_SECURE is True


def test_api_denies_by_default():
    assert settings.REST_FRAMEWORK["DEFAULT_PERMISSION_CLASSES"] == [
        "rest_framework.permissions.IsAuthenticated"
    ]


def test_admin_not_routed_outside_debug(client):
    assert client.get("/admin/").status_code == 404
