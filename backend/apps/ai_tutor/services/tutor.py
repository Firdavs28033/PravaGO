"""AI tutor use cases (ARCHITECTURE §7, FR-AI-1…7)."""

from __future__ import annotations

import hashlib
import re
import uuid
from typing import Any

from django.conf import settings
from django.core.cache import cache

from apps.content.models import QuestionRevision
from apps.content.services.text import FORBIDDEN, normalize
from apps.core.exceptions import ApiError
from apps.knowledge.services import kb as knowledge
from apps.knowledge.services.kb import Evidence

from ..models import (
    OptionExplanation,
    RequestLog,
    ReviewStatus,
    UniversalExplanation,
    UserMessage,
)
from ..providers import get_provider
from . import budget, gateway, prompts

MAX_MESSAGE = 500
_LOCK_S = 90
_FAILED_S = 600

# Fallback reasons (API contract).
INSUFFICIENT = "insufficient_evidence"
UNAVAILABLE = "ai_unavailable"
QUOTA = "quota_exceeded"

_PII = [
    re.compile(r"[\w.+-]+@[\w-]+\.[\w.-]+"),
    re.compile(r"(?<!\w)@\w{4,}"),
    re.compile(r"\+?\d(?:[\s()-]?\d){8,}"),  # phone, card and passport-like numbers
]


def _key(*parts: Any) -> str:
    return hashlib.sha256("|".join(str(p) for p in parts).encode()).hexdigest()


def scrub(message: str) -> str:
    """Drop control characters and obvious personal data before the message
    is stored or sent to a provider (SECURITY §10)."""
    message = FORBIDDEN.sub(" ", message)
    for p in _PII:
        message = p.sub("…", message)
    return re.sub(r"\s+", " ", message).strip()


def get_revision(revision_id) -> QuestionRevision:
    S = QuestionRevision.Status
    rev = (
        QuestionRevision.objects.filter(pk=revision_id, status__in=(S.PUBLISHED, S.SUPERSEDED))
        .select_related("question")
        .prefetch_related("translations", "options__translations", "rule_clauses")
        .first()
    )
    if rev is None:
        raise ApiError(404, "question_not_found")
    return rev


def _chosen(revision: QuestionRevision, option_id):
    """The learner's wrong option, or None (no choice, or the right one)."""
    if option_id is None:
        return None
    option = next((o for o in revision.options.all() if o.pk == option_id), None)
    if option is None:
        raise ApiError(400, "option_mismatch")
    return None if option.is_correct else option


def _refs(evidence: list[Evidence]) -> list[dict[str, str]]:
    seen, out = set(), []
    for e in evidence:
        if (e.document, e.clause) in seen:
            continue
        seen.add((e.document, e.clause))
        excerpt = e.text if len(e.text) <= 400 else e.text[:399].rstrip() + "…"
        out.append(
            {
                "document": e.document,
                "clause": e.clause,
                "version_label": e.version_label,
                "excerpt": excerpt,
            }
        )
    return out


def question_text(revision: QuestionRevision, lang: str) -> str:
    q = prompts.question_data(revision, lang)
    return " ".join([q["text"], *(o["text"] for o in q["options"])])


# --- Explanations --------------------------------------------------------------


def _educational(revision: QuestionRevision, lang: str, evidence: list[Evidence]) -> dict:
    """The editorially reviewed text shipped with the question."""
    tr = next(t for t in revision.translations.all() if t.lang == lang)
    per_option = []
    for o in revision.options.all():
        why = next(t.why_incorrect for t in o.translations.all() if t.lang == lang)
        if why:
            per_option.append({"option_id": str(o.pk), "is_correct": o.is_correct, "reason": why})
    return {
        "explanation_id": str(revision.pk),
        "target_type": "educational",
        "cache": "hit",
        "correct_reasoning": tr.explanation,
        "per_option": per_option,
        "simple_summary": "",
        "rule_refs": _refs(evidence),
    }


def _covers(reviewed: dict, revision: QuestionRevision, chosen) -> bool:
    """Whether the reviewed text answers everything that was asked."""
    explained = {o["option_id"] for o in reviewed["per_option"]}
    needed = [chosen] if chosen else [o for o in revision.options.all() if not o.is_correct]
    return bool(reviewed["correct_reasoning"]) and all(str(o.pk) in explained for o in needed)


def _ai_response(row, revision: QuestionRevision, *, hit: bool) -> dict:
    correct = {str(o.pk): o.is_correct for o in revision.options.all()}
    p = row.payload
    return {
        "explanation_id": str(row.pk),
        "target_type": "ai_option" if isinstance(row, OptionExplanation) else "ai_universal",
        "source": "ai_unreviewed",
        "cache": "hit" if hit else "miss",
        "insufficient_evidence": False,
        "fallback_reason": None,
        "correct_reasoning": p["correct_reasoning"],
        "per_option": [{**o, "is_correct": correct[o["option_id"]]} for o in p["per_option"]],
        "simple_summary": p["simple_summary"],
        "rule_refs": p["rule_refs"],
    }


def _opened_today(user, key: str) -> bool:
    return RequestLog.objects.filter(
        user=user,
        cache_key=key,
        status=RequestLog.Status.OK,
        created_at__gte=budget.day_start(),
    ).exists()


def _evidence_for(kb, revision: QuestionRevision, lang: str) -> list[Evidence]:
    linked = knowledge.linked_evidence(kb, revision, lang)
    if linked:
        return linked
    hits = knowledge.search(kb, question_text(revision, lang), lang)
    return [h for h in hits if h.confidence >= settings.AI_MIN_CONFIDENCE]


def explain(user, revision: QuestionRevision, lang: str, option_id=None) -> dict:
    """Explanation for one question. ``user`` is None for background
    pre-generation (no quota)."""
    chosen = _chosen(revision, option_id)
    kb = knowledge.active()
    evidence = _evidence_for(kb, revision, lang) if kb else []
    linked = [e for e in evidence if e.confidence == 1.0]
    reviewed = _educational(revision, lang, linked)
    if _covers(reviewed, revision, chosen):
        return {
            **reviewed,
            "source": "reviewed",
            "insufficient_evidence": False,
            "fallback_reason": None,
        }

    def fallback(reason: str) -> dict:
        return {
            **reviewed,
            "source": "static_fallback",
            "insufficient_evidence": reason == INSUFFICIENT,
            "fallback_reason": reason,
        }

    if not evidence:
        return fallback(INSUFFICIENT)
    provider = get_provider()
    if provider is None:
        return fallback(UNAVAILABLE)

    pv = prompts.prompt_version(provider)
    if chosen is None:
        model, kind = UniversalExplanation, "universal"
        key = _key("u1", revision.pk, lang, kb.version, pv)
    else:
        model, kind = OptionExplanation, "option"
        key = _key("o1", revision.pk, chosen.pk, lang, kb.version, pv)
    log_fields = {
        "user": user,
        "kind": kind,
        "question_revision": revision,
        "cache_key": key,
    }

    row = model.objects.filter(cache_key=key).first()
    if row is not None:
        if row.review_status == ReviewStatus.REJECTED:
            return fallback(UNAVAILABLE)
        if row.payload["insufficient_evidence"]:
            return fallback(INSUFFICIENT)
        # Re-opening an answer on the same day is free.
        if user is not None and not _opened_today(user, key) and not budget.try_charge(user):
            return fallback(QUOTA)
        RequestLog.objects.create(
            **log_fields, cache_hit=True, provider=provider.name, model_id=row.model_id,
            status=RequestLog.Status.OK,
        )  # fmt: skip
        return _ai_response(row, revision, hit=True)

    if cache.get(f"ai:failed:{key}"):
        return fallback(UNAVAILABLE)
    # One paid call per explanation, however many learners ask at once.
    lock, token = f"ai:lock:{key}", uuid.uuid4().hex
    if not cache.add(lock, token, _LOCK_S):
        raise ApiError(503, "ai_busy", "The explanation is being prepared.")
    try:
        if model.objects.filter(cache_key=key).exists():
            # Finished by another request between the lookup and the lock.
            return explain(user, revision, lang, option_id)
        if user is not None and not budget.try_charge(user):
            return fallback(QUOTA)
        try:
            data, cited, model_id = gateway.generate(
                provider,
                prompts.explanation_prompt(revision, lang, evidence, chosen and chosen.pk),
                evidence,
                context=question_text(revision, lang),
                log_fields=log_fields,
            )
        except gateway.Unavailable:
            cache.set(f"ai:failed:{key}", 1, _FAILED_S)
            if user is not None:
                budget.refund(user)
            return fallback(UNAVAILABLE)
        insufficient = data["insufficient_evidence"]
        ids = {f"O{i}": str(o.pk) for i, o in enumerate(revision.options.all(), start=1)}
        payload = {
            "insufficient_evidence": insufficient,
            "correct_reasoning": data["correct_reasoning"],
            "per_option": [
                {"option_id": ids[o["option"]], "reason": o["reason"]} for o in data["per_option"]
            ],
            "simple_summary": data["simple_summary"],
            "rule_refs": _refs(cited),
        }
        row, _ = model.objects.get_or_create(
            cache_key=key,
            defaults={
                "question_revision": revision,
                "lang": lang,
                "kb_version": kb.version,
                "prompt_version": pv,
                "model_id": model_id,
                "payload": payload,
                "cited_clause_ids": sorted({e.clause_id for e in cited}),
                **({"selected_option": chosen} if chosen else {}),
            },
        )
        if insufficient:
            if user is not None:
                budget.refund(user)
            return fallback(INSUFFICIENT)
        return _ai_response(row, revision, hit=False)
    finally:
        if cache.get(lock) == token:
            cache.delete(lock)


# --- Free-text messages ----------------------------------------------------------


def _message_response(
    *, message_id=None, source="static_fallback", reason=None, payload=None, refs=(), hit=False
) -> dict:
    payload = payload or {}
    return {
        "message_id": message_id,
        "target_type": "ai_user",
        "source": source,
        "cache": "hit" if hit else "miss",
        "insufficient_evidence": reason == INSUFFICIENT,
        "fallback_reason": reason,
        "answer": payload.get("answer", ""),
        "explanation": payload.get("explanation", ""),
        "rule_refs": payload.get("rule_refs", list(refs)),
    }


def _stored_message(row: UserMessage, *, hit: bool) -> dict:
    if row.payload["insufficient_evidence"]:
        return _message_response(reason=INSUFFICIENT, hit=hit)
    return _message_response(
        message_id=str(row.pk), source="ai_unreviewed", payload=row.payload, hit=hit
    )


def ask(user, message: str, lang: str, revision: QuestionRevision | None, option_id=None) -> dict:
    message = scrub(message)
    if not message:
        raise ApiError(400, "validation_error", "Empty message.")
    chosen = _chosen(revision, option_id) if revision is not None else None

    kb = knowledge.active()
    found = knowledge.search(kb, message, lang) if kb else []
    found = [e for e in found if e.confidence >= settings.AI_MIN_CONFIDENCE]
    linked = knowledge.linked_evidence(kb, revision, lang) if kb and revision is not None else []
    have = {e.chunk_id for e in linked}
    evidence = (linked + [e for e in found if e.chunk_id not in have])[:6]
    if not evidence:
        # Nothing in the verified rules matches: say so, at no cost.
        return _message_response(reason=INSUFFICIENT)

    provider = get_provider()
    if provider is None:
        # Without a model the matching rule clauses are still a useful answer.
        return _message_response(
            reason=UNAVAILABLE if found else INSUFFICIENT, refs=_refs(found[:3])
        )

    pv = prompts.prompt_version(provider)
    key = _key(
        "p1", user.pk, revision.pk if revision else "", chosen.pk if chosen else "", lang,
        kb.version, pv, hashlib.sha256(normalize(message).encode()).hexdigest(),
    )  # fmt: skip
    row = UserMessage.objects.filter(user_cache_key=key).first()
    if row is not None:
        return _stored_message(row, hit=True)

    lock, token = f"ai:lock:{key}", uuid.uuid4().hex
    if not cache.add(lock, token, _LOCK_S):
        raise ApiError(503, "ai_busy", "The answer is being prepared.")
    try:
        if (row := UserMessage.objects.filter(user_cache_key=key).first()) is not None:
            return _stored_message(row, hit=True)
        if not budget.try_charge(user):
            return _message_response(reason=QUOTA, refs=_refs(found[:3]))
        try:
            data, cited, model_id = gateway.generate(
                provider,
                prompts.message_prompt(message, lang, evidence, revision, chosen and chosen.pk),
                evidence,
                context=question_text(revision, lang) if revision is not None else "",
                log_fields={
                    "user": user,
                    "kind": "message",
                    "question_revision": revision,
                    "cache_key": key,
                },
            )
        except gateway.Unavailable as exc:
            # A billed failure keeps the charge, or a crafted message could
            # spend the budget without limit.
            if not exc.billed:
                budget.refund(user)
            return _message_response(reason=UNAVAILABLE, refs=_refs(found[:3]))
        row, _ = UserMessage.objects.get_or_create(
            user_cache_key=key,
            defaults={
                "user": user,
                "question_revision": revision,
                "selected_option": chosen,
                "lang": lang,
                "kb_version": kb.version,
                "prompt_version": pv,
                "message": message,
                "model_id": model_id,
                "payload": {
                    "insufficient_evidence": data["insufficient_evidence"],
                    "answer": data["answer"],
                    "explanation": data["explanation"],
                    "rule_refs": _refs(cited),
                },
            },
        )
        return _stored_message(row, hit=False)
    finally:
        if cache.get(lock) == token:
            cache.delete(lock)
