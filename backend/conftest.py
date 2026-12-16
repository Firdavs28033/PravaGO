"""Project-wide pytest fixtures: API clients, signed-in learners, content."""

from __future__ import annotations

import uuid

import pytest
from django.core.cache import cache
from rest_framework.test import APIClient

from apps.accounts.sms import MemorySender

DEVICE = {"platform": "android", "app_version": "0.2.0"}


@pytest.fixture(autouse=True)
def _clean_cache_and_outboxes():
    cache.clear()
    MemorySender.outbox.clear()
    from apps.notifications.services import MemorySender as PushMemory

    PushMemory.sent.clear()
    yield
    cache.clear()


@pytest.fixture
def api():
    return APIClient()


def otp_login(client: APIClient, phone: str, *, guest_refresh: str | None = None) -> dict:
    r = client.post("/api/v1/auth/otp/request", {"phone": phone}, format="json")
    assert r.status_code == 202, r.content
    code = MemorySender.outbox[-1][1]
    body = {
        "challenge_id": r.json()["challenge_id"],
        "phone": phone,
        "code": code,
        "device": DEVICE,
    }
    if guest_refresh:
        body["guest_refresh_token"] = guest_refresh
    r = client.post("/api/v1/auth/otp/verify", body, format="json")
    assert r.status_code == 200, r.content
    cache.clear()  # rate-limit counters must not leak into the test body
    return r.json()


def authed(tokens: dict) -> APIClient:
    c = APIClient()
    c.credentials(HTTP_AUTHORIZATION=f"Bearer {tokens['access_token']}")
    return c


@pytest.fixture
def learner(db, api):
    """(client, tokens) for a signed-in phone account on one device."""
    t = otp_login(api, "+998901234567")
    return authed(t), t


@pytest.fixture
def make_learner(db):
    counter = {"n": 0}

    def _make(phone: str | None = None):
        counter["n"] += 1
        p = phone or f"+99890{counter['n']:07d}"
        t = otp_login(APIClient(), p)
        return authed(t), t

    return _make


@pytest.fixture
def guest(db, api):
    r = api.post("/api/v1/auth/guest", {"device": DEVICE}, format="json")
    assert r.status_code == 201, r.content
    cache.clear()
    t = r.json()
    return authed(t), t


@pytest.fixture
def content(db, tmp_path):
    """Two published [SYNTHETIC] questions with their options."""
    from apps.content.models import Question
    from apps.content.services import importer
    from apps.content.tests.conftest import NOW, SVG, make_payload

    root = tmp_path / "media"
    root.mkdir()
    (root / "img-1.svg").write_bytes(SVG)
    author, reviewer = importer.system_users()
    importer.import_data(
        make_payload(n_questions=3),
        author=author,
        reviewer=reviewer,
        media_root=root,
        publish_synthetic=True,
        today=NOW.date(),
    )
    out = []
    for q in Question.objects.select_related("current_published_revision").order_by("public_code"):
        rev = q.current_published_revision
        opts = list(rev.options.order_by("position"))
        out.append(
            {
                "question_id": str(q.id),
                "revision_id": str(rev.id),
                "topic_id": str(q.topic_id),
                "correct": str(next(o.id for o in opts if o.is_correct)),
                "wrong": str(next(o.id for o in opts if not o.is_correct)),
            }
        )
    return out


def attempt_event(q: dict, *, correct: bool = True, cid: str | None = None, **over) -> dict:
    payload = {
        "session_id": str(uuid.uuid4()),
        "mode": "topic",
        "source_id": q["topic_id"],
        "question_id": q["question_id"],
        "revision_id": q["revision_id"],
        "topic_id": q["topic_id"],
        "selected_option_id": q["correct"] if correct else q["wrong"],
        "pack_version": 2,
        "response_ms": 4200,
        "answered_at": "2026-12-15T10:00:00Z",
    }
    payload.update(over)
    return {"client_event_id": cid or str(uuid.uuid4()), "type": "attempt", "payload": payload}


def post_sync(client: APIClient, events: list, key: str | None = None):
    return client.post(
        "/api/v1/sync/events",
        {"events": events},
        format="json",
        HTTP_IDEMPOTENCY_KEY=key or uuid.uuid4().hex,
    )
