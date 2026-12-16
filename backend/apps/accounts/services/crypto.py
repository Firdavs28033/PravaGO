"""Small, dependency-free helpers for secrets that must never be stored raw."""

import hashlib
import hmac
import secrets

from django.conf import settings


def sha256_hex(value: str) -> str:
    return hashlib.sha256(value.encode()).hexdigest()


def keyed_hash(value: str, *, key: str | None = None) -> str:
    """HMAC-SHA256 with a server-side pepper: hashes of low-entropy values
    (phone numbers, 6-digit codes) cannot be brute-forced from a DB dump."""
    k = (key or settings.OTP_PEPPER).encode()
    return hmac.new(k, value.encode(), hashlib.sha256).hexdigest()


def phone_hash(phone_e164: str) -> str:
    return keyed_hash(f"phone:{phone_e164}", key=settings.PII_HASH_KEY)


def constant_time_equal(a: str, b: str) -> bool:
    return hmac.compare_digest(a.encode(), b.encode())


def new_otp_code(length: int) -> str:
    return "".join(secrets.choice("0123456789") for _ in range(length))


def new_refresh_secret() -> str:
    return secrets.token_urlsafe(32)  # 256 bits
