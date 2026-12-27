"""Synced learning history (docs/DATABASE_SCHEMA.md §4, ARCHITECTURE §4.3.3).

Every row below is created only by the sync ingest service, inside the same
transaction that records the idempotency row in ``SyncEvent``.
"""

import uuid

from django.conf import settings
from django.db import models

from apps.content.models import AnswerOption, Question, QuestionRevision, Topic


class EventType(models.TextChoices):
    ATTEMPT = "attempt", "Answered question"
    EXAM_SESSION = "exam_session", "Exam simulator run"
    SETTING = "setting", "Synced setting"


class SyncEvent(models.Model):
    """`sync_ingested_event`: one row per accepted client event.

    ``client_event_id`` is globally unique (not per user). ``user_seq`` is a
    gap-free, per-user ingest counter (assigned under a lock on the user's
    ``SyncCursor``) and is the cursor for ``GET /sync/state``. Merged guest
    events get new ``user_seq`` values so no device misses them.
    """

    id = models.BigAutoField(primary_key=True)
    client_event_id = models.UUIDField(unique=True)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="sync_events"
    )
    device = models.ForeignKey(
        "accounts.Device", on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    event_type = models.CharField(max_length=16, choices=EventType.choices)
    payload = models.JSONField()
    payload_sha256 = models.CharField(max_length=64)
    ingested_at = models.DateTimeField(auto_now_add=True)
    user_seq = models.BigIntegerField()

    class Meta:
        db_table = "sync_ingested_event"
        constraints = [
            models.UniqueConstraint(fields=["user", "user_seq"], name="uniq_sync_event_user_seq"),
        ]


class SyncCursor(models.Model):
    """Per-user ingest counter; its row lock serializes a user's sync batches."""

    user = models.OneToOneField(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, primary_key=True, related_name="+"
    )
    last_seq = models.BigIntegerField(default=0)

    class Meta:
        db_table = "sync_cursor"


class Attempt(models.Model):
    """Append-only answered question. ``is_correct`` is computed on the server
    from the exact revision the learner saw, never taken from the client."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    event = models.OneToOneField(SyncEvent, on_delete=models.CASCADE, related_name="attempt")
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="attempts"
    )
    session_id = models.UUIDField(db_index=True)
    mode = models.CharField(max_length=16)
    source_id = models.CharField(max_length=64, blank=True, default="")
    question = models.ForeignKey(Question, on_delete=models.PROTECT, related_name="+")
    revision = models.ForeignKey(QuestionRevision, on_delete=models.PROTECT, related_name="+")
    topic = models.ForeignKey(Topic, on_delete=models.PROTECT, related_name="+")
    selected_option = models.ForeignKey(
        AnswerOption, on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    is_correct = models.BooleanField()
    response_ms = models.PositiveIntegerField()
    answered_at = models.DateTimeField()
    pack_version = models.PositiveIntegerField()

    class Meta:
        db_table = "learning_attempt"
        indexes = [models.Index(fields=["user", "answered_at"], name="attempt_user_time")]


class ExamSessionRecord(models.Model):
    id = models.UUIDField(primary_key=True)  # the device's UUIDv7 session id
    event = models.OneToOneField(SyncEvent, on_delete=models.CASCADE, related_name="exam_session")
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="exam_sessions"
    )
    config_code = models.CharField(max_length=32)
    config_version = models.PositiveIntegerField()
    license_category = models.CharField(max_length=8)
    pack_version = models.PositiveIntegerField()
    question_count = models.PositiveSmallIntegerField()
    min_correct = models.PositiveSmallIntegerField()
    correct = models.PositiveSmallIntegerField()
    incorrect = models.PositiveSmallIntegerField()
    unanswered = models.PositiveSmallIntegerField()
    # Recomputed from the server's copy of the exam config.
    passed = models.BooleanField()
    end_reason = models.CharField(max_length=16)
    elapsed_sec = models.PositiveIntegerField()
    started_at = models.DateTimeField()
    finished_at = models.DateTimeField()

    class Meta:
        db_table = "learning_exam_session"


class UserSetting(models.Model):
    """Last-writer-wins synced setting (e.g. the study plan per category)."""

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="synced_settings"
    )
    key = models.CharField(max_length=64)
    value = models.TextField(blank=True)
    deleted = models.BooleanField(default=False)
    updated_at = models.DateTimeField()  # client time of the change
    event = models.ForeignKey(SyncEvent, on_delete=models.CASCADE, related_name="+")

    class Meta:
        db_table = "learning_user_setting"
        constraints = [
            models.UniqueConstraint(fields=["user", "key"], name="uniq_user_setting_key"),
        ]
