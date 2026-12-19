"""Write audit events. Never put phone numbers, codes or tokens in metadata."""

from __future__ import annotations

import hashlib
import hmac

from django.conf import settings

from .models import AuditEvent


def hash_ip(ip: str | None) -> str:
    if not ip:
        return ""
    key = settings.PII_HASH_KEY.encode()
    return hmac.new(key, ip.encode(), hashlib.sha256).hexdigest()


def client_ip(request) -> str:
    # Behind the reverse proxy only the proxy-set header is trusted
    # (NUM_PROXIES); otherwise use the socket address.
    if settings.NUM_PROXIES and (fwd := request.META.get("HTTP_X_FORWARDED_FOR")):
        parts = [p.strip() for p in fwd.split(",") if p.strip()]
        if len(parts) >= settings.NUM_PROXIES:
            return parts[-settings.NUM_PROXIES]
    return request.META.get("REMOTE_ADDR", "")


def record(
    action: str,
    *,
    actor=None,
    target_type: str = "",
    target_id: str = "",
    request=None,
    **metadata,
) -> AuditEvent:
    return AuditEvent.objects.create(
        actor_id=getattr(actor, "id", actor),
        action=action,
        target_type=target_type,
        target_id=str(target_id),
        ip_hash=hash_ip(client_ip(request)) if request is not None else "",
        request_id=getattr(request, "request_id", "") if request is not None else "",
        metadata=metadata,
    )
