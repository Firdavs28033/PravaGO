"""Outbox sync: idempotency, conflicts, two-device convergence, validation."""

import uuid

import pytest

from apps.content.models import QuestionRevision
from apps.learning.models import Attempt, ExamSessionRecord, SyncEvent, UserSetting
from apps.learning.services.canonical import payload_sha256
from conftest import attempt_event, post_sync

pytestmark = pytest.mark.django_db


def _pull_all(client, since=0):
    out = []
    while True:
        body = client.get(f"/api/v1/sync/state?since={since}&limit=2").json()
        out += body["events"]
        since = body["next_since"]
        if not body["has_more"]:
            return out, since


def test_batch_is_accepted_and_correctness_is_computed_server_side(learner, content):
    client, _ = learner
    ev_right = attempt_event(content[0], correct=True)
    ev_wrong = attempt_event(content[1], correct=False)
    r = post_sync(client, [ev_right, ev_wrong])
    assert r.status_code == 200
    assert r.json()["accepted"] == 2
    got = {str(a.event.client_event_id): a.is_correct for a in Attempt.objects.all()}
    assert got == {ev_right["client_event_id"]: True, ev_wrong["client_event_id"]: False}


def test_replaying_a_batch_is_a_no_op(learner, content):
    client, _ = learner
    events = [attempt_event(q) for q in content]
    assert post_sync(client, events).json()["accepted"] == 3
    # Same events, new request (e.g. the response was lost): all duplicates.
    r = post_sync(client, events)
    assert r.status_code == 200
    assert [x["status"] for x in r.json()["results"]] == ["duplicate"] * 3
    assert Attempt.objects.count() == 3 and SyncEvent.objects.count() == 3


def test_same_idempotency_key_replays_the_cached_response(learner, content):
    client, _ = learner
    events = [attempt_event(content[0])]
    r1 = post_sync(client, events, key="batch-0001")
    r2 = post_sync(client, events, key="batch-0001")
    assert r1.json() == r2.json() and r2.json()["accepted"] == 1
    # Same key, different body: refused.
    r3 = post_sync(client, [attempt_event(content[1])], key="batch-0001")
    assert r3.status_code == 422 and r3.json()["code"] == "idempotency_key_reused"
    assert Attempt.objects.count() == 1


def test_missing_idempotency_key_is_rejected(learner):
    client, _ = learner
    r = client.post("/api/v1/sync/events", {"events": []}, format="json")
    assert r.status_code == 400 and r.json()["code"] == "idempotency_key_required"


def test_same_event_id_with_different_payload_returns_409(learner, content):
    client, _ = learner
    cid = str(uuid.uuid4())
    assert post_sync(client, [attempt_event(content[0], cid=cid)]).json()["accepted"] == 1
    other = attempt_event(content[0], cid=cid, correct=False)
    ok = attempt_event(content[1])
    r = post_sync(client, [other, ok])
    assert r.status_code == 409
    res = r.json()["results"]
    assert res[0] == {"client_event_id": cid, "status": "conflict", "code": "idempotency_conflict"}
    assert res[1]["status"] == "accepted"
    # The original answer is untouched.
    assert Attempt.objects.get(event__client_event_id=cid).is_correct is True


def test_event_id_of_another_user_is_a_conflict_not_a_leak(make_learner, content):
    a, _ = make_learner()
    b, _ = make_learner()
    ev = attempt_event(content[0])
    post_sync(a, [ev])
    r = post_sync(b, [ev])
    assert r.status_code == 409
    assert Attempt.objects.count() == 1
    assert b.get("/api/v1/sync/state?since=0").json()["events"] == []


def test_two_devices_offline_converge_without_loss_or_duplicates(make_learner, api, content):
    from conftest import authed, tg_login

    phone = "+998977000000"
    d1, _ = make_learner(phone)
    d2 = authed(tg_login(api, phone))
    # Both devices answered offline; batches overlap after retries.
    e1 = [attempt_event(content[0]), attempt_event(content[1], correct=False)]
    e2 = [attempt_event(content[1]), attempt_event(content[2], correct=False)]
    assert post_sync(d1, e1).json()["accepted"] == 2
    assert post_sync(d2, e2).json()["accepted"] == 2
    assert post_sync(d1, e1 + e2).json()["duplicates"] == 4  # d1 retries with d2's events too
    all1, c1 = _pull_all(d1)
    all2, c2 = _pull_all(d2)
    ids = {e["client_event_id"] for e in e1 + e2}
    assert {e["client_event_id"] for e in all1} == ids == {e["client_event_id"] for e in all2}
    assert len(all1) == len(all2) == 4 and c1 == c2 == 4
    assert [e["seq"] for e in all1] == [1, 2, 3, 4]
    # Incremental pull from the cursor returns nothing new.
    assert d1.get(f"/api/v1/sync/state?since={c1}").json()["events"] == []
    pulled = {e["client_event_id"]: e for e in all1}
    for e in e1 + e2:
        assert pulled[e["client_event_id"]]["payload"] == e["payload"]


def test_client_hash_must_match_canonical_payload(learner, content):
    client, _ = learner
    ev = attempt_event(content[0])
    ev["payload_sha256"] = payload_sha256(ev["payload"])
    bad = attempt_event(content[1])
    bad["payload_sha256"] = "0" * 64
    res = post_sync(client, [ev, bad]).json()["results"]
    assert res[0]["status"] == "accepted"
    assert res[1] == {
        "client_event_id": bad["client_event_id"],
        "status": "rejected",
        "code": "hash_mismatch",
    }


@pytest.mark.parametrize(
    ("over", "code"),
    [
        ({"revision_id": str(uuid.uuid4())}, "unknown_revision"),
        ({"selected_option_id": str(uuid.uuid4())}, "option_mismatch"),
        ({"question_id": str(uuid.uuid4())}, "revision_mismatch"),
        ({"topic_id": str(uuid.uuid4())}, "revision_mismatch"),
        ({"mode": "cheat"}, "invalid_payload"),
        ({"response_ms": -1}, "invalid_payload"),
        ({"response_ms": True}, "invalid_payload"),
        ({"answered_at": "yesterday"}, "invalid_payload"),
        ({"answered_at": "2026-12-15T10:00:00"}, "invalid_payload"),  # no timezone
        ({"is_correct": True}, "invalid_payload"),  # client cannot send correctness
    ],
)
def test_invalid_attempts_are_rejected_individually(learner, content, over, code):
    client, _ = learner
    bad = attempt_event(content[0], **over)
    good = attempt_event(content[1])
    r = post_sync(client, [bad, good])
    assert r.status_code == 200
    assert r.json()["results"][0] == {
        "client_event_id": bad["client_event_id"],
        "status": "rejected",
        "code": code,
    }
    assert r.json()["results"][1]["status"] == "accepted"
    assert not SyncEvent.objects.filter(client_event_id=bad["client_event_id"]).exists()


def test_option_from_another_revision_is_rejected(learner, content):
    client, _ = learner
    ev = attempt_event(content[0], selected_option_id=content[1]["correct"])
    assert post_sync(client, [ev]).json()["results"][0]["code"] == "option_mismatch"


def test_future_timestamps_are_clamped(learner, content):
    client, _ = learner
    post_sync(client, [attempt_event(content[0], answered_at="2099-01-01T00:00:00Z")])
    from django.utils import timezone

    assert Attempt.objects.get().answered_at <= timezone.now()


def test_unanswered_attempt_is_incorrect(learner, content):
    client, _ = learner
    post_sync(client, [attempt_event(content[0], selected_option_id="")])
    a = Attempt.objects.get()
    assert a.selected_option is None and a.is_correct is False


def test_batch_limits(learner, content):
    client, _ = learner
    too_many = [attempt_event(content[0]) for _ in range(501)]
    assert post_sync(client, too_many).status_code == 400
    assert post_sync(client, []).status_code == 400
    r = post_sync(
        client, ["not-an-object", {"client_event_id": "nope", "type": "attempt", "payload": {}}]
    )
    assert [x["status"] for x in r.json()["results"]] == ["rejected", "rejected"]


def _exam(**over):
    p = {
        "id": str(uuid.uuid4()),
        "config_code": "theory_b",
        "config_version": 1,
        "license_category": "B",
        "pack_version": 2,
        "question_count": 20,
        "min_correct": 18,
        "correct": 18,
        "incorrect": 1,
        "unanswered": 1,
        "end_reason": "submitted",
        "elapsed_sec": 900,
        "started_at": "2026-12-15T10:00:00Z",
        "finished_at": "2026-12-15T10:15:00Z",
    }
    p.update(over)
    return {"client_event_id": str(uuid.uuid4()), "type": "exam_session", "payload": p}


def test_exam_session_pass_is_recomputed_from_server_config(learner):
    client, _ = learner
    r = post_sync(client, [_exam(), _exam(correct=17, incorrect=3, unanswered=0)])
    assert r.json()["accepted"] == 2
    assert sorted(ExamSessionRecord.objects.values_list("passed", flat=True)) == [False, True]


def test_exam_stopped_at_the_mistake_limit_is_a_fail(learner):
    client, _ = learner
    stopped = _exam(correct=4, incorrect=3, unanswered=13, end_reason="mistakeLimit")
    assert post_sync(client, [stopped]).json()["accepted"] == 1
    record = ExamSessionRecord.objects.get()
    assert (record.end_reason, record.passed) == ("mistakeLimit", False)


@pytest.mark.parametrize(
    ("over", "code"),
    [
        ({"min_correct": 10}, "exam_config_mismatch"),  # client tries an easier pass mark
        ({"license_category": "A1"}, "exam_config_mismatch"),  # B config for A1
        ({"correct": 20}, "exam_config_mismatch"),  # counts do not add up
        ({"end_reason": "mistakeLimit"}, "exam_config_mismatch"),  # only 1 mistake
        ({"end_reason": "other"}, "exam_config_mismatch"),
        ({"config_code": "theory_c"}, "unknown_exam_config"),
        ({"finished_at": "2026-12-15T09:00:00Z"}, "invalid_payload"),
    ],
)
def test_invalid_exam_sessions_are_rejected(learner, over, code):
    client, _ = learner
    assert post_sync(client, [_exam(**over)]).json()["results"][0]["code"] == code


def _setting(value, updated_at, key="learning.plan.b", deleted=False):
    return {
        "client_event_id": str(uuid.uuid4()),
        "type": "setting",
        "payload": {"key": key, "value": value, "deleted": deleted, "updated_at": updated_at},
    }


def test_settings_are_last_writer_wins(learner):
    client, _ = learner
    newer = _setting('{"minutes":30}', "2026-12-15T12:00:00Z")
    older = _setting('{"minutes":15}', "2026-12-15T11:00:00Z")
    post_sync(client, [newer])
    post_sync(client, [older])  # arrives later but was changed earlier
    assert UserSetting.objects.get().value == '{"minutes":30}'
    post_sync(client, [_setting("", "2026-12-15T13:00:00Z", deleted=True)])
    assert UserSetting.objects.get().deleted is True


def test_only_allow_listed_setting_keys(learner):
    client, _ = learner
    r = post_sync(client, [_setting("1", "2026-12-15T12:00:00Z", key="premium.until")])
    assert r.json()["results"][0]["code"] == "invalid_payload"


def test_progress_summary(learner, content):
    client, _ = learner
    post_sync(
        client, [attempt_event(content[0]), attempt_event(content[1], correct=False), _exam()]
    )
    assert client.get("/api/v1/progress/summary").json() == {
        "answers": 2,
        "correct_answers": 1,
        "distinct_questions": 2,
        "exams": 1,
        "exams_passed": 1,
    }


def test_pull_validates_parameters(learner):
    client, _ = learner
    assert client.get("/api/v1/sync/state?since=-1").status_code == 400
    assert client.get("/api/v1/sync/state?limit=0").status_code == 400
    assert client.get("/api/v1/sync/state?since=x").status_code == 400


def test_sync_rate_limit(learner, monkeypatch, content):
    from django.conf import settings

    monkeypatch.setitem(settings.RATE_LIMITS, "sync", "2/min")
    client, _ = learner
    assert client.get("/api/v1/sync/state").status_code == 200
    assert client.get("/api/v1/sync/state").status_code == 200
    r = client.get("/api/v1/sync/state")
    assert r.status_code == 429 and "Retry-After" in r


def test_fallback_path_after_a_concurrent_insert(learner, content, monkeypatch):
    """If the bulk insert hits a unique violation (another user's batch won a
    race), every event is retried on the one-savepoint-per-event path."""
    from django.db import IntegrityError

    client, _ = learner
    real = SyncEvent.objects.bulk_create
    calls = {"n": 0}

    def flaky(objs, *a, **kw):
        calls["n"] += 1
        if calls["n"] == 1:
            raise IntegrityError("simulated race")
        return real(objs, *a, **kw)

    monkeypatch.setattr(SyncEvent.objects, "bulk_create", flaky)
    events = [attempt_event(content[0]), attempt_event(content[1], correct=False)]
    events.append(_setting('{"minutes":20}', "2026-12-15T12:00:00Z"))
    r = post_sync(client, events)
    assert r.json()["accepted"] == 3
    assert Attempt.objects.count() == 2 and UserSetting.objects.count() == 1
    seqs = sorted(SyncEvent.objects.values_list("user_seq", flat=True))
    assert seqs == [1, 2, 3]


def test_duplicate_ids_inside_one_batch(learner, content):
    client, _ = learner
    ev = attempt_event(content[0])
    other = attempt_event(content[1], cid=ev["client_event_id"])
    r = post_sync(client, [ev, ev, other])
    assert [x["status"] for x in r.json()["results"]] == ["accepted", "duplicate", "conflict"]
    assert r.status_code == 409


def test_batch_of_500_uses_a_bounded_number_of_queries(
    learner, content, django_assert_max_num_queries
):
    client, _ = learner
    events = [attempt_event(content[i % 3]) for i in range(500)]
    with django_assert_max_num_queries(25):
        r = post_sync(client, events)
    assert r.json()["accepted"] == 500


# --- Saved questions and the MVP practice modes ----------------------------------------


def test_saved_questions_sync_as_settings(learner, content):
    client, _ = learner
    key = f"saved.{QuestionRevision.objects.first().question_id}"
    assert post_sync(client, [_setting("1", "2026-12-15T12:00:00Z", key=key)]).json()["accepted"]
    assert not UserSetting.objects.get(key=key).deleted
    post_sync(client, [_setting("", "2026-12-15T13:00:00Z", key=key, deleted=True)])
    assert UserSetting.objects.get(key=key).deleted
    events, _ = _pull_all(client)
    assert [e["payload"]["key"] for e in events] == [key, key]


@pytest.mark.parametrize(
    ("key", "code"),
    [
        (f"saved.{uuid.uuid4()}", "unknown_question"),
        ("saved.not-a-uuid", "invalid_payload"),
        ("saved.", "invalid_payload"),
    ],
)
def test_saved_key_must_name_a_known_question(learner, content, key, code):
    client, _ = learner
    r = post_sync(client, [_setting("1", "2026-12-15T12:00:00Z", key=key)])
    assert r.json()["results"][0]["code"] == code
    assert not UserSetting.objects.exists()


def test_saved_key_must_be_canonical(learner, content):
    """One question = one key: upper-case or dash-less ids are refused."""
    client, _ = learner
    qid = QuestionRevision.objects.first().question_id
    for raw in (str(qid).upper(), qid.hex):
        if raw == str(qid):
            continue
        r = post_sync(client, [_setting("1", "2026-12-15T12:00:00Z", key=f"saved.{raw}")])
        assert r.json()["results"][0]["code"] == "invalid_payload"


@pytest.mark.parametrize("mode", ["marathon", "saved", "search"])
def test_mvp_practice_modes_are_accepted(learner, content, mode):
    client, _ = learner
    event = attempt_event(content[0])
    event["payload"]["mode"] = mode
    event["payload_sha256"] = payload_sha256(event["payload"])
    assert post_sync(client, [event]).json()["accepted"] == 1


# --- Clear progress --------------------------------------------------------------------


def _reset(at):
    return _setting("", at, key="progress.reset")


def _at(event, when):
    event["payload"]["answered_at"] = when
    event["payload_sha256"] = payload_sha256(event["payload"])
    return event


def test_reset_erases_older_answers_and_exams_only(learner, content):
    client, _ = learner
    old = _at(attempt_event(content[0]), "2026-12-15T10:00:00Z")
    new = _at(attempt_event(content[1]), "2026-12-15T12:00:00Z")
    plan = _setting('{"minutes":30}', "2026-12-15T09:00:00Z")
    post_sync(client, [old, _exam(), new, plan])
    assert post_sync(client, [_reset("2026-12-15T11:00:00Z")]).json()["accepted"] == 1
    assert [str(a.event.client_event_id) for a in Attempt.objects.all()] == [new["client_event_id"]]
    assert not ExamSessionRecord.objects.exists()
    # Another device pulls only what is left, across page borders.
    events, _ = _pull_all(client)
    assert [e["type"] for e in events] == ["attempt", "setting", "setting"]
    # The erased answer itself is gone from the event log too.
    assert SyncEvent.objects.get(client_event_id=old["client_event_id"]).payload == {}


def test_answers_from_before_the_reset_never_come_back(learner, content):
    client, _ = learner
    old = _at(attempt_event(content[0]), "2026-12-15T10:00:00Z")
    late = _at(attempt_event(content[1]), "2026-12-15T10:30:00Z")
    # Answers and the reset in one batch, whatever their order.
    post_sync(client, [_reset("2026-12-15T11:00:00Z"), old])
    assert not Attempt.objects.exists()
    # A retry is a duplicate; an offline device's late upload is accepted and dropped.
    statuses = [x["status"] for x in post_sync(client, [old, late]).json()["results"]]
    assert statuses == ["duplicate", "accepted"]
    assert not Attempt.objects.exists()
    assert client.get("/api/v1/progress/summary").json()["answers"] == 0


def test_reset_of_one_learner_leaves_others_alone(make_learner, content):
    a, _ = make_learner()
    b, _ = make_learner()
    post_sync(a, [_at(attempt_event(content[0]), "2026-12-15T10:00:00Z")])
    post_sync(b, [_reset("2026-12-15T11:00:00Z")])
    assert Attempt.objects.count() == 1


def test_guest_reset_does_not_erase_the_account_on_merge(make_learner, content):
    from apps.learning.services.sync import pull, reassign_to

    account, _ = make_learner()
    guest, _ = make_learner()
    post_sync(account, [_at(attempt_event(content[0]), "2026-12-15T10:00:00Z")])
    post_sync(guest, [_reset("2026-12-15T11:00:00Z")])
    account_user = SyncEvent.objects.get(event_type="attempt").user
    reassign_to(SyncEvent.objects.get(event_type="setting").user, account_user)
    assert Attempt.objects.filter(user=account_user).count() == 1
    assert [e["type"] for e in pull(account_user, 0, 10)["events"]] == ["attempt"]


@pytest.mark.parametrize(("value", "deleted"), [("x", False), ("", True)])
def test_reset_has_no_value(learner, value, deleted):
    client, _ = learner
    ev = _setting(value, "2026-12-15T11:00:00Z", key="progress.reset", deleted=deleted)
    assert post_sync(client, [ev]).json()["results"][0]["code"] == "invalid_payload"
