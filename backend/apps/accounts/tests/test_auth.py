"""OTP sign-in, JWT validation, refresh rotation and reuse detection."""

from datetime import timedelta

import jwt
import pytest
from django.utils import timezone

from apps.accounts.models import OtpChallenge, RefreshToken, User
from apps.accounts.sms import MemorySender
from apps.audit.models import AuditEvent
from conftest import DEVICE, authed, otp_login

pytestmark = pytest.mark.django_db

PHONE = "+998901112233"


def _request(api, phone=PHONE):
    return api.post("/api/v1/auth/otp/request", {"phone": phone}, format="json")


def _verify(api, ch, code, phone=PHONE, **extra):
    return api.post(
        "/api/v1/auth/otp/verify",
        {"challenge_id": ch, "phone": phone, "code": code, "device": DEVICE, **extra},
        format="json",
    )


def test_otp_login_creates_account_once(api):
    t1 = otp_login(api, PHONE)
    t2 = otp_login(api, "+998 90 111-22-33")  # same number, other formatting
    assert t1["new_account"] is True and t2["new_account"] is False
    assert User.objects.filter(phone_e164=PHONE).count() == 1
    me = authed(t2).get("/api/v1/me").json()
    assert me["phone"] == PHONE


def test_otp_code_is_stored_hashed_only(api):
    _request(api)
    code = MemorySender.outbox[-1][1]
    ch = OtpChallenge.objects.get()
    assert code not in ch.code_hash and PHONE not in ch.phone_hash
    assert len(ch.code_hash) == 64


@pytest.mark.parametrize("phone", ["+99890123", "+79001234567", "abc", "+998 90 123 45 67 8"])
def test_otp_rejects_non_uzbek_or_malformed_numbers(api, phone):
    r = _request(api, phone)
    assert r.status_code == 400
    assert r["Content-Type"].startswith("application/problem+json")
    assert r.json()["code"] == "validation_error"


def test_otp_request_does_not_reveal_whether_account_exists(api):
    otp_login(api, PHONE)
    known = _request(api, PHONE).json()
    unknown = _request(api, "+998907654321").json()
    assert set(known) == set(unknown) == {"challenge_id", "expires_in", "code_length"}


def test_wrong_code_counts_attempts_and_locks_after_five(api):
    ch = _request(api).json()["challenge_id"]
    code = MemorySender.outbox[-1][1]
    wrong = "000000" if code != "000000" else "111111"
    for _ in range(5):
        r = _verify(api, ch, wrong)
        assert r.status_code == 401 and r.json()["code"] == "invalid_credentials"
    # The right code no longer works: the challenge is exhausted.
    assert _verify(api, ch, code).status_code == 401
    assert OtpChallenge.objects.get().attempts == 5
    assert AuditEvent.objects.filter(action="auth.otp_failed").count() == 6


def test_code_for_another_phone_is_rejected(api):
    ch = _request(api).json()["challenge_id"]
    code = MemorySender.outbox[-1][1]
    assert _verify(api, ch, code, phone="+998907654321").status_code == 401


def test_expired_and_consumed_codes_are_rejected(api):
    ch = _request(api).json()["challenge_id"]
    code = MemorySender.outbox[-1][1]
    assert _verify(api, ch, code).status_code == 200
    assert _verify(api, ch, code).status_code == 401  # single use
    ch2 = _request(api, "+998907654321").json()["challenge_id"]
    code2 = MemorySender.outbox[-1][1]
    OtpChallenge.objects.filter(pk=ch2).update(expires_at=timezone.now() - timedelta(seconds=1))
    assert _verify(api, ch2, code2, phone="+998907654321").status_code == 401


def test_otp_rate_limit_per_phone_per_minute_and_hour(api):
    assert _request(api).status_code == 202
    r = _request(api)
    assert r.status_code == 429 and int(r["Retry-After"]) > 0
    assert r.json()["code"] == "rate_limited"
    # A different number is not affected by the first number's limit.
    assert _request(api, "+998907654321").status_code == 202


def test_otp_rate_limit_per_hour(api, monkeypatch):
    from django.conf import settings

    monkeypatch.setitem(settings.RATE_LIMITS, "otp_phone_min", "100/min")
    for _ in range(5):
        assert _request(api).status_code == 202
    assert _request(api).status_code == 429


def test_otp_rate_limit_per_ip(api, monkeypatch):
    from django.conf import settings

    monkeypatch.setitem(settings.RATE_LIMITS, "otp_ip", "3/hour")
    for i in range(3):
        assert _request(api, f"+99890000000{i}").status_code == 202
    assert _request(api, "+998900000009").status_code == 429


def test_sms_unavailable_returns_503_and_stores_nothing(api, settings):
    settings.SMS_PROVIDER = "disabled"
    r = _request(api)
    assert r.status_code == 503 and r.json()["code"] == "sms_unavailable"
    assert not OtpChallenge.objects.exists()


def test_unknown_fields_are_rejected(api):
    r = api.post("/api/v1/auth/otp/request", {"phone": PHONE, "role": "admin"}, format="json")
    assert r.status_code == 400
    assert r.json()["errors"][0]["field"] == "role"


# --- access tokens -----------------------------------------------------------


def test_access_token_claims(api):
    t = otp_login(api, PHONE)
    header = jwt.get_unverified_header(t["access_token"])
    claims = jwt.decode(t["access_token"], options={"verify_signature": False})
    assert header["alg"] == "EdDSA" and header["kid"] == "test-1"
    assert {"iss", "aud", "sub", "jti", "exp", "iat", "device_id"} <= set(claims)
    assert claims["exp"] - claims["iat"] == 15 * 60
    assert t["expires_in"] == 900


def test_expired_access_token_is_rejected(api):
    from unittest import mock

    from apps.accounts.models import Device
    from apps.accounts.services import tokens

    otp_login(api, PHONE)
    user = User.objects.get(phone_e164=PHONE)
    device = Device.objects.get(user=user)
    past = timezone.now() - timedelta(minutes=16)
    with mock.patch.object(tokens.timezone, "now", return_value=past):
        stale = tokens.issue_access(user, device)
    assert authed({"access_token": stale}).get("/api/v1/me").status_code == 401
    fresh = tokens.issue_access(user, device)
    assert authed({"access_token": fresh}).get("/api/v1/me").status_code == 200


@pytest.mark.parametrize(
    "mutate",
    [
        lambda t: t[:-2] + ("AA" if not t.endswith("AA") else "BB"),  # bad signature
        lambda t: "x" + t,
        lambda t: "",
    ],
)
def test_tampered_tokens_are_rejected(api, mutate):
    t = otp_login(api, PHONE)
    c = authed({"access_token": mutate(t["access_token"])})
    assert c.get("/api/v1/me").status_code == 401


def test_alg_none_and_hs256_tokens_are_rejected(api):
    t = otp_login(api, PHONE)
    claims = jwt.decode(t["access_token"], options={"verify_signature": False})
    none_tok = jwt.encode(claims, None, algorithm="none", headers={"kid": "test-1"})
    hs_tok = jwt.encode(claims, "x" * 64, algorithm="HS256", headers={"kid": "test-1"})
    for tok in (none_tok, hs_tok):
        assert authed({"access_token": tok}).get("/api/v1/me").status_code == 401


def test_token_signed_by_unknown_key_is_rejected(api):
    from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

    t = otp_login(api, PHONE)
    claims = jwt.decode(t["access_token"], options={"verify_signature": False})
    forged = jwt.encode(
        claims, Ed25519PrivateKey.generate(), algorithm="EdDSA", headers={"kid": "test-1"}
    )
    assert authed({"access_token": forged}).get("/api/v1/me").status_code == 401


# --- refresh rotation --------------------------------------------------------


def _refresh(api, raw):
    return api.post("/api/v1/auth/token/refresh", {"refresh_token": raw}, format="json")


def test_refresh_rotates_and_old_token_cannot_be_used(api):
    t = otp_login(api, PHONE)
    r1 = _refresh(api, t["refresh_token"])
    assert r1.status_code == 200
    new = r1.json()
    assert new["refresh_token"] != t["refresh_token"]
    assert authed(new).get("/api/v1/me").status_code == 200
    old = RefreshToken.objects.get(token_hash__isnull=False, replaced_by__isnull=False)
    assert old.revoke_reason == "rotated"


def test_refresh_token_reuse_revokes_whole_family(api):
    t = otp_login(api, PHONE)
    new = _refresh(api, t["refresh_token"]).json()
    # Attacker replays the stolen, already-rotated token.
    r = _refresh(api, t["refresh_token"])
    assert r.status_code == 401
    # The legitimate client's current token is now dead too.
    assert _refresh(api, new["refresh_token"]).status_code == 401
    assert not RefreshToken.objects.filter(revoked_at__isnull=True).exists()
    assert RefreshToken.objects.filter(revoke_reason="reuse_detected").count() == 1
    assert AuditEvent.objects.filter(action="auth.refresh_reuse_detected").count() == 1


def test_reuse_in_one_family_does_not_touch_other_devices(api):
    a = otp_login(api, PHONE)
    b = otp_login(api, PHONE)  # second device, own family
    _refresh(api, a["refresh_token"])
    _refresh(api, a["refresh_token"])  # reuse on device A
    assert _refresh(api, b["refresh_token"]).status_code == 200


def test_expired_refresh_token_is_rejected(api):
    t = otp_login(api, PHONE)
    RefreshToken.objects.update(expires_at=timezone.now() - timedelta(seconds=1))
    assert _refresh(api, t["refresh_token"]).status_code == 401


def test_refresh_tokens_are_stored_hashed(api):
    t = otp_login(api, PHONE)
    assert not RefreshToken.objects.filter(token_hash=t["refresh_token"]).exists()


def test_logout_revokes_device_and_its_tokens(api):
    t = otp_login(api, PHONE)
    c = authed(t)
    assert c.post("/api/v1/auth/logout").status_code == 204
    assert c.get("/api/v1/me").status_code == 401  # device revoked
    assert _refresh(api, t["refresh_token"]).status_code == 401
