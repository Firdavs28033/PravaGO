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

from apps.content.models import AnswerOption, ExamConfig, Question, QuestionRevision

from ..models import Attempt, EventType, ExamSessionRecord, SyncCursor, SyncEvent, UserSetting
from .canonical import payload_sha256

MAX_BATCH = 500
ATTEMPT_MODES = frozenset(
    {
        "topic",
        "ticket",
        "mistakes",
        "exam",
        "review",
        "smart",
        "quick",
        "repeated",
        "placement",
        "marathon",
        "saved",
        "search",
    }
)
PLAN_KEY = re.compile(r"^learning\.plan\.[A-Za-z0-9]{1,8}$")
# One setting per saved (bookmarked) question. The question must exist, so
# the number of keys per learner is bounded by the question bank.
SAVED_PREFIX = "saved."
# "Clear progress": the setting's ``updated_at`` is the cut-off. Answers and
# exams up to it are erased here and on every device that pulls the setting.
RESET_KEY = "progress.reset"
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


@dataclass
class _Context:
    """Rows needed to validate one batch, fetched with a few queries."""

    revisions: dict[uuid.UUID, QuestionRevision]
    options: dict[uuid.UUID, AnswerOption]
    configs: dict[tuple[str, int], ExamConfig]
    session_ids: set[uuid.UUID]
    question_ids: set[uuid.UUID]


def _maybe_uuid(v) -> uuid.UUID | None:
    try:
        return uuid.UUID(v) if isinstance(v, str) else None
    except ValueError:
        return None


def _saved_question_id(key) -> uuid.UUID | None:
    """The question id of a canonical ``saved.<uuid>`` key, else None."""
    if not isinstance(key, str) or not key.startswith(SAVED_PREFIX):
        return None
    raw = key.removeprefix(SAVED_PREFIX)
    qid = _maybe_uuid(raw)
    return qid if qid is not None and str(qid) == raw else None


def _context(items: list[tuple]) -> _Context:
    rev_ids, session_ids, saved_ids = set(), set(), set()
    for _i, _cid, etype, p, _d in items:
        if etype == EventType.ATTEMPT and (r := _maybe_uuid(p.get("revision_id"))):
            rev_ids.add(r)
        elif etype == EventType.EXAM_SESSION and (sid := _maybe_uuid(p.get("id"))):
            session_ids.add(sid)
        elif etype == EventType.SETTING and (qid := _saved_question_id(p.get("key"))):
            saved_ids.add(qid)
    revisions = {
        r.id: r
        for r in QuestionRevision.objects.select_related("question")
        .filter(id__in=rev_ids)
        .exclude(status="draft")
    }
    options = {o.id: o for o in AnswerOption.objects.filter(revision_id__in=revisions)}
    configs = {
        (c.code, c.version): c
        for c in ExamConfig.objects.filter(status__in=["approved", "active", "retired"])
    }
    taken = set(ExamSessionRecord.objects.filter(id__in=session_ids).values_list("id", flat=True))
    questions = (
        set(Question.objects.filter(id__in=saved_ids).values_list("id", flat=True))
        if saved_ids
        else set()
    )
    return _Context(revisions, options, configs, taken, questions)


def _build_attempt(p: dict, now: datetime, ctx: _Context) -> Attempt:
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
    revision = ctx.revisions.get(_uuid(p["revision_id"]))
    if revision is None:
        raise Rejected("unknown_revision")
    if revision.question_id != _uuid(p["question_id"]):
        raise Rejected("revision_mismatch")
    if revision.question.topic_id != _uuid(p["topic_id"]):
        raise Rejected("revision_mismatch")
    option = None
    if p["selected_option_id"] not in ("", None):
        option = ctx.options.get(_uuid(p["selected_option_id"]))
        if option is None or option.revision_id != revision.id:
            raise Rejected("option_mismatch")
    return Attempt(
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


def _build_exam_session(p: dict, now: datetime, ctx: _Context) -> ExamSessionRecord:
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
    config = ctx.configs.get((_str(p["config_code"], 32), _int(p["config_version"], 1, 10_000)))
    if config is None:
        raise Rejected("unknown_exam_config")
    counts = [_int(p[k], 0, 1000) for k in ("correct", "incorrect", "unanswered")]
    if (
        p["license_category"] != config.license_category
        or _int(p["question_count"], 1, 1000) != config.question_count
        or _int(p["min_correct"], 1, 1000) != config.min_correct
        or sum(counts) != config.question_count
        or p["end_reason"] not in ("submitted", "timeUp", "mistakeLimit")
        # The app stops an exam only at the first mistake that rules out a pass.
        or (p["end_reason"] == "mistakeLimit" and counts[1] != config.max_incorrect + 1)
    ):
        raise Rejected("exam_config_mismatch")
    started, finished = _time(p["started_at"], now), _time(p["finished_at"], now)
    if finished < started:
        raise Rejected("invalid_payload")
    session_id = _uuid(p["id"])
    if session_id in ctx.session_ids:
        raise Rejected("duplicate_session_id")
    ctx.session_ids.add(session_id)
    return ExamSessionRecord(
        id=session_id,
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


def _validate_setting(p: dict, now: datetime, ctx: _Context) -> tuple[str, str, bool, datetime]:
    _fields(p, {"key", "value", "deleted", "updated_at"})
    key = _str(p["key"], 64)
    if not isinstance(p["deleted"], bool):
        raise Rejected("invalid_payload")
    if key == RESET_KEY:
        if p["value"] != "" or p["deleted"]:
            raise Rejected("invalid_payload")
    elif not PLAN_KEY.match(key):
        qid = _saved_question_id(key)
        if qid is None:
            raise Rejected("invalid_payload")
        if qid not in ctx.question_ids:
            raise Rejected("unknown_question")
    return key, _str(p["value"], 4096), p["deleted"], _time(p["updated_at"], now)


def apply_setting(user, event: SyncEvent, p: dict, now: datetime, ctx: _Context) -> None:
    """Last-writer-wins by client ``updated_at``; ties broken by event id."""
    key, value, deleted, updated = _validate_setting(p, now, ctx)
    current = (
        UserSetting.objects.select_for_update()
        .select_related("event")
        .filter(user=user, key=key)
        .first()
    )
    if current is None:
        UserSetting.objects.create(
            user=user, key=key, value=value, deleted=deleted, updated_at=updated, event=event
        )
        return
    newer = (updated, str(event.client_event_id)) > (
        current.updated_at,
        str(current.event.client_event_id),
    )
    if newer:
        current.value, current.deleted = value, deleted
        current.updated_at, current.event = updated, event
        current.save(update_fields=["value", "deleted", "updated_at", "event"])


def _purge_reset(user) -> None:
    """Erase the answers and exams covered by the learner's last reset.

    Their ``SyncEvent`` rows stay with an empty payload, so a device that
    retries an old upload gets ``duplicate`` instead of restoring the data.
    """
    cutoff = (
        UserSetting.objects.filter(user=user, key=RESET_KEY)
        .values_list("updated_at", flat=True)
        .first()
    )
    if cutoff is None:
        return
    attempts = Attempt.objects.filter(user=user, answered_at__lte=cutoff)
    exams = ExamSessionRecord.objects.filter(user=user, finished_at__lte=cutoff)
    event_ids = [
        *attempts.values_list("event_id", flat=True),
        *exams.values_list("event_id", flat=True),
    ]
    if not event_ids:
        return
    attempts.delete()
    exams.delete()
    SyncEvent.objects.filter(id__in=event_ids).update(payload={})


def _build(etype: str, p: dict, now: datetime, ctx: _Context):
    """Validate an event; returns the unsaved child row (None for settings)."""
    if etype == EventType.ATTEMPT:
        return _build_attempt(p, now, ctx)
    if etype == EventType.EXAM_SESSION:
        return _build_exam_session(p, now, ctx)
    _validate_setting(p, now, ctx)
    return None


# ---------------------------------------------------------------------------
# Ingest
# ---------------------------------------------------------------------------


def _lock_cursor(user) -> SyncCursor:
    SyncCursor.objects.get_or_create(user=user)
    return SyncCursor.objects.select_for_update().get(user=user)


def _parse(raw) -> tuple | EventResult:
    """Envelope checks. Returns (cid, type, payload, digest) or a rejection."""
    if not isinstance(raw, dict) or set(raw) - {
        "client_event_id",
        "type",
        "payload",
        "payload_sha256",
    }:
        cid = raw.get("client_event_id", "") if isinstance(raw, dict) else ""
        return EventResult(str(cid), "rejected", "invalid_event")
    cid_raw = raw.get("client_event_id")
    cid = _maybe_uuid(cid_raw)
    if cid is None:
        return EventResult(str(cid_raw or ""), "rejected", "invalid_event")
    etype, payload = raw.get("type"), raw.get("payload")
    if etype not in EventType.values or not isinstance(payload, dict):
        return EventResult(str(cid), "rejected", "invalid_event")
    digest = payload_sha256(payload)
    if raw.get("payload_sha256") not in (None, digest):
        return EventResult(str(cid), "rejected", "hash_mismatch")
    return cid, etype, payload, digest


def ingest_batch(user, device, events: list) -> list[EventResult]:
    """Ingest a batch with a constant number of queries (prefetch, then bulk
    inserts). If a concurrent batch of another user inserted one of the same
    ids meanwhile, the batch falls back to one savepoint per event."""
    now = timezone.now()
    results: list[EventResult | None] = [None] * len(events)
    items = []
    for i, raw in enumerate(events):
        parsed = _parse(raw)
        if isinstance(parsed, EventResult):
            results[i] = parsed
        else:
            items.append((i, *parsed))
    with transaction.atomic():
        cursor = _lock_cursor(user)
        existing = {
            e.client_event_id: e
            for e in SyncEvent.objects.filter(client_event_id__in=[it[1] for it in items])
        }
        ctx = _context(items)
        seen: dict[uuid.UUID, tuple] = {}
        new = []  # (index, SyncEvent, child or None)
        seq = cursor.last_seq
        for i, cid, etype, payload, digest in items:
            prior = existing.get(cid)
            prior_key = (
                (prior.user_id, prior.payload_sha256, prior.event_type) if prior else seen.get(cid)
            )
            if prior_key is not None:
                same = prior_key == (user.id, digest, etype)
                results[i] = EventResult(
                    str(cid),
                    "duplicate" if same else "conflict",
                    None if same else "idempotency_conflict",
                )
                continue
            try:
                child = _build(etype, payload, now, ctx)
            except Rejected as r:
                results[i] = EventResult(str(cid), "rejected", r.code)
                continue
            seen[cid] = (user.id, digest, etype)
            seq += 1
            event = SyncEvent(
                client_event_id=cid,
                user=user,
                device=device,
                event_type=etype,
                payload=payload,
                payload_sha256=digest,
                user_seq=seq,
            )
            new.append((i, event, child))
        try:
            with transaction.atomic():
                SyncEvent.objects.bulk_create([ev for _i, ev, _c in new])
                attempts, exams = [], []
                for _i, ev, child in new:
                    if child is None:
                        apply_setting(user, ev, ev.payload, now, ctx)
                        continue
                    child.event, child.user = ev, user
                    (attempts if isinstance(child, Attempt) else exams).append(child)
                Attempt.objects.bulk_create(attempts)
                ExamSessionRecord.objects.bulk_create(exams)
            for i, ev, _c in new:
                results[i] = EventResult(str(ev.client_event_id), "accepted")
            cursor.last_seq = seq
        except IntegrityError:
            for i, _ev, _c in new:
                results[i] = _ingest_one(user, device, cursor, events[i], now)
        cursor.save(update_fields=["last_seq"])
        _purge_reset(user)
    return results  # type: ignore[return-value]


def _ingest_one(user, device, cursor: SyncCursor, raw, now: datetime) -> EventResult:
    """Slow path: one savepoint per event (used after a concurrent conflict)."""
    cid, etype, payload, digest = _parse(raw)
    existing = SyncEvent.objects.filter(client_event_id=cid).first()
    if existing is not None:
        same = (existing.user_id, existing.payload_sha256, existing.event_type) == (
            user.id,
            digest,
            etype,
        )
        return EventResult(
            str(cid), "duplicate" if same else "conflict", None if same else "idempotency_conflict"
        )
    try:
        with transaction.atomic():
            ctx = _context([(0, cid, etype, payload, digest)])
            child = _build(etype, payload, now, ctx)
            event = SyncEvent.objects.create(
                client_event_id=cid,
                user=user,
                device=device,
                event_type=etype,
                payload=payload,
                payload_sha256=digest,
                user_seq=cursor.last_seq + 1,
            )
            if child is None:
                apply_setting(user, event, payload, now, ctx)
            else:
                child.event, child.user = event, user
                child.save(force_insert=True)
    except Rejected as r:
        return EventResult(str(cid), "rejected", r.code)
    except IntegrityError:
        return EventResult(str(cid), "conflict", "idempotency_conflict")
    cursor.last_seq += 1
    return EventResult(str(cid), "accepted")


# ---------------------------------------------------------------------------
# Pull
# ---------------------------------------------------------------------------


def pull(user, since: int, limit: int) -> dict:
    rows = list(
        SyncEvent.objects.filter(user=user, user_seq__gt=since)
        .exclude(payload={})  # erased by a progress reset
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
            if s.key == RESET_KEY:
                # The guest's reset must not erase the account's own history.
                SyncEvent.objects.filter(id=s_event.id).update(payload={})
                continue
            apply_setting(account, s_event, payload, timezone.now() + timedelta(days=1))
        _purge_reset(account)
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
