"""Telegram sign-in, JWT validation, refresh rotation and reuse detection."""

import base64
import time
import uuid
from datetime import timedelta
from urllib.parse import parse_qs, urlparse

import jwt
import pytest
from cryptography.hazmat.primitives.asymmetric import ec, rsa
from django.utils import timezone

from apps.accounts import telegram
from apps.accounts.models import RefreshToken, TelegramLoginRequest, User
from apps.accounts.services import telegram_login
from apps.accounts.telegram import FakeProvider
from apps.audit.models import AuditEvent
from conftest import DEVICE, authed, binding_pair, telegram_identity, tg_login, tg_start

pytestmark = pytest.mark.django_db

PHONE = "+998901112233"


def _complete(api, state, code, verifier, **extra):
    return api.post(
        "/api/v1/auth/telegram/complete",
        {"state": state, "code": code, "binding_verifier": verifier, "device": DEVICE, **extra},
        format="json",
    )


def _started(api):
    r, verifier = tg_start(api)
    assert r.status_code == 201, r.content
    return r.json(), verifier


# --- Telegram sign-in -----------------------------------------------------------


def test_telegram_login_creates_account_once_keyed_by_telegram_subject(api):
    t1 = tg_login(api, PHONE, sub="tg-42")
    t2 = tg_login(api, "+998 90 999-88-77", sub="tg-42")  # number changed in Telegram
    assert t1["new_account"] is True and t2["new_account"] is False
    assert t1["phone"] == PHONE and t2["phone"] == "+998909998877"
    user = User.objects.get(telegram_sub="tg-42")
    assert user.phone_e164 == "+998909998877" and user.display_name == "Test Learner"
    me = authed(t2).get("/api/v1/me").json()
    assert me["phone"] == "+998909998877"
    ev = AuditEvent.objects.filter(action="auth.login").first()
    assert ev.metadata["method"] == "telegram"


def test_login_without_shared_phone_still_works(api):
    t = tg_login(api, None, sub="tg-nophone")
    assert authed(t).get("/api/v1/me").json()["phone"] is None


def test_start_returns_authorization_url_and_keeps_secrets_server_side(api, settings):
    body, _ = _started(api)
    req = TelegramLoginRequest.objects.get(pk=body["state"])
    assert body["expires_in"] == 600
    # The fake provider redirects straight back to the app.
    q = parse_qs(urlparse(body["authorization_url"]).query)
    assert q["state"] == [body["state"]]
    assert req.code_verifier not in body["authorization_url"]


def test_real_provider_authorization_url_uses_pkce_s256(settings):
    settings.TELEGRAM_LOGIN_PROVIDER = "telegram"
    settings.TELEGRAM_CLIENT_SECRET = "x" * 20
    _, challenge = binding_pair()
    req, url = telegram_login.start(binding_challenge=challenge, purpose="login")
    u = urlparse(url)
    q = {k: v[0] for k, v in parse_qs(u.query).items()}
    assert f"{u.scheme}://{u.netloc}{u.path}" == telegram.AUTH_URL
    assert q["client_id"] == settings.TELEGRAM_CLIENT_ID
    assert q["redirect_uri"] == settings.TELEGRAM_REDIRECT_URI
    assert q["response_type"] == "code" and q["code_challenge_method"] == "S256"
    assert q["code_challenge"] == telegram_login.s256(req.code_verifier)
    assert q["state"] == str(req.id) and q["nonce"] == req.nonce
    assert set(q["scope"].split()) == {"openid", "profile", "phone"}
    assert "client_secret" not in url and settings.TELEGRAM_CLIENT_SECRET not in url


def test_wrong_binding_verifier_is_rejected_and_request_stays_usable(api):
    body, verifier = _started(api)
    FakeProvider.grant("c1", telegram_identity(PHONE))
    other, _ = binding_pair()
    assert _complete(api, body["state"], "c1", other).status_code == 401
    assert TelegramLoginRequest.objects.get(pk=body["state"]).consumed_at is None
    assert _complete(api, body["state"], "c1", verifier).status_code == 200
    assert AuditEvent.objects.filter(action="auth.telegram_failed").count() == 1


def test_request_is_single_use(api):
    body, verifier = _started(api)
    FakeProvider.grant("c1", telegram_identity(PHONE))
    FakeProvider.grant("c2", telegram_identity(PHONE))
    assert _complete(api, body["state"], "c1", verifier).status_code == 200
    assert _complete(api, body["state"], "c2", verifier).status_code == 401


def test_rejected_code_consumes_the_request(api):
    body, verifier = _started(api)
    assert _complete(api, body["state"], "unknown-code", verifier).status_code == 401
    FakeProvider.grant("c1", telegram_identity(PHONE))
    assert _complete(api, body["state"], "c1", verifier).status_code == 401


def test_expired_or_unknown_state_is_rejected(api):
    body, verifier = _started(api)
    TelegramLoginRequest.objects.filter(pk=body["state"]).update(
        expires_at=timezone.now() - timedelta(seconds=1)
    )
    FakeProvider.grant("c1", telegram_identity(PHONE))
    assert _complete(api, body["state"], "c1", verifier).status_code == 401
    assert _complete(api, str(uuid.uuid4()), "c1", verifier).status_code == 401


def test_nonce_mismatch_is_rejected(api):
    body, verifier = _started(api)
    FakeProvider.grant("c1", telegram_identity(PHONE, nonce="not-the-stored-nonce"))
    assert _complete(api, body["state"], "c1", verifier).status_code == 401


def test_disabled_provider_answers_503_and_stores_nothing(api, settings):
    settings.TELEGRAM_LOGIN_PROVIDER = "disabled"
    r, _ = tg_start(api)
    assert r.status_code == 503 and r.json()["code"] == "telegram_unavailable"
    assert not TelegramLoginRequest.objects.exists()


def test_real_provider_without_credentials_is_unavailable(api, settings):
    settings.TELEGRAM_LOGIN_PROVIDER = "telegram"
    settings.TELEGRAM_CLIENT_SECRET = ""
    r, _ = tg_start(api)
    assert r.status_code == 503


@pytest.mark.parametrize(
    "body",
    [
        {"binding_challenge": "short"},
        {"binding_challenge": "a" * 43, "role": "admin"},
        {},
    ],
)
def test_start_validates_input(api, body):
    assert api.post("/api/v1/auth/telegram/start", body, format="json").status_code == 400


def test_start_is_rate_limited_per_ip(api, settings):
    settings.RATE_LIMITS = {**settings.RATE_LIMITS, "telegram_start": "3/hour"}
    codes = [tg_start(api)[0].status_code for _ in range(4)]
    assert codes == [201, 201, 201, 429]


def test_complete_is_rate_limited_per_ip(api, settings):
    settings.RATE_LIMITS = {**settings.RATE_LIMITS, "telegram_complete": "2/hour"}
    _, verifier = _started(api)
    codes = [_complete(api, str(uuid.uuid4()), "c", verifier).status_code for _ in range(3)]
    assert codes == [401, 401, 429]


def test_locked_account_cannot_sign_in(api):
    tg_login(api, PHONE, sub="tg-locked")
    User.objects.filter(telegram_sub="tg-locked").update(status="locked")
    body, verifier = _started(api)
    FakeProvider.grant("c1", telegram_identity(PHONE, sub="tg-locked"))
    assert _complete(api, body["state"], "c1", verifier).status_code == 401


def test_expired_login_requests_are_purged(api):
    _started(api)
    TelegramLoginRequest.objects.update(expires_at=timezone.now() - timedelta(days=2))
    assert telegram_login.purge_expired() == 1


# --- ID token verification (real provider code path, local keys) ---------------


def _rsa():
    return rsa.generate_private_key(public_exponent=65537, key_size=2048)


def _id_token(key, alg="RS256", **over):
    now = int(time.time())
    claims = {
        "iss": telegram.ISSUER,
        "aud": "1234567",
        "sub": "1234123412341234123",
        "iat": now,
        "exp": now + 3600,
        "name": "Ali Valiyev",
        "phone_number": "998901234567",
        "phone_number_verified": True,
        "nonce": "n-1",
    }
    claims.update(over)
    claims = {k: v for k, v in claims.items() if v is not None}
    return jwt.encode(claims, key, algorithm=alg)


def test_id_token_valid_rs256_and_es256():
    k = _rsa()
    ident = telegram.verify_id_token(_id_token(k), k.public_key(), "1234567")
    assert ident.sub == "1234123412341234123" and ident.phone == "998901234567"
    assert ident.name == "Ali Valiyev" and ident.nonce == "n-1"
    e = ec.generate_private_key(ec.SECP256R1())
    assert telegram.verify_id_token(_id_token(e, "ES256"), e.public_key(), "1234567").sub


def test_unverified_phone_is_ignored():
    k = _rsa()
    tok = _id_token(k, phone_number_verified=False)
    assert telegram.verify_id_token(tok, k.public_key(), "1234567").phone is None


@pytest.mark.parametrize(
    "over",
    [
        {"iss": "https://evil.example"},
        {"aud": "999"},
        {"exp": int(time.time()) - 3600},
        {"sub": None},
        {"exp": None},
    ],
)
def test_id_token_claim_checks(over):
    k = _rsa()
    with pytest.raises(telegram.TelegramInvalid):
        telegram.verify_id_token(_id_token(k, **over), k.public_key(), "1234567")


def test_id_token_wrong_key_or_algorithm_is_rejected():
    k, other = _rsa(), _rsa()
    with pytest.raises(telegram.TelegramInvalid):
        telegram.verify_id_token(_id_token(k), other.public_key(), "1234567")
    # HS256 signed with the public key bytes (algorithm confusion) is refused.
    hs = jwt.encode({"sub": "x"}, base64.b64encode(b"k" * 32).decode(), algorithm="HS256")
    with pytest.raises(telegram.TelegramInvalid):
        telegram.verify_id_token(hs, k.public_key(), "1234567")


def test_oidc_exchange_posts_pkce_verifier_and_verifies_token(settings, monkeypatch):
    settings.TELEGRAM_LOGIN_PROVIDER = "telegram"
    settings.TELEGRAM_CLIENT_SECRET = "s" * 24
    k = _rsa()
    sent = {}

    def fake_post(self, code, code_verifier):
        sent.update(code=code, verifier=code_verifier)
        return {"id_token": _id_token(k, nonce=None), "token_type": "Bearer"}

    monkeypatch.setattr(telegram.OidcProvider, "_post_token", fake_post)
    monkeypatch.setattr(
        telegram.OidcProvider, "_signing_key", classmethod(lambda cls, t: k.public_key())
    )
    ident = telegram.OidcProvider().exchange(code="abc", code_verifier="v" * 64)
    assert sent == {"code": "abc", "verifier": "v" * 64}
    assert ident.sub == "1234123412341234123"


def test_oidc_token_endpoint_errors_map_to_invalid_or_unavailable(settings, monkeypatch):
    import io
    import urllib.error

    settings.TELEGRAM_CLIENT_SECRET = "s" * 24
    p = telegram.OidcProvider()

    def raise_http(code):
        def _open(*a, **kw):
            raise urllib.error.HTTPError(telegram.TOKEN_URL, code, "x", {}, io.BytesIO(b""))

        return _open

    monkeypatch.setattr(telegram.urllib.request, "urlopen", raise_http(400))
    with pytest.raises(telegram.TelegramInvalid):
        p.exchange(code="c", code_verifier="v" * 64)
    monkeypatch.setattr(telegram.urllib.request, "urlopen", raise_http(502))
    with pytest.raises(telegram.TelegramUnavailable):
        p.exchange(code="c", code_verifier="v" * 64)


# --- access tokens -----------------------------------------------------------


def test_access_token_claims(api):
    t = tg_login(api, PHONE)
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

    tg_login(api, PHONE)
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
    t = tg_login(api, PHONE)
    c = authed({"access_token": mutate(t["access_token"])})
    assert c.get("/api/v1/me").status_code == 401


def test_alg_none_and_hs256_tokens_are_rejected(api):
    t = tg_login(api, PHONE)
    claims = jwt.decode(t["access_token"], options={"verify_signature": False})
    none_tok = jwt.encode(claims, None, algorithm="none", headers={"kid": "test-1"})
    hs_tok = jwt.encode(claims, "x" * 64, algorithm="HS256", headers={"kid": "test-1"})
    for tok in (none_tok, hs_tok):
        assert authed({"access_token": tok}).get("/api/v1/me").status_code == 401


def test_token_signed_by_unknown_key_is_rejected(api):
    from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

    t = tg_login(api, PHONE)
    claims = jwt.decode(t["access_token"], options={"verify_signature": False})
    forged = jwt.encode(
        claims, Ed25519PrivateKey.generate(), algorithm="EdDSA", headers={"kid": "test-1"}
    )
    assert authed({"access_token": forged}).get("/api/v1/me").status_code == 401


# --- refresh rotation --------------------------------------------------------


def _refresh(api, raw):
    return api.post("/api/v1/auth/token/refresh", {"refresh_token": raw}, format="json")


def test_refresh_rotates_and_old_token_cannot_be_used(api):
    t = tg_login(api, PHONE)
    r1 = _refresh(api, t["refresh_token"])
    assert r1.status_code == 200
    new = r1.json()
    assert new["refresh_token"] != t["refresh_token"]
    assert authed(new).get("/api/v1/me").status_code == 200
    old = RefreshToken.objects.get(token_hash__isnull=False, replaced_by__isnull=False)
    assert old.revoke_reason == "rotated"


def test_refresh_token_reuse_revokes_whole_family(api):
    t = tg_login(api, PHONE)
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
    a = tg_login(api, PHONE)
    b = tg_login(api, PHONE)  # second device, own family
    _refresh(api, a["refresh_token"])
    _refresh(api, a["refresh_token"])  # reuse on device A
    assert _refresh(api, b["refresh_token"]).status_code == 200


def test_expired_refresh_token_is_rejected(api):
    t = tg_login(api, PHONE)
    RefreshToken.objects.update(expires_at=timezone.now() - timedelta(seconds=1))
    assert _refresh(api, t["refresh_token"]).status_code == 401


def test_refresh_tokens_are_stored_hashed(api):
    t = tg_login(api, PHONE)
    assert not RefreshToken.objects.filter(token_hash=t["refresh_token"]).exists()


def test_logout_revokes_device_and_its_tokens(api):
    t = tg_login(api, PHONE)
    c = authed(t)
    assert c.post("/api/v1/auth/logout").status_code == 204
    assert c.get("/api/v1/me").status_code == 401  # device revoked
    assert _refresh(api, t["refresh_token"]).status_code == 401
