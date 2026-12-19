"""Telegram identity providers ("Log In With Telegram", OpenID Connect).

Telegram's official login is free: authorization code flow with PKCE, an
RS256/ES256-signed ID token verified against Telegram's JWKS, and an optional
verified phone number (``phone`` scope). See docs/SECURITY.md §2 and
https://core.telegram.org/bots/telegram-login.

Providers (``TELEGRAM_LOGIN_PROVIDER``):
- ``telegram``: the real Telegram OIDC endpoints (staging/production).
- ``disabled``: every login answers 503 (default until the bot is set up).
- ``fake``: development and tests only. Production refuses it.
"""

from __future__ import annotations

import base64
import json
import threading
import urllib.error
import urllib.parse
import urllib.request
from dataclasses import dataclass
from typing import ClassVar

import jwt
from django.conf import settings

ISSUER = "https://oauth.telegram.org"
AUTH_URL = "https://oauth.telegram.org/auth"
TOKEN_URL = "https://oauth.telegram.org/token"  # noqa: S105 (endpoint URL, not a secret)
JWKS_URL = "https://oauth.telegram.org/.well-known/jwks.json"
# EdDSA/ES256K tokens cannot carry the phone scope, so only these are accepted.
ALGORITHMS = ["RS256", "ES256"]
SCOPES = "openid profile phone"
HTTP_TIMEOUT = 10


class TelegramUnavailable(Exception):
    """The provider is disabled or Telegram cannot be reached."""


class TelegramInvalid(Exception):
    """The code or the ID token was rejected (one uniform error)."""


@dataclass(frozen=True)
class Identity:
    sub: str
    phone: str | None  # raw Telegram claim (digits); normalized by the caller
    name: str
    issued_at: int  # ID token ``iat`` (seconds since epoch)
    nonce: str | None = None


class DisabledProvider:
    def authorization_url(self, *, state: str, code_challenge: str, nonce: str) -> str:
        raise TelegramUnavailable

    def exchange(self, *, code: str, code_verifier: str) -> Identity:
        raise TelegramUnavailable


class OidcProvider:
    """The real Telegram OIDC endpoints (server-side code exchange)."""

    _jwks_lock = threading.Lock()
    _jwks_client: ClassVar[jwt.PyJWKClient | None] = None

    def __init__(self):
        self.client_id = settings.TELEGRAM_CLIENT_ID
        self.client_secret = settings.TELEGRAM_CLIENT_SECRET
        self.redirect_uri = settings.TELEGRAM_REDIRECT_URI
        if not (self.client_id and self.client_secret and self.redirect_uri):
            raise TelegramUnavailable

    def authorization_url(self, *, state: str, code_challenge: str, nonce: str) -> str:
        query = urllib.parse.urlencode(
            {
                "client_id": self.client_id,
                "redirect_uri": self.redirect_uri,
                "response_type": "code",
                "scope": SCOPES,
                "state": state,
                "nonce": nonce,
                "code_challenge": code_challenge,
                "code_challenge_method": "S256",
            }
        )
        return f"{AUTH_URL}?{query}"

    def _post_token(self, code: str, code_verifier: str) -> dict:
        body = urllib.parse.urlencode(
            {
                "grant_type": "authorization_code",
                "code": code,
                "redirect_uri": self.redirect_uri,
                "client_id": self.client_id,
                "code_verifier": code_verifier,
            }
        ).encode()
        basic = base64.b64encode(f"{self.client_id}:{self.client_secret}".encode()).decode()
        req = urllib.request.Request(
            TOKEN_URL,
            data=body,
            headers={
                "Content-Type": "application/x-www-form-urlencoded",
                "Authorization": f"Basic {basic}",
                "Accept": "application/json",
            },
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=HTTP_TIMEOUT) as resp:  # noqa: S310
                return json.loads(resp.read(64 * 1024))
        except urllib.error.HTTPError as e:
            # 4xx: the code is wrong, expired or already used.
            if 400 <= e.code < 500:
                raise TelegramInvalid from None
            raise TelegramUnavailable from None
        except (urllib.error.URLError, TimeoutError, ValueError):
            raise TelegramUnavailable from None

    @classmethod
    def _signing_key(cls, id_token: str):
        with cls._jwks_lock:
            if cls._jwks_client is None:
                cls._jwks_client = jwt.PyJWKClient(
                    JWKS_URL, cache_keys=True, lifespan=3600, timeout=HTTP_TIMEOUT
                )
            client = cls._jwks_client
        try:
            return client.get_signing_key_from_jwt(id_token).key
        except jwt.PyJWKClientConnectionError:
            raise TelegramUnavailable from None
        except jwt.PyJWKClientError:
            raise TelegramInvalid from None

    def exchange(self, *, code: str, code_verifier: str) -> Identity:
        data = self._post_token(code, code_verifier)
        id_token = data.get("id_token") if isinstance(data, dict) else None
        if not isinstance(id_token, str):
            raise TelegramInvalid
        return verify_id_token(id_token, self._signing_key(id_token), self.client_id)


def verify_id_token(id_token: str, key, client_id: str) -> Identity:
    """Signature, algorithm, issuer, audience and expiry checks."""
    try:
        claims = jwt.decode(
            id_token,
            key,
            algorithms=ALGORITHMS,
            audience=str(client_id),
            issuer=ISSUER,
            options={"require": ["iss", "aud", "sub", "iat", "exp"]},
            leeway=30,
        )
    except jwt.PyJWTError:
        raise TelegramInvalid from None
    sub = claims.get("sub")
    if not isinstance(sub, str) or not sub or len(sub) > 64:
        raise TelegramInvalid
    phone = claims.get("phone_number")
    if claims.get("phone_number_verified") is not True:
        phone = None
    name = claims.get("name") if isinstance(claims.get("name"), str) else ""
    nonce = claims.get("nonce") if isinstance(claims.get("nonce"), str) else None
    return Identity(
        sub=sub,
        phone=phone if isinstance(phone, str) else None,
        name=name[:60],
        issued_at=int(claims["iat"]),
        nonce=nonce,
    )


class FakeProvider:
    """Development and tests. The authorization URL points straight back to
    the app's redirect URI with a one-time code; tests register the identity
    behind a code with ``grant``. Production refuses this provider."""

    grants: ClassVar[dict[str, Identity]] = {}

    @classmethod
    def grant(cls, code: str, identity: Identity) -> None:
        cls.grants[code] = identity

    def authorization_url(self, *, state: str, code_challenge: str, nonce: str) -> str:
        sep = "&" if "?" in settings.TELEGRAM_REDIRECT_URI else "?"
        query = urllib.parse.urlencode({"code": f"dev-{state}", "state": state})
        return f"{settings.TELEGRAM_REDIRECT_URI}{sep}{query}"

    def exchange(self, *, code: str, code_verifier: str) -> Identity:
        from django.utils import timezone

        identity = self.grants.pop(code, None)
        if identity is not None:
            return identity
        if code.startswith("dev-") and settings.TELEGRAM_FAKE_DEV_SUB:
            # One fixed development learner (dev settings only).
            return Identity(
                sub=settings.TELEGRAM_FAKE_DEV_SUB,
                phone=settings.TELEGRAM_FAKE_DEV_PHONE or None,
                name="Dev",
                issued_at=int(timezone.now().timestamp()),
            )
        raise TelegramInvalid


def get_provider():
    name = settings.TELEGRAM_LOGIN_PROVIDER
    if name == "telegram":
        return OidcProvider()
    if name == "fake":
        return FakeProvider()
    return DisabledProvider()
