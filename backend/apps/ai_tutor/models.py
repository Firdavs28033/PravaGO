"""AI tutor storage (docs/DATABASE_SCHEMA.md §5).

AI text lives only in these tables, apart from reviewed educational content,
and becomes reviewed only by promotion into a new editorial revision.
"""

import uuid

from django.conf import settings
from django.db import models
from django.db.models import Q

from apps.content.models import LANG_CHOICES, AnswerOption, QuestionRevision


class ReviewStatus(models.TextChoices):
    UNREVIEWED = "unreviewed"
    REJECTED = "rejected"  # never served again under the same cache key
    PROMOTED = "promoted"


class _SharedExplanation(models.Model):
    """Shared by all users: contains no user data."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    cache_key = models.CharField(max_length=64, unique=True)
    question_revision = models.ForeignKey(
        QuestionRevision, on_delete=models.PROTECT, related_name="+"
    )
    lang = models.CharField(max_length=8, choices=LANG_CHOICES)
    kb_version = models.PositiveIntegerField()
    prompt_version = models.CharField(max_length=96)
    model_id = models.CharField(max_length=64)
    payload = models.JSONField()
    cited_clause_ids = models.JSONField(default=list)
    review_status = models.CharField(
        max_length=16, choices=ReviewStatus.choices, default=ReviewStatus.UNREVIEWED
    )
    promoted_to_revision = models.ForeignKey(
        QuestionRevision, on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        abstract = True

    def __str__(self):
        return f"{self.question_revision} ({self.lang})"


class UniversalExplanation(_SharedExplanation):
    class Meta:
        db_table = "ai_universal_explanation"


class OptionExplanation(_SharedExplanation):
    selected_option = models.ForeignKey(AnswerOption, on_delete=models.PROTECT, related_name="+")

    class Meta:
        db_table = "ai_option_explanation"


class UserMessage(models.Model):
    """A learner's own question and its answer. Never shared between users,
    deleted after 30 days and with the account."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="ai_messages"
    )
    question_revision = models.ForeignKey(
        QuestionRevision, on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    selected_option = models.ForeignKey(
        AnswerOption, on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    lang = models.CharField(max_length=8, choices=LANG_CHOICES)
    kb_version = models.PositiveIntegerField()
    prompt_version = models.CharField(max_length=96)
    user_cache_key = models.CharField(max_length=64, unique=True)
    message = models.TextField()
    payload = models.JSONField()
    model_id = models.CharField(max_length=64)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        db_table = "ai_user_message"


class RequestLog(models.Model):
    """One served AI answer or provider call. Holds no message text."""

    class Status(models.TextChoices):
        OK = "ok"
        INSUFFICIENT = "insufficient_evidence"
        DISCARDED = "discarded"  # failed schema or grounding checks
        ERROR = "error"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    # Null for background generation and after account deletion.
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    kind = models.CharField(max_length=16)  # universal | option | message
    question_revision = models.ForeignKey(
        QuestionRevision, on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    cache_key = models.CharField(max_length=64)
    cache_hit = models.BooleanField(default=False)
    provider = models.CharField(max_length=32)
    model_id = models.CharField(max_length=64, blank=True, default="")
    input_tokens = models.PositiveIntegerField(default=0)
    output_tokens = models.PositiveIntegerField(default=0)
    cost_micro_usd = models.PositiveBigIntegerField(default=0)
    latency_ms = models.PositiveIntegerField(default=0)
    status = models.CharField(max_length=24, choices=Status.choices)
    detail = models.CharField(max_length=64, blank=True, default="")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "ai_request"
        indexes = [
            models.Index(fields=["user", "created_at"], name="ai_request_user_time"),
            models.Index(fields=["created_at"], name="ai_request_time"),
        ]


class QuotaUsage(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    date = models.DateField()  # Asia/Tashkent day
    used = models.PositiveIntegerField(default=0)

    class Meta:
        db_table = "ai_quota_usage"
        constraints = [models.UniqueConstraint(fields=["user", "date"], name="uniq_ai_quota_day")]


class MonthlySpend(models.Model):
    """Provider spend per calendar month (UTC). The worst-case price of a call
    is added before it is made and corrected afterwards, so concurrent calls
    cannot exceed the budget."""

    month = models.DateField(primary_key=True)
    committed_micro_usd = models.PositiveBigIntegerField(default=0)

    class Meta:
        db_table = "ai_monthly_spend"


class Flag(models.Model):
    class Target(models.TextChoices):
        EDUCATIONAL = "educational"  # target_id = question revision
        AI_UNIVERSAL = "ai_universal"
        AI_OPTION = "ai_option"
        AI_USER = "ai_user"

    class Reason(models.TextChoices):
        WRONG = "wrong"
        UNCLEAR = "unclear"
        OUTDATED = "outdated"
        OTHER = "other"

    class Status(models.TextChoices):
        OPEN = "open"
        ACCEPTED = "accepted"
        DISMISSED = "dismissed"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    target_type = models.CharField(max_length=16, choices=Target.choices)
    target_id = models.UUIDField()
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    reason = models.CharField(max_length=16, choices=Reason.choices)
    comment = models.CharField(max_length=500, blank=True, default="")
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.OPEN)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "ai_flag"
        constraints = [
            models.UniqueConstraint(
                fields=["user", "target_type", "target_id"], name="uniq_ai_flag_user_target"
            )
        ]
        indexes = [
            models.Index(
                fields=["created_at"], condition=Q(status="open"), name="ai_flag_open_queue"
            )
        ]
