"""Server side of "Log In With Telegram" (OIDC authorization code + PKCE).

1. ``start``: the app sends SHA-256 of a random ``binding_verifier`` it keeps.
   The server stores a PKCE verifier and a nonce and returns Telegram's
   authorization URL (``state`` = the request id).
2. Telegram redirects to the app with ``code`` and ``state``.
3. ``complete``: the app sends ``state``, ``code`` and the ``binding_verifier``.
   The server checks the binding, consumes the request once, exchanges the
   code with the client secret and the PKCE verifier and verifies the ID token.

The client secret and the PKCE verifier never leave the server.
"""

from __future__ import annotations

import base64
import hashlib
import secrets
from datetime import timedelta

from django.db import transaction
from django.utils import timezone

from .. import telegram
from ..models import TelegramLoginRequest, User
from .crypto import constant_time_equal

LOGIN_TTL = 10 * 60
# A deletion needs a Telegram confirmation this recent.
REAUTH_MAX_AGE = 10 * 60


class LoginInvalid(Exception):
    """Unknown, expired, consumed or foreign request, or a rejected code."""


def _b64url(raw: bytes) -> str:
    return base64.urlsafe_b64encode(raw).rstrip(b"=").decode()


def s256(verifier: str) -> str:
    return _b64url(hashlib.sha256(verifier.encode()).digest())


def start(
    *, binding_challenge: str, purpose: str, user: User | None = None, ip_hash: str = ""
) -> tuple[TelegramLoginRequest, str]:
    """Returns the stored request and Telegram's authorization URL.
    Raises telegram.TelegramUnavailable when login is not configured."""
    provider = telegram.get_provider()
    code_verifier = _b64url(secrets.token_bytes(48))  # 64 chars
    req = TelegramLoginRequest(
        purpose=purpose,
        user=user,
        code_verifier=code_verifier,
        nonce=secrets.token_urlsafe(24),
        binding_hash=binding_challenge,
        expires_at=timezone.now() + timedelta(seconds=LOGIN_TTL),
        ip_hash=ip_hash,
    )
    url = provider.authorization_url(
        state=str(req.id), code_challenge=s256(code_verifier), nonce=req.nonce
    )
    req.save()
    return req, url


def complete(
    *, state, code: str, binding_verifier: str, purpose: str, user: User | None = None
) -> telegram.Identity:
    """Consume the request and return the verified Telegram identity.
    Raises LoginInvalid or telegram.TelegramUnavailable."""
    with transaction.atomic():
        req = TelegramLoginRequest.objects.select_for_update().filter(pk=state).first()
        if (
            req is None
            or req.purpose != purpose
            or req.consumed_at is not None
            or req.expires_at <= timezone.now()
            or not constant_time_equal(req.binding_hash, s256(binding_verifier))
            or (user is not None and req.user_id != user.pk)
        ):
            raise LoginInvalid
        # One use only, even if the exchange below fails.
        TelegramLoginRequest.objects.filter(pk=req.pk).update(consumed_at=timezone.now())
    try:
        identity = telegram.get_provider().exchange(code=code, code_verifier=req.code_verifier)
    except telegram.TelegramInvalid:
        raise LoginInvalid from None
    if identity.nonce is not None and not constant_time_equal(identity.nonce, req.nonce):
        raise LoginInvalid
    return identity


def is_fresh(identity: telegram.Identity) -> bool:
    age = timezone.now().timestamp() - identity.issued_at
    return -60 <= age <= REAUTH_MAX_AGE


def purge_expired(older_than: timedelta = timedelta(days=1)) -> int:
    cutoff = timezone.now() - older_than
    deleted, _ = TelegramLoginRequest.objects.filter(expires_at__lt=cutoff).delete()
    return deleted
