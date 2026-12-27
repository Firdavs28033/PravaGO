"""One guarded provider call: circuit breaker, budget, grounding, cost log."""

from __future__ import annotations

import time
from typing import Any

import structlog
from django.conf import settings
from django.core.cache import cache

from apps.knowledge.services.kb import Evidence

from ..models import RequestLog
from ..providers import LLMProvider, LLMRequest, ProviderError
from . import budget, grounding

log = structlog.get_logger(__name__)

_BREAKER = "ai:breaker"
_BREAKER_LIMIT = 5
_BREAKER_WINDOW = 60
# The provider may have billed these although no usage came back.
_MAYBE_BILLED = {"timeout", "connection"}


class Unavailable(Exception):
    """No usable answer. ``billed``: the call (possibly) cost money."""

    def __init__(self, code: str, *, billed: bool = False):
        self.code = code
        self.billed = billed
        super().__init__(code)


def circuit_open() -> bool:
    return cache.get(_BREAKER, 0) >= _BREAKER_LIMIT


def _failed() -> None:
    cache.add(_BREAKER, 0, _BREAKER_WINDOW)
    try:
        cache.incr(_BREAKER)
    except ValueError:  # expired between the two calls
        cache.set(_BREAKER, 1, _BREAKER_WINDOW)


def generate(
    provider: LLMProvider,
    prompt: tuple[str, str, dict[str, Any]],
    evidence: list[Evidence],
    *,
    context: str,
    log_fields: dict[str, Any],
) -> tuple[dict[str, Any], list[Evidence], str]:
    """Returns ``(data, cited evidence, model id)``. Must not be called inside
    a database transaction: the provider call can take many seconds."""
    if circuit_open():
        raise Unavailable("circuit_open")
    system, user, schema = prompt
    request = LLMRequest(system, user, schema, settings.AI_MAX_OUTPUT_TOKENS)
    reserved = budget.worst_case(provider, request)
    try:
        month = budget.reserve(reserved)
    except budget.BudgetExceeded:
        log.warning("ai.budget_exhausted")
        raise Unavailable("budget") from None

    started = time.monotonic()
    row = RequestLog(provider=provider.name, model_id=provider.model_id, **log_fields)
    cost = reserved  # kept if anything unexpected happens below
    try:
        try:
            result = provider.generate_structured(request)
        except ProviderError as exc:
            _failed()
            row.input_tokens, row.output_tokens = exc.input_tokens, exc.output_tokens
            if exc.code not in _MAYBE_BILLED:
                cost = budget.price_micro_usd(provider, exc.input_tokens, exc.output_tokens)
            row.status, row.detail = RequestLog.Status.ERROR, exc.code
            raise Unavailable(exc.code, billed=cost > 0) from exc
        cache.delete(_BREAKER)
        row.model_id = result.model_id[:64]
        row.input_tokens, row.output_tokens = result.input_tokens, result.output_tokens
        cost = budget.price_micro_usd(provider, result.input_tokens, result.output_tokens)
        try:
            cited = grounding.check(result.data, schema, evidence, context=context)
        except grounding.Ungrounded as exc:
            row.status, row.detail = RequestLog.Status.DISCARDED, exc.code
            raise Unavailable(f"discarded_{exc.code}", billed=True) from exc
        row.status = (
            RequestLog.Status.INSUFFICIENT
            if result.data["insufficient_evidence"]
            else RequestLog.Status.OK
        )
        return result.data, cited, row.model_id
    except Unavailable:
        raise
    except Exception:
        _failed()
        row.status, row.detail = RequestLog.Status.ERROR, "internal"
        raise
    finally:
        budget.settle(month, reserved, cost)
        row.cost_micro_usd = cost
        row.latency_ms = int((time.monotonic() - started) * 1000)
        row.save()
        # Never log prompts or answers: they may hold the learner's words.
        log.info(
            "ai.call", kind=row.kind, status=row.status, detail=row.detail,
            cost_micro_usd=cost, latency_ms=row.latency_ms,
        )  # fmt: skip
