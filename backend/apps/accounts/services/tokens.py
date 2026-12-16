"""Access JWTs (15 min, EdDSA) and rotating opaque refresh tokens.

Refresh token wire format: ``<token_id>.<secret>``; only SHA-256 of the whole
string is stored. Every refresh rotates the token. Presenting an already
rotated (revoked) token is treated as theft: the whole family is revoked.
"""

from __future__ import annotations

import uuid
from dataclasses import dataclass
from datetime import timedelta

import jwt
from django.conf import settings
from django.db import transaction
from django.utils import timezone

from apps.audit import services as audit

from ..models import Device, RefreshToken, User
from .crypto import new_refresh_secret, sha256_hex
from .jwt_keys import keyset


class TokenError(Exception):
    """Invalid, expired or revoked token. Callers answer 401 without detail."""


@dataclass(frozen=True)
class TokenPair:
    access: str
    refresh: str
    access_expires_in: int
    refresh_expires_at: str

    def as_dict(self) -> dict:
        return {
            "access_token": self.access,
            "refresh_token": self.refresh,
            "token_type": "Bearer",
            "expires_in": self.access_expires_in,
            "refresh_expires_at": self.refresh_expires_at,
        }


def issue_access(user: User, device: Device) -> str:
    ks = keyset()
    now = timezone.now()
    claims = {
        "iss": settings.JWT_ISSUER,
        "aud": settings.JWT_AUDIENCE,
        "sub": str(user.id),
        "device_id": str(device.id),
        "guest": user.is_guest,
        "jti": uuid.uuid4().hex,
        "iat": int(now.timestamp()),
        "nbf": int(now.timestamp()),
        "exp": int((now + timedelta(seconds=settings.JWT_ACCESS_TTL)).timestamp()),
    }
    return jwt.encode(claims, ks.signing_key, algorithm="EdDSA", headers={"kid": ks.signing_kid})


def decode_access(token: str) -> dict:
    ks = keyset()
    try:
        kid = jwt.get_unverified_header(token).get("kid")
        key = ks.verify_keys.get(kid)
        if key is None:
            raise TokenError
        return jwt.decode(
            token,
            key,
            algorithms=["EdDSA"],  # never trust the header's alg
            audience=settings.JWT_AUDIENCE,
            issuer=settings.JWT_ISSUER,
            options={"require": ["exp", "iat", "sub", "aud", "iss", "jti", "device_id"]},
            leeway=5,
        )
    except jwt.PyJWTError as exc:
        raise TokenError from exc


def _new_refresh(user: User, device: Device, family_id: uuid.UUID) -> tuple[RefreshToken, str]:
    token_id = uuid.uuid4()
    raw = f"{token_id.hex}.{new_refresh_secret()}"
    row = RefreshToken.objects.create(
        id=token_id,
        user=user,
        device=device,
        family_id=family_id,
        token_hash=sha256_hex(raw),
        expires_at=timezone.now() + timedelta(seconds=settings.JWT_REFRESH_TTL),
    )
    return row, raw


def _pair(user: User, device: Device, row: RefreshToken, raw: str) -> TokenPair:
    return TokenPair(
        access=issue_access(user, device),
        refresh=raw,
        access_expires_in=settings.JWT_ACCESS_TTL,
        refresh_expires_at=row.expires_at.isoformat().replace("+00:00", "Z"),
    )


def start_session(user: User, device: Device) -> TokenPair:
    row, raw = _new_refresh(user, device, uuid.uuid4())
    return _pair(user, device, row, raw)


def revoke_family(family_id, reason: str) -> int:
    return RefreshToken.objects.filter(family_id=family_id, revoked_at__isnull=True).update(
        revoked_at=timezone.now(), revoke_reason=reason
    )


def revoke_all_for_user(user: User, reason: str) -> int:
    return RefreshToken.objects.filter(user=user, revoked_at__isnull=True).update(
        revoked_at=timezone.now(), revoke_reason=reason
    )


def rotate(raw: str, *, request=None) -> TokenPair:
    if not isinstance(raw, str) or len(raw) > 200:
        raise TokenError
    reuse_family = None
    with transaction.atomic():
        row = (
            RefreshToken.objects.select_for_update()
            .select_related("user", "device")
            .filter(token_hash=sha256_hex(raw))
            .first()
        )
        if row is None:
            raise TokenError
        if row.revoked_at is not None:
            # Rotated or revoked token presented again: assume theft.
            if row.revoke_reason == "rotated":
                revoke_family(row.family_id, "reuse_detected")
                reuse_family = row
            else:
                raise TokenError
        elif (
            row.expires_at <= timezone.now()
            or not row.user.can_sign_in
            or row.device.revoked_at is not None
        ):
            raise TokenError
        else:
            new_row, new_raw = _new_refresh(row.user, row.device, row.family_id)
            row.revoked_at = timezone.now()
            row.revoke_reason = "rotated"
            row.replaced_by = new_row
            row.save(update_fields=["revoked_at", "revoke_reason", "replaced_by"])
            Device.objects.filter(pk=row.device_id).update(last_seen_at=timezone.now())
            return _pair(row.user, row.device, new_row, new_raw)
    # Outside the transaction above so the revocation is committed even
    # though the caller gets an error.
    audit.record(
        "auth.refresh_reuse_detected",
        actor=reuse_family.user,
        target_type="token_family",
        target_id=str(reuse_family.family_id),
        request=request,
    )
    raise TokenError
