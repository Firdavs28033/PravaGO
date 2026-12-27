import uuid
from datetime import UTC, datetime

import pytest
from django.core.management import call_command

from apps.accounts.models import Device, User
from apps.notifications import services
from conftest import attempt_event, post_sync

pytestmark = pytest.mark.django_db

# 19:00 in Tashkent (UTC+5)
AT_19 = datetime(2026, 12, 15, 14, 0, tzinfo=UTC)


def _register(client, hour=19, enabled=True):
    client.post(
        "/api/v1/me/devices",
        {
            "fcm_token": "tok_" + uuid.uuid4().hex,
            "reminder_hour": hour,
            "reminders_enabled": enabled,
        },
        format="json",
    )


def test_reminder_only_for_learners_who_have_not_practised_today(make_learner, content):
    idle, _ = make_learner()
    busy, _ = make_learner()
    late, _ = make_learner()
    off, _ = make_learner()
    _register(idle)
    _register(busy)
    _register(late, hour=21)
    _register(off, enabled=False)
    post_sync(busy, [attempt_event(content[0], answered_at="2026-12-15T05:00:00Z")])
    pushes = services.due_reminders(now=AT_19)
    assert len(pushes) == 1
    assert pushes[0].title == "Bugungi mashq"
    assert "+998" not in pushes[0].body


def test_reminder_language_and_guest_exclusion(make_learner):
    c, _ = make_learner()
    _register(c)
    User.objects.filter(is_guest=False).update(preferred_lang="ru")
    assert services.due_reminders(now=AT_19)[0].title == "Занятие на сегодня"
    Device.objects.update(revoked_at=AT_19)
    assert services.due_reminders(now=AT_19) == []


def test_command_dry_run(capsys):
    call_command("send_study_reminders", "--dry-run")
    assert "dry_run=True" in capsys.readouterr().out
