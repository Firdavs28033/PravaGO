"""Guest identities, guest -> account merge, profile, deletion and export."""

from datetime import timedelta

import pytest
from django.utils import timezone

from apps.accounts.models import Device, RefreshToken, TelegramLoginRequest, User, UserStatus
from apps.accounts.services import accounts
from apps.accounts.telegram import FakeProvider
from apps.audit.models import AuditEvent
from apps.learning.models import Attempt, SyncEvent
from conftest import attempt_event, authed, post_sync, telegram_identity, tg_login, tg_start

pytestmark = pytest.mark.django_db


def test_guest_gets_tokens_but_no_learner_endpoints(guest):
    client, t = guest
    assert t["access_token"] and t["refresh_token"]
    assert User.objects.get().is_guest
    assert client.get("/api/v1/me").status_code == 403
    assert post_sync(client, []).status_code == 403
    assert client.post("/api/v1/auth/logout").status_code == 204


def test_guest_merge_moves_history_and_retires_guest(api, guest, content, make_learner):
    gclient, gt = guest
    gid = User.objects.get(is_guest=True).id
    # Guests cannot sync, so seed the guest's history directly (as an older
    # app version that synced guest data would have).
    from apps.learning.services import sync

    sync.ingest_batch(
        User.objects.get(pk=gid),
        None,
        [attempt_event(content[0]), attempt_event(content[1], correct=False)],
    )
    # The account already has history from another device.
    acc_client, _ = make_learner("+998935550000")
    assert post_sync(acc_client, [attempt_event(content[2])]).json()["accepted"] == 1
    since = acc_client.get("/api/v1/sync/state?since=0").json()["next_since"]

    t = tg_login(api, "+998935550000", guest_refresh=gt["refresh_token"])
    account = User.objects.get(phone_e164="+998935550000")
    assert Attempt.objects.filter(user=account).count() == 3
    assert not SyncEvent.objects.filter(user_id=gid).exists()
    g = User.objects.get(pk=gid)
    assert g.status == UserStatus.DELETED and not g.is_active
    assert not RefreshToken.objects.filter(user_id=gid, revoked_at__isnull=True).exists()
    # The account's existing device still sees the merged events after its cursor.
    pulled = acc_client.get(f"/api/v1/sync/state?since={since}").json()["events"]
    assert len(pulled) == 2
    assert authed(t).get("/api/v1/sync/state?since=0").json()["next_since"] == 3
    # The old guest token is dead.
    assert gclient.get("/api/v1/sync/state").status_code == 401
    ev = AuditEvent.objects.get(action="auth.login", actor_id=account.id, metadata__merged_events=2)
    assert ev.metadata["merged_guest"] == str(gid)


def test_merge_ignores_invalid_or_non_guest_refresh_token(api, make_learner):
    _, other = make_learner("+998935550001")
    t = tg_login(api, "+998935550002", guest_refresh=other["refresh_token"])
    assert t["new_account"] is True
    assert User.objects.get(phone_e164="+998935550001").status == UserStatus.ACTIVE


def test_me_patch_validates_and_rejects_unknown(learner):
    client, _ = learner
    r = client.patch("/api/v1/me", {"display_name": "Ali", "preferred_lang": "ru"}, format="json")
    assert r.status_code == 200 and r.json()["preferred_lang"] == "ru"
    assert client.patch("/api/v1/me", {"is_staff": True}, format="json").status_code == 400
    assert client.patch("/api/v1/me", {"preferred_lang": "en"}, format="json").status_code == 400
    assert not User.objects.get(phone_e164="+998901234567").is_staff


def _reauth(client, phone="+998901234567", **identity):
    """Start a deletion re-authentication; returns the confirm body."""
    r, verifier = tg_start(client, "/api/v1/me/deletion/telegram")
    assert r.status_code == 201, r.content
    code = f"re-{r.json()['state']}"
    FakeProvider.grant(code, telegram_identity(phone, **identity))
    return {"state": r.json()["state"], "code": code, "binding_verifier": verifier}


def test_deletion_requires_telegram_reauth_then_grace_then_purge(learner, content):
    client, _ = learner
    post_sync(client, [attempt_event(content[0])])
    body = _reauth(client)
    bad = {**body, "code": "unknown"}
    assert client.post("/api/v1/me/deletion", bad, format="json").status_code == 401
    body = _reauth(client)
    r = client.post("/api/v1/me/deletion", body, format="json")
    assert r.status_code == 202
    assert r.json()["status"] == "pending_deletion" and r.json()["deletion_scheduled_for"]
    user = User.objects.get(phone_e164="+998901234567")
    # Signed out everywhere: refresh tokens revoked and devices revoked.
    assert not RefreshToken.objects.filter(user=user, revoked_at__isnull=True).exists()
    assert client.get("/api/v1/me").status_code == 401
    # Within the grace period nothing is deleted.
    assert accounts.purge_due_accounts() == 0
    assert Attempt.objects.filter(user=user).exists()
    # After 7 days the data is gone and the account anonymized.
    later = timezone.now() + timedelta(days=7, minutes=1)
    assert accounts.purge_due_accounts(now=later) == 1
    user.refresh_from_db()
    assert user.status == UserStatus.DELETED and user.phone_e164 is None
    assert user.telegram_sub is None
    assert not Attempt.objects.filter(user=user).exists()
    assert not Device.objects.filter(user=user).exists()
    actions = set(AuditEvent.objects.values_list("action", flat=True))
    assert {"account.deletion_requested", "account.deleted"} <= actions


def test_sign_in_during_grace_and_cancel(learner, api):
    client, _ = learner
    r = client.post("/api/v1/me/deletion", _reauth(client), format="json")
    assert r.status_code == 202
    t = tg_login(api, "+998901234567")
    c = authed(t)
    assert c.get("/api/v1/me").json()["status"] == "pending_deletion"
    assert (
        c.post(
            "/api/v1/sync/events", {"events": []}, format="json", HTTP_IDEMPOTENCY_KEY="k" * 10
        ).status_code
        == 403
    )
    r = c.delete("/api/v1/me/deletion")
    assert r.status_code == 200 and r.json()["status"] == "active"
    assert accounts.purge_due_accounts(now=timezone.now() + timedelta(days=30)) == 0


def test_reauth_started_by_another_account_is_rejected(make_learner):
    a, _ = make_learner()
    b, _ = make_learner()
    body = _reauth(a)
    assert b.post("/api/v1/me/deletion", body, format="json").status_code == 401
    assert TelegramLoginRequest.objects.get(pk=body["state"]).consumed_at is None


def test_reauth_with_a_different_telegram_account_is_rejected(learner):
    client, _ = learner
    body = _reauth(client, sub="tg-someone-else")
    assert client.post("/api/v1/me/deletion", body, format="json").status_code == 401
    assert User.objects.get(phone_e164="+998901234567").status == UserStatus.ACTIVE


def test_stale_telegram_confirmation_is_rejected(learner):
    import time

    client, _ = learner
    body = _reauth(client, issued_at=int(time.time()) - 3600)
    assert client.post("/api/v1/me/deletion", body, format="json").status_code == 401


def test_login_request_cannot_confirm_deletion(learner, api):
    client, _ = learner
    r, verifier = tg_start(api)
    FakeProvider.grant("c1", telegram_identity("+998901234567"))
    body = {"state": r.json()["state"], "code": "c1", "binding_verifier": verifier}
    assert client.post("/api/v1/me/deletion", body, format="json").status_code == 401


def test_export_contains_only_own_data(make_learner, content):
    a, _ = make_learner("+998901000001")
    b, _ = make_learner("+998901000002")
    post_sync(a, [attempt_event(content[0])])
    post_sync(b, [attempt_event(content[1]), attempt_event(content[2])])
    r = a.get("/api/v1/me/export")
    assert r.status_code == 200 and r["Cache-Control"] == "no-store"
    data = r.json()
    assert data["account"]["phone"] == "+998901000001"
    assert data["account"]["telegram_linked"] is True
    assert len(data["attempts"]) == 1
    assert data["attempts"][0]["question_id"] == content[0]["question_id"]
    assert all("fcm" not in k for d in data["devices"] for k in d if k != "push_registered")
    assert AuditEvent.objects.filter(action="account.exported").count() == 1


def test_device_registration_moves_token_between_installations(make_learner):
    a, _ = make_learner()
    b, _ = make_learner()
    tok = "fcm_" + "x" * 40
    r = a.post("/api/v1/me/devices", {"fcm_token": tok, "reminder_hour": 20}, format="json")
    assert r.status_code == 200 and r.json()["reminder_hour"] == 20
    assert b.post("/api/v1/me/devices", {"fcm_token": tok}, format="json").status_code == 200
    assert Device.objects.filter(fcm_token=tok).count() == 1
    bad = a.post("/api/v1/me/devices", {"fcm_token": "<script>"}, format="json")
    assert bad.status_code == 400
