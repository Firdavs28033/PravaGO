"""Redis-backed rate limits (docs/API_SPECIFICATION.md §3).

Keys hold only hashes, never raw phone numbers or IPs.
"""

from __future__ import annotations

import time

from django.conf import settings
from django.core.cache import cache
from rest_framework.throttling import BaseThrottle, SimpleRateThrottle

from apps.audit.services import client_ip, hash_ip


def _hit(key: str, limit: int, window: int) -> tuple[bool, int]:
    """Fixed-window counter. Returns (allowed, retry_after_seconds)."""
    bucket = int(time.time() // window)
    k = f"rl:{key}:{bucket}"
    cache.add(k, 0, timeout=window + 1)
    count = cache.incr(k)
    if count > limit:
        return False, window - int(time.time() % window)
    return True, 0


def _parse(rate: str) -> tuple[int, int]:
    n, period = rate.split("/")
    seconds = {"s": 1, "sec": 1, "min": 60, "m": 60, "hour": 3600, "h": 3600, "day": 86400}
    return int(n), seconds[period]


class MultiRateThrottle(BaseThrottle):
    """Several (scope, identity, rate) limits checked together."""

    def limits(self, request, view) -> list[tuple[str, str]]:
        raise NotImplementedError

    def allow_request(self, request, view):
        self.wait_s = 0
        for key, rate in self.limits(request, view):
            limit, window = _parse(rate)
            ok, retry = _hit(key, limit, window)
            if not ok:
                self.wait_s = max(self.wait_s, retry)
        return self.wait_s == 0

    def wait(self):
        return self.wait_s or None


class IpThrottle(MultiRateThrottle):
    scope = "anon"

    def limits(self, request, view):
        ip = hash_ip(client_ip(request))
        scope = getattr(view, "throttle_scope", None) or self.scope
        return [(f"{scope}:ip:{ip}", settings.RATE_LIMITS[scope])]


class OtpRequestThrottle(MultiRateThrottle):
    """1/min and 5/hour per phone; 20/hour per IP. The phone hash is put on
    the request by the view after validation."""

    def limits(self, request, view):
        ip = hash_ip(client_ip(request))
        out = [(f"otp_ip:{ip}", settings.RATE_LIMITS["otp_ip"])]
        ph = getattr(request, "phone_hash_for_throttle", None)
        if ph:
            out += [
                (f"otp_phone_min:{ph}", settings.RATE_LIMITS["otp_phone_min"]),
                (f"otp_phone_hour:{ph}", settings.RATE_LIMITS["otp_phone_hour"]),
            ]
        return out


class UserScopedThrottle(SimpleRateThrottle):
    """Per-user limit for a view's ``throttle_scope`` (default ``user``)."""

    scope = "user"

    def get_rate(self):
        return settings.RATE_LIMITS[self.scope]

    def allow_request(self, request, view):
        self.scope = getattr(view, "throttle_scope", None) or "user"
        self.rate = self.get_rate()
        self.num_requests, self.duration = self.parse_rate(self.rate)
        return super().allow_request(request, view)

    def get_cache_key(self, request, view):
        u = request.user
        if not (u and getattr(u, "is_authenticated", False)):
            return None
        return f"throttle_{self.scope}_{u.pk}"

    def parse_rate(self, rate):
        return _parse(rate)
