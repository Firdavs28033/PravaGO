import pytest
from django.db import IntegrityError, InternalError, ProgrammingError, transaction

from apps.audit import services
from apps.audit.models import AuditEvent

pytestmark = pytest.mark.django_db


def test_audit_log_is_append_only():
    ev = services.record("test.event", target_type="x", target_id="1")
    for op in (
        lambda: AuditEvent.objects.filter(pk=ev.pk).update(action="tampered"),
        lambda: AuditEvent.objects.filter(pk=ev.pk).delete(),
    ):
        with (
            pytest.raises((InternalError, ProgrammingError, IntegrityError)),
            transaction.atomic(),
        ):
            op()
    assert AuditEvent.objects.get(pk=ev.pk).action == "test.event"


def test_ip_is_stored_only_as_keyed_hash(rf):
    req = rf.get("/", REMOTE_ADDR="203.0.113.7")
    ev = services.record("test.ip", request=req)
    assert "203.0.113.7" not in ev.ip_hash and len(ev.ip_hash) == 64


def test_forwarded_for_is_ignored_without_trusted_proxies(rf, settings):
    settings.NUM_PROXIES = 0
    req = rf.get("/", REMOTE_ADDR="10.0.0.1", HTTP_X_FORWARDED_FOR="1.2.3.4")
    assert services.client_ip(req) == "10.0.0.1"
    settings.NUM_PROXIES = 1
    req = rf.get("/", REMOTE_ADDR="10.0.0.1", HTTP_X_FORWARDED_FOR="9.9.9.9, 1.2.3.4")
    assert services.client_ip(req) == "1.2.3.4"  # the address our proxy saw
