"""Phone OTP challenges: 6 digits, 5 min TTL, 5 attempts, HMAC-hashed.

Responses never reveal whether a phone number has an account.
"""

from __future__ import annotations

from datetime import timedelta

from django.conf import settings
from django.db import transaction
from django.db.models import F
from django.utils import timezone

from ..models import OtpChallenge, OtpPurpose, User
from ..sms import get_sender
from .crypto import constant_time_equal, keyed_hash, new_otp_code, phone_hash


class OtpInvalid(Exception):
    """Wrong, expired, consumed or exhausted challenge (one uniform error)."""


def _code_hash(challenge_id, code: str) -> str:
    return keyed_hash(f"otp:{challenge_id}:{code}")


def create_challenge(
    phone_e164: str,
    *,
    purpose: str = OtpPurpose.LOGIN,
    user: User | None = None,
    lang: str = "uz_latn",
    ip_hash: str = "",
) -> OtpChallenge:
    code = new_otp_code(settings.OTP_LENGTH)
    ch = OtpChallenge(
        purpose=purpose,
        phone_hash=phone_hash(phone_e164),
        user=user,
        expires_at=timezone.now() + timedelta(seconds=settings.OTP_TTL),
        ip_hash=ip_hash,
    )
    ch.code_hash = _code_hash(ch.id, code)
    # Send first: if the provider is unavailable no challenge is stored.
    get_sender().send_otp(phone_e164, code, lang)
    ch.save()
    return ch


def verify(challenge_id, code: str, *, purpose: str, phone_e164: str | None = None) -> OtpChallenge:
    """Consume a challenge or raise OtpInvalid. Each call counts an attempt,
    committed even when the code is wrong."""
    if not isinstance(code, str) or len(code) != settings.OTP_LENGTH or not code.isdigit():
        code = "x"  # still counts as an attempt below
    with transaction.atomic():
        ch = OtpChallenge.objects.select_for_update().filter(pk=challenge_id).first()
        if ch is None or ch.purpose != purpose:
            raise OtpInvalid
        if (
            ch.consumed_at is not None
            or ch.expires_at <= timezone.now()
            or ch.attempts >= settings.OTP_MAX_ATTEMPTS
        ):
            raise OtpInvalid
        OtpChallenge.objects.filter(pk=ch.pk).update(attempts=F("attempts") + 1)
        ok = constant_time_equal(ch.code_hash, _code_hash(ch.id, code))
        if ok and phone_e164 is not None:
            ok = constant_time_equal(ch.phone_hash, phone_hash(phone_e164))
        if not ok:
            # Leave the atomic block normally so the attempt is committed.
            ch = None
        else:
            OtpChallenge.objects.filter(pk=ch.pk).update(consumed_at=timezone.now())
    if ch is None:
        raise OtpInvalid
    return ch


def purge_expired(older_than: timedelta = timedelta(days=1)) -> int:
    cutoff = timezone.now() - older_than
    deleted, _ = OtpChallenge.objects.filter(expires_at__lt=cutoff).delete()
    return deleted
