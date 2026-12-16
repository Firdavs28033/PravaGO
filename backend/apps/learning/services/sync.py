"""Outbox sync ingest and pull (ARCHITECTURE §4.3.3, DATABASE_SCHEMA §4).

Ingest of one batch runs in ONE transaction, serialized per user by a row
lock on ``SyncCursor``. For each event:

- a new ``client_event_id`` is recorded in ``SyncEvent`` and its side
  effects (attempt row, exam session, setting) are applied -> ``accepted``;
- an id already ingested for the same user with the same payload hash is a
  no-op -> ``duplicate``;
- an id already ingested with a different payload, type or user ->
  ``conflict`` (HTTP 409 code ``idempotency_conflict``), nothing applied;
- an invalid payload or one referencing unknown content -> ``rejected``
  with a machine code, nothing recorded (so a corrected client may retry).
"""

from __future__ import annotations

import re
import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta

from django.db import IntegrityError, transaction
from django.db.models import Count, F, Q
from django.utils import timezone
from django.utils.dateparse import parse_datetime

from apps.content.models import AnswerOption, ExamConfig, QuestionRevision

from ..models import Attempt, EventType, ExamSessionRecord, SyncCursor, SyncEvent, UserSetting
from .canonical import payload_sha256

MAX_BATCH = 500
ATTEMPT_MODES = frozenset(
    {"topic", "ticket", "mistakes", "exam", "review", "smart", "quick", "repeated", "placement"}
)
SETTING_KEY = re.compile(r"^learning\.plan\.[A-Za-z0-9]{1,8}$")
EARLIEST = datetime(2024, 1, 1, tzinfo=UTC)
MAX_RESPONSE_MS = 3_600_000


class Rejected(Exception):
    def __init__(self, code: str):
        super().__init__(code)
        self.code = code


@dataclass
class EventResult:
    client_event_id: str
    status: str
    code: str | None = None

    def as_dict(self) -> dict:
        d = {"client_event_id": self.client_event_id, "status": self.status}
        if self.code:
            d["code"] = self.code
        return d


# ---------------------------------------------------------------------------
# Payload validation (strict: unknown or missing fields are rejected)
# ---------------------------------------------------------------------------


def _fields(payload, required: set[str], optional: frozenset[str] = frozenset()) -> dict:
    if not isinstance(payload, dict):
        raise Rejected("invalid_payload")
    keys = set(payload)
    if not required <= keys or keys - required - optional:
        raise Rejected("invalid_payload")
    return payload


def _uuid(v) -> uuid.UUID:
    try:
        return uuid.UUID(str(v)) if isinstance(v, str) else _bad()
    except ValueError:
        raise Rejected("invalid_payload") from None


def _bad():
    raise Rejected("invalid_payload")


def _int(v, lo: int, hi: int) -> int:
    if isinstance(v, bool) or not isinstance(v, int) or not lo <= v <= hi:
        raise Rejected("invalid_payload")
    return v


def _str(v, max_len: int) -> str:
    if not isinstance(v, str) or len(v) > max_len:
        raise Rejected("invalid_payload")
    return v


def _time(v, now: datetime) -> datetime:
    """Client timestamps are clamped to the server receive time."""
    dt = parse_datetime(v) if isinstance(v, str) and len(v) <= 40 else None
    if dt is None or dt.tzinfo is None or dt < EARLIEST:
        raise Rejected("invalid_payload")
    return min(dt, now)


def _apply_attempt(event: SyncEvent, p: dict, now: datetime) -> None:
    _fields(
        p,
        {
            "session_id",
            "mode",
            "source_id",
            "question_id",
            "revision_id",
            "topic_id",
            "selected_option_id",
            "pack_version",
            "response_ms",
            "answered_at",
        },
    )
    if p["mode"] not in ATTEMPT_MODES:
        raise Rejected("invalid_payload")
    revision = (
        QuestionRevision.objects.select_related("question")
        .filter(pk=_uuid(p["revision_id"]))
        .first()
    )
    if revision is None or revision.status == "draft":
        raise Rejected("unknown_revision")
    if revision.question_id != _uuid(p["question_id"]):
        raise Rejected("revision_mismatch")
    if revision.question.topic_id != _uuid(p["topic_id"]):
        raise Rejected("revision_mismatch")
    option = None
    if p["selected_option_id"] not in ("", None):
        option = AnswerOption.objects.filter(
            pk=_uuid(p["selected_option_id"]), revision=revision
        ).first()
        if option is None:
            raise Rejected("option_mismatch")
    Attempt.objects.create(
        event=event,
        user=event.user,
        session_id=_uuid(p["session_id"]),
        mode=p["mode"],
        source_id=_str(p["source_id"], 64),
        question_id=revision.question_id,
        revision=revision,
        topic_id=revision.question.topic_id,
        selected_option=option,
        is_correct=bool(option and option.is_correct),
        response_ms=_int(p["response_ms"], 0, MAX_RESPONSE_MS),
        answered_at=_time(p["answered_at"], now),
        pack_version=_int(p["pack_version"], 0, 2**31 - 1),
    )


def _apply_exam_session(event: SyncEvent, p: dict, now: datetime) -> None:
    _fields(
        p,
        {
            "id",
            "config_code",
            "config_version",
            "license_category",
            "pack_version",
            "question_count",
            "min_correct",
            "correct",
            "incorrect",
            "unanswered",
            "end_reason",
            "elapsed_sec",
            "started_at",
            "finished_at",
        },
    )
    config = ExamConfig.objects.filter(
        code=_str(p["config_code"], 32),
        version=_int(p["config_version"], 1, 10_000),
        status__in=["approved", "active", "retired"],
    ).first()
    if config is None:
        raise Rejected("unknown_exam_config")
    counts = [_int(p[k], 0, 1000) for k in ("correct", "incorrect", "unanswered")]
    if (
        p["license_category"] != config.license_category
        or _int(p["question_count"], 1, 1000) != config.question_count
        or _int(p["min_correct"], 1, 1000) != config.min_correct
        or sum(counts) != config.question_count
        or p["end_reason"] not in ("submitted", "timeUp")
    ):
        raise Rejected("exam_config_mismatch")
    started, finished = _time(p["started_at"], now), _time(p["finished_at"], now)
    if finished < started:
        raise Rejected("invalid_payload")
    session_id = _uuid(p["id"])
    if ExamSessionRecord.objects.filter(pk=session_id).exists():
        raise Rejected("duplicate_session_id")
    ExamSessionRecord.objects.create(
        id=session_id,
        event=event,
        user=event.user,
        config_code=config.code,
        config_version=config.version,
        license_category=config.license_category,
        pack_version=_int(p["pack_version"], 0, 2**31 - 1),
        question_count=config.question_count,
        min_correct=config.min_correct,
        correct=counts[0],
        incorrect=counts[1],
        unanswered=counts[2],
        passed=counts[0] >= config.min_correct,
        end_reason=p["end_reason"],
        elapsed_sec=_int(p["elapsed_sec"], 0, 24 * 3600),
        started_at=started,
        finished_at=finished,
    )


def apply_setting(user, event: SyncEvent, p: dict, now: datetime) -> None:
    """Last-writer-wins by client ``updated_at``; ties broken by event id."""
    _fields(p, {"key", "value", "deleted", "updated_at"})
    key = _str(p["key"], 64)
    if not SETTING_KEY.match(key) or not isinstance(p["deleted"], bool):
        raise Rejected("invalid_payload")
    value = _str(p["value"], 4096)
    updated = _time(p["updated_at"], now)
    current = UserSetting.objects.select_for_update().filter(user=user, key=key).first()
    if current is None:
        UserSetting.objects.create(
            user=user, key=key, value=value, deleted=p["deleted"], updated_at=updated, event=event
        )
        return
    newer = (updated, str(event.client_event_id)) > (
        current.updated_at,
        str(current.event.client_event_id),
    )
    if newer:
        current.value, current.deleted = value, p["deleted"]
        current.updated_at, current.event = updated, event
        current.save(update_fields=["value", "deleted", "updated_at", "event"])


_APPLY = {
    EventType.ATTEMPT: lambda e, p, now: _apply_attempt(e, p, now),
    EventType.EXAM_SESSION: lambda e, p, now: _apply_exam_session(e, p, now),
    EventType.SETTING: lambda e, p, now: apply_setting(e.user, e, p, now),
}


# ---------------------------------------------------------------------------
# Ingest
# ---------------------------------------------------------------------------


def _lock_cursor(user) -> SyncCursor:
    SyncCursor.objects.get_or_create(user=user)
    return SyncCursor.objects.select_for_update().get(user=user)


def _ingest_one(user, device, cursor: SyncCursor, raw, now: datetime) -> EventResult:
    if not isinstance(raw, dict) or set(raw) - {
        "client_event_id",
        "type",
        "payload",
        "payload_sha256",
    }:
        return EventResult(
            str(raw.get("client_event_id", "")) if isinstance(raw, dict) else "",
            "rejected",
            "invalid_event",
        )
    cid_raw = raw.get("client_event_id")
    try:
        cid = uuid.UUID(cid_raw) if isinstance(cid_raw, str) else None
    except ValueError:
        cid = None
    if cid is None:
        return EventResult(str(cid_raw or ""), "rejected", "invalid_event")
    etype, payload = raw.get("type"), raw.get("payload")
    if etype not in EventType.values or not isinstance(payload, dict):
        return EventResult(str(cid), "rejected", "invalid_event")
    digest = payload_sha256(payload)
    if raw.get("payload_sha256") not in (None, digest):
        return EventResult(str(cid), "rejected", "hash_mismatch")

    existing = SyncEvent.objects.filter(client_event_id=cid).first()
    if existing is not None:
        same = (
            existing.user_id == user.id
            and existing.payload_sha256 == digest
            and existing.event_type == etype
        )
        return EventResult(
            str(cid), "duplicate" if same else "conflict", None if same else "idempotency_conflict"
        )
    try:
        with transaction.atomic():  # savepoint: a rejected event leaves no trace
            event = SyncEvent.objects.create(
                client_event_id=cid,
                user=user,
                device=device,
                event_type=etype,
                payload=payload,
                payload_sha256=digest,
                user_seq=cursor.last_seq + 1,
            )
            _APPLY[etype](event, payload, now)
    except Rejected as r:
        return EventResult(str(cid), "rejected", r.code)
    except IntegrityError:
        # Another user's batch inserted the same id concurrently.
        return EventResult(str(cid), "conflict", "idempotency_conflict")
    cursor.last_seq += 1
    return EventResult(str(cid), "accepted")


def ingest_batch(user, device, events: list) -> list[EventResult]:
    now = timezone.now()
    with transaction.atomic():
        cursor = _lock_cursor(user)
        results = [_ingest_one(user, device, cursor, raw, now) for raw in events]
        cursor.save(update_fields=["last_seq"])
    return results


# ---------------------------------------------------------------------------
# Pull
# ---------------------------------------------------------------------------


def pull(user, since: int, limit: int) -> dict:
    rows = list(
        SyncEvent.objects.filter(user=user, user_seq__gt=since)
        .select_related("attempt")
        .order_by("user_seq")[: limit + 1]
    )
    has_more = len(rows) > limit
    rows = rows[:limit]
    events = []
    for r in rows:
        item = {
            "seq": r.user_seq,
            "client_event_id": str(r.client_event_id),
            "type": r.event_type,
            "payload": r.payload,
        }
        if r.event_type == EventType.ATTEMPT:
            item["server"] = {"is_correct": r.attempt.is_correct}
        events.append(item)
    return {
        "events": events,
        "next_since": rows[-1].user_seq if rows else since,
        "has_more": has_more,
        "server_time": timezone.now().isoformat().replace("+00:00", "Z"),
    }


def reassign_to(guest, account) -> int:
    """Move a guest's synced history to ``account`` (guest -> account merge).
    Events get fresh ``user_seq`` values at the end of the account's stream."""
    moved = 0
    with transaction.atomic():
        cursor = _lock_cursor(account)
        _lock_cursor(guest)
        for ev in SyncEvent.objects.filter(user=guest).order_by("user_seq"):
            cursor.last_seq += 1
            ev.user, ev.user_seq = account, -cursor.last_seq  # temp: avoid unique clash
            ev.save(update_fields=["user", "user_seq"])
            moved += 1
        SyncEvent.objects.filter(user=account, user_seq__lt=0).update(user_seq=-F("user_seq"))
        Attempt.objects.filter(user=guest).update(user=account)
        ExamSessionRecord.objects.filter(user=guest).update(user=account)
        for s in UserSetting.objects.filter(user=guest).select_related("event"):
            payload = {
                "key": s.key,
                "value": s.value,
                "deleted": s.deleted,
                "updated_at": s.updated_at.isoformat(),
            }
            s_event = s.event
            s.delete()
            apply_setting(account, s_event, payload, timezone.now() + timedelta(days=1))
        cursor.save(update_fields=["last_seq"])
    return moved


def summary(user) -> dict:
    a = Attempt.objects.filter(user=user).aggregate(
        answered=Count("id"),
        correct=Count("id", filter=Q(is_correct=True)),
        questions=Count("question", distinct=True),
    )
    e = ExamSessionRecord.objects.filter(user=user).aggregate(
        exams=Count("id"), passed=Count("id", filter=Q(passed=True))
    )
    return {
        "answers": a["answered"],
        "correct_answers": a["correct"],
        "distinct_questions": a["questions"],
        "exams": e["exams"],
        "exams_passed": e["passed"],
    }
