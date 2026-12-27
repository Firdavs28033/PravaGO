"""Flags, editorial decisions on AI text, retention."""

from __future__ import annotations

import datetime as dt

from django.core.exceptions import ValidationError
from django.db import transaction
from django.utils import timezone

from apps.audit import services as audit
from apps.content.models import QuestionRevision
from apps.content.services import workflow
from apps.core.exceptions import ApiError

from ..models import (
    Flag,
    OptionExplanation,
    RequestLog,
    ReviewStatus,
    UniversalExplanation,
    UserMessage,
)

MESSAGE_RETENTION_DAYS = 30
REQUEST_RETENTION_DAYS = 396  # 13 months


def flag(user, target_type: str, target_id, reason: str, comment: str) -> Flag:
    T = Flag.Target
    found = {
        T.EDUCATIONAL: lambda: QuestionRevision.objects.filter(
            pk=target_id, status__in=("published", "superseded")
        ),
        T.AI_UNIVERSAL: lambda: UniversalExplanation.objects.filter(pk=target_id),
        T.AI_OPTION: lambda: OptionExplanation.objects.filter(pk=target_id),
        # Only one's own chat answers exist from a learner's point of view.
        T.AI_USER: lambda: UserMessage.objects.filter(pk=target_id, user=user),
    }[target_type]()
    if not found.exists():
        raise ApiError(404, "explanation_not_found")
    row, _ = Flag.objects.update_or_create(
        user=user,
        target_type=target_type,
        target_id=target_id,
        defaults={"reason": reason, "comment": comment, "status": Flag.Status.OPEN},
    )
    return row


def reject(row: UniversalExplanation | OptionExplanation, *, actor) -> None:
    if row.review_status != ReviewStatus.UNREVIEWED:
        raise ValidationError(f"Already {row.review_status}.")
    row.review_status = ReviewStatus.REJECTED
    row.save(update_fields=["review_status"])
    audit.record("ai.explanation_rejected", actor=actor, target_type="ai", target_id=row.pk)


@transaction.atomic
def promote(row: UniversalExplanation | OptionExplanation, *, actor) -> QuestionRevision:
    """Copy AI text into a new *draft* revision authored by ``actor``. The
    draft is marked machine-translated, so it cannot be submitted before the
    editor has read it, and a second person must approve it."""
    if row.review_status != ReviewStatus.UNREVIEWED or row.payload["insufficient_evidence"]:
        raise ValidationError("Only an unreviewed answer with content can be promoted.")
    draft = workflow.new_revision(
        row.question_revision, author=actor, change_note=f"From AI explanation {row.pk}"
    )
    old_positions = {str(o.pk): o.position for o in row.question_revision.options.all()}
    reasons = {old_positions[o["option_id"]]: o["reason"] for o in row.payload["per_option"]}
    tr = draft.translations.get(lang=row.lang)
    if isinstance(row, UniversalExplanation):
        parts = (row.payload["correct_reasoning"], row.payload["simple_summary"])
        tr.explanation = "\n".join(p for p in parts if p)
    tr.translation_status = tr.Status.MACHINE_DRAFT
    tr.save()
    for option in draft.options.filter(is_correct=False):
        if reason := reasons.get(option.position):
            ot = option.translations.get(lang=row.lang)
            ot.why_incorrect = reason
            ot.save()
    row.review_status = ReviewStatus.PROMOTED
    row.promoted_to_revision = draft
    row.save(update_fields=["review_status", "promoted_to_revision"])
    audit.record("ai.explanation_promoted", actor=actor, target_type="ai", target_id=row.pk)
    return draft


def purge_expired(now=None) -> tuple[int, int]:
    now = now or timezone.now()
    old = UserMessage.objects.filter(created_at__lt=now - dt.timedelta(MESSAGE_RETENTION_DAYS))
    ids = list(old.values_list("pk", flat=True))
    Flag.objects.filter(target_type=Flag.Target.AI_USER, target_id__in=ids).delete()
    UserMessage.objects.filter(pk__in=ids).delete()
    requests, _ = RequestLog.objects.filter(
        created_at__lt=now - dt.timedelta(REQUEST_RETENTION_DAYS)
    ).delete()
    return len(ids), requests


def delete_user_data(user) -> None:
    """Account deletion. Cost rows stay, without the user."""
    from ..models import QuotaUsage

    UserMessage.objects.filter(user=user).delete()
    Flag.objects.filter(user=user).delete()
    QuotaUsage.objects.filter(user=user).delete()
    RequestLog.objects.filter(user=user).update(user=None)


def export_user_data(user) -> dict:
    return {
        "ai_messages": [
            {
                "created_at": m.created_at.isoformat().replace("+00:00", "Z"),
                "lang": m.lang,
                "message": m.message,
                "answer": m.payload.get("answer", ""),
                "explanation": m.payload.get("explanation", ""),
            }
            for m in UserMessage.objects.filter(user=user).order_by("created_at")
        ],
        "ai_flags": [
            {
                "created_at": f.created_at.isoformat().replace("+00:00", "Z"),
                "target_type": f.target_type,
                "target_id": str(f.target_id),
                "reason": f.reason,
                "comment": f.comment,
            }
            for f in Flag.objects.filter(user=user).order_by("created_at")
        ],
    }
