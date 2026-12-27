"""Daily study reminders over FCM (docs/ROADMAP.md Phase 5).

Delivery needs a Firebase project and a service account (free tier, but it
must be created by the PO; the credentials file must never be committed).
Until ``PUSH_PROVIDER`` is configured the sender is ``disabled`` and the
command only reports how many reminders would be sent.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime
from typing import Protocol
from zoneinfo import ZoneInfo

from django.conf import settings
from django.core.exceptions import ImproperlyConfigured
from django.db.models import Exists, OuterRef
from django.utils import timezone

from apps.accounts.models import Device, UserStatus
from apps.learning.models import Attempt

TASHKENT = ZoneInfo("Asia/Tashkent")

# Localized, generic text: no personal data in push payloads.
REMINDER_TEXT = {
    "uz_latn": ("Bugungi mashq", "Bugungi vazifangiz sizni kutmoqda — 10 daqiqa yetarli."),
    "uz_cyrl": ("Бугунги машқ", "Бугунги вазифангиз сизни кутмоқда — 10 дақиқа етарли."),
    "ru": ("Занятие на сегодня", "Задание на сегодня ждёт вас — хватит 10 минут."),
}


@dataclass(frozen=True)
class Push:
    token: str
    title: str
    body: str


class PushSender(Protocol):
    def send(self, pushes: list[Push]) -> int: ...


class DisabledSender:
    def send(self, pushes: list[Push]) -> int:
        return 0


class MemorySender:
    sent: list[Push] = []  # noqa: RUF012 - test inspection only

    def send(self, pushes: list[Push]) -> int:
        MemorySender.sent.extend(pushes)
        return len(pushes)


def get_sender() -> PushSender:
    provider = settings.PUSH_PROVIDER
    if provider == "disabled":
        return DisabledSender()
    if provider == "memory":
        return MemorySender()
    raise ImproperlyConfigured(f"Unknown PUSH_PROVIDER {provider!r}")


def due_reminders(now: datetime | None = None) -> list[Push]:
    """Devices whose reminder hour is now (Tashkent) and whose learner has not
    answered any question today."""
    local = (now or timezone.now()).astimezone(TASHKENT)
    day_start = local.replace(hour=0, minute=0, second=0, microsecond=0)
    answered_today = Attempt.objects.filter(user=OuterRef("user"), answered_at__gte=day_start)
    devices = (
        Device.objects.filter(
            revoked_at__isnull=True,
            reminders_enabled=True,
            reminder_hour=local.hour,
            user__is_guest=False,
            user__is_active=True,
            user__status=UserStatus.ACTIVE,
        )
        .exclude(fcm_token="")
        .annotate(done=Exists(answered_today))
        .filter(done=False)
        .select_related("user")
    )
    out = []
    for d in devices:
        title, body = REMINDER_TEXT.get(d.user.preferred_lang, REMINDER_TEXT["uz_latn"])
        out.append(Push(d.fcm_token, title, body))
    return out
