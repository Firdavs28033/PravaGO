"""Guards on the settings split: production must fail closed."""

import importlib
import sys

import pytest
from django.conf import settings
from django.core.exceptions import ImproperlyConfigured

STRONG_KEY = "k" * 20 + "Q9x!" * 10  # test-only value, not a real secret


def _load_production(monkeypatch, **env):
    for k in ["DJANGO_SECRET_KEY", "DJANGO_ALLOWED_HOSTS"]:
        monkeypatch.delenv(k, raising=False)
    for k, v in env.items():
        monkeypatch.setenv(k, v)
    for mod in ["config.settings.production", "config.settings.base"]:
        sys.modules.pop(mod, None)
    return importlib.import_module("config.settings.production")


def test_production_refuses_missing_secret(monkeypatch):
    with pytest.raises(ImproperlyConfigured):
        _load_production(monkeypatch, DJANGO_ALLOWED_HOSTS="api.example.uz")


def test_production_refuses_missing_hosts(monkeypatch):
    with pytest.raises(ImproperlyConfigured):
        _load_production(monkeypatch, DJANGO_SECRET_KEY=STRONG_KEY)


def test_production_is_https_only(monkeypatch):
    prod = _load_production(
        monkeypatch, DJANGO_SECRET_KEY=STRONG_KEY, DJANGO_ALLOWED_HOSTS="api.example.uz"
    )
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
