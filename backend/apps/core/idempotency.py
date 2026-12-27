"""`Idempotency-Key` support for side-effecting POSTs (API_SPECIFICATION §1).

The first response for (user, key) is cached for 24 h and replayed for an
identical retry; the same key with a different body is rejected.
"""

from __future__ import annotations

import hashlib
import re

from django.core.cache import cache

from .exceptions import ApiError

TTL = 24 * 3600
_KEY = re.compile(r"^[A-Za-z0-9_-]{8,64}$")


def _cache_key(user_id, key: str) -> str:
    return f"idem:{user_id}:{key}"


def require_key(request) -> str:
    key = request.headers.get("Idempotency-Key", "")
    if not _KEY.match(key):
        raise ApiError(400, "idempotency_key_required", "Send an Idempotency-Key header.")
    return key


def body_digest(request) -> str:
    return hashlib.sha256(request.body).hexdigest()


def lookup(user_id, key: str, digest: str):
    hit = cache.get(_cache_key(user_id, key))
    if hit is None:
        return None
    if hit["digest"] != digest:
        raise ApiError(422, "idempotency_key_reused", "Key already used with another body.")
    return hit


def store(user_id, key: str, digest: str, status: int, body) -> None:
    cache.set(_cache_key(user_id, key), {"digest": digest, "status": status, "body": body}, TTL)
