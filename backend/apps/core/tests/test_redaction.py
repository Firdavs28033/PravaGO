"""Logs never contain OTP codes, tokens or phone numbers (SECURITY §6, G1)."""

import logging

import pytest
import structlog

from config.logging import redact
from conftest import otp_login


def test_processor_redacts_keys_and_patterns():
    out = redact(
        None,
        "info",
        {
            "event": "x",
            "phone": "+998901234567",
            "nested": {"refresh_token": "abc", "note": "call +998 90 123 45 67 now"},
            "msg": "Bearer eyJhbGciOiJFZERTQSJ9.eyJzdWIiOiIxIn0.c2ln",
            "list": ["998901234567"],
            "count": 3,
        },
    )
    assert out["phone"] == "[REDACTED]"
    assert out["nested"]["refresh_token"] == "[REDACTED]"  # noqa: S105
    assert "[PHONE]" in out["nested"]["note"]
    assert "[JWT]" in out["msg"] and "eyJ" not in out["msg"]
    assert out["list"] == ["[PHONE]"] and out["count"] == 3


@pytest.mark.django_db
def test_full_auth_flow_leaks_nothing_into_logs(api, caplog):
    from apps.accounts.sms import MemorySender

    caplog.set_level(logging.DEBUG)
    structlog.get_logger("test").info("probe", phone="+998901234567")
    t = otp_login(api, "+998901234567")
    code = MemorySender.outbox[-1][1]
    api.post("/api/v1/auth/token/refresh", {"refresh_token": t["refresh_token"]}, format="json")
    text = "\n".join(r.getMessage() for r in caplog.records)
    assert "probe" in text
    for secret in ("+998901234567", "998901234567", t["access_token"], t["refresh_token"]):
        assert secret not in text
    assert f"code {code}" not in text and f'"code": "{code}"' not in text
