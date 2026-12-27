"""Daily quotas and the global monthly spend cap."""

from __future__ import annotations

import datetime as dt
import math

from django.conf import settings
from django.db import transaction
from django.utils import timezone

from ..models import MonthlySpend, QuotaUsage


class BudgetExceeded(Exception):
    pass


# --- Daily quota (Asia/Tashkent days) ---------------------------------------


def day_start(now: dt.datetime | None = None) -> dt.datetime:
    local = timezone.localtime(now)
    return local.replace(hour=0, minute=0, second=0, microsecond=0)


def daily_limit(user) -> int:
    return settings.AI_DAILY_QUOTA["guest" if user.is_guest else "free"]


def quota(user) -> dict:
    today = day_start()
    used = (
        QuotaUsage.objects.filter(user=user, date=today.date())
        .values_list("used", flat=True)
        .first()
    )
    limit = daily_limit(user)
    return {
        "limit": limit,
        "remaining": max(0, limit - (used or 0)),
        "resets_at": (today + dt.timedelta(days=1)).isoformat(),
    }


@transaction.atomic
def try_charge(user) -> bool:
    QuotaUsage.objects.get_or_create(user=user, date=day_start().date())
    row = QuotaUsage.objects.select_for_update().get(user=user, date=day_start().date())
    if row.used >= daily_limit(user):
        return False
    row.used += 1
    row.save(update_fields=["used"])
    return True


@transaction.atomic
def refund(user) -> None:
    row = QuotaUsage.objects.select_for_update().filter(user=user, date=day_start().date()).first()
    if row is not None and row.used > 0:
        row.used -= 1
        row.save(update_fields=["used"])


# --- Monthly provider budget -------------------------------------------------


def price_micro_usd(provider, input_tokens: int, output_tokens: int) -> int:
    return math.ceil(input_tokens * provider.input_price + output_tokens * provider.output_price)


def worst_case(provider, request) -> int:
    """Upper bound: a token is at least one UTF-8 byte; the output is capped."""
    chars = len(request.system.encode()) + len(request.user.encode())
    chars += len(str(request.schema).encode()) + 1000
    one = price_micro_usd(provider, chars, request.max_output_tokens)
    return one * provider.max_attempts


def _month() -> dt.date:
    return dt.datetime.now(dt.UTC).date().replace(day=1)


@transaction.atomic
def reserve(amount: int) -> dt.date:
    month = _month()
    if amount == 0:
        return month
    MonthlySpend.objects.get_or_create(month=month)
    row = MonthlySpend.objects.select_for_update().get(month=month)
    if row.committed_micro_usd + amount > settings.AI_MONTHLY_BUDGET_USD * 1_000_000:
        raise BudgetExceeded
    row.committed_micro_usd += amount
    row.save(update_fields=["committed_micro_usd"])
    return month


@transaction.atomic
def settle(month: dt.date, reserved: int, actual: int) -> None:
    if reserved == actual:
        return
    row = MonthlySpend.objects.select_for_update().get(month=month)
    row.committed_micro_usd = max(0, row.committed_micro_usd - reserved + actual)
    row.save(update_fields=["committed_micro_usd"])
