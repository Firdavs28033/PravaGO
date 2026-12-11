from unittest import mock

import pytest
from django.urls import reverse
from rest_framework.test import APIClient


@pytest.fixture
def client():
    return APIClient()


def test_live_returns_ok(client):
    r = client.get(reverse("health-live"))
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}


@pytest.mark.django_db
def test_ready_checks_real_postgres_and_redis(client):
    r = client.get(reverse("health-ready"))
    assert r.status_code == 200, r.content
    assert r.json() == {"status": "ok", "checks": {"database": "ok", "redis": "ok"}}


@pytest.mark.django_db
def test_ready_returns_503_without_leaking_errors_when_redis_is_down(client):
    with mock.patch("apps.core.views._check_redis", return_value=False):
        r = client.get(reverse("health-ready"))
    assert r.status_code == 503
    assert r.json() == {"status": "unavailable", "checks": {"database": "ok", "redis": "fail"}}


def test_redis_failure_is_reported_as_fail_not_exception(settings):
    from apps.core.views import _check_redis

    settings.REDIS_URL = "redis://127.0.0.1:1/0"  # nothing listens on port 1
    assert _check_redis() is False


def test_request_id_is_generated_and_echoed(client):
    r = client.get(reverse("health-live"))
    assert len(r["X-Request-ID"]) == 32
    r = client.get(reverse("health-live"), HTTP_X_REQUEST_ID="abc12345-trace")
    assert r["X-Request-ID"] == "abc12345-trace"


def test_unsafe_request_id_is_replaced(client):
    r = client.get(reverse("health-live"), HTTP_X_REQUEST_ID="bad id\nwith newline")
    assert r["X-Request-ID"] != "bad id\nwith newline"
    assert len(r["X-Request-ID"]) == 32


def test_security_headers_present(client):
    r = client.get(reverse("health-live"))
    assert r["X-Content-Type-Options"] == "nosniff"
    assert r["X-Frame-Options"] == "DENY"
    assert r["Referrer-Policy"] == "same-origin"


def test_api_renders_json_only(client):
    r = client.get(reverse("health-live"), HTTP_ACCEPT="text/html")
    assert r.status_code == 406
