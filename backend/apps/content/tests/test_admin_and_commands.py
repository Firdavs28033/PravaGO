"""CMS (Django Admin) workflow and management-command smoke tests."""

import json
import stat

import pytest
from django.contrib.admin.sites import site
from django.contrib.auth import get_user_model
from django.core.management import call_command
from django.test import RequestFactory, override_settings
from django.urls import reverse

from apps.content.admin import QuestionRevisionAdmin
from apps.content.models import ContentPack, QuestionRevision, SigningKey
from apps.content.services import signing, text

from .conftest import make_payload

pytestmark = pytest.mark.django_db


@pytest.fixture
def admin_users():
    User = get_user_model()
    a = User.objects.create_superuser("editor", password=None)
    r = User.objects.create_superuser("chief", password=None)
    return a, r


def _request(user):
    req = RequestFactory().post("/")
    req.user = user
    req.session = {}
    req._messages = type("M", (), {"add": lambda *a, **k: None})()
    return req


def test_admin_non_draft_revision_is_read_only(run_import, admin_users):
    run_import(make_payload(n_questions=1), publish=True)
    rev = QuestionRevision.objects.get()
    ma = QuestionRevisionAdmin(QuestionRevision, site)
    req = _request(admin_users[0])
    ro = ma.get_readonly_fields(req, rev)
    assert "difficulty" in ro and "rule_clauses" in ro
    for inline in ma.get_inline_instances(req, rev):
        assert not inline.has_add_permission(req, rev)
        assert not inline.has_change_permission(req, rev)
        assert not inline.has_delete_permission(req, rev)
    assert not ma.has_delete_permission(req, rev)


def test_admin_actions_run_workflow(run_import, admin_users):
    editor, chief = admin_users
    run_import(make_payload(n_questions=1))
    QuestionRevision.objects.update(author=editor)
    ma = QuestionRevisionAdmin(QuestionRevision, site)
    qs = QuestionRevision.objects.all()
    ma.submit_for_review(_request(editor), qs)
    ma.approve(_request(editor), QuestionRevision.objects.all())  # author: refused
    assert QuestionRevision.objects.get().status == "in_review"
    ma.approve(_request(chief), QuestionRevision.objects.all())
    ma.publish(_request(chief), QuestionRevision.objects.all())
    assert QuestionRevision.objects.get().status == "published"
    ma.create_new_revision(_request(editor), QuestionRevision.objects.all())
    assert list(QuestionRevision.objects.values_list("revision_no", "status")) == [
        (1, "published"),
        (2, "draft"),
    ]


@override_settings(ROOT_URLCONF="apps.content.tests.admin_urls")
def test_admin_changelist_pages_render(client, run_import, admin_users):
    run_import(make_payload(n_questions=1), publish=True)
    client.force_login(admin_users[0])
    for name in ["question", "questionrevision", "ticket", "sign", "signingkey", "contentpack"]:
        resp = client.get(reverse(f"admin:content_{name}_changelist"))
        assert resp.status_code == 200, name
    rev = QuestionRevision.objects.get()
    resp = client.get(reverse("admin:content_questionrevision_change", args=[rev.pk]))
    assert resp.status_code == 200


def test_commands_keys_import_build(tmp_path, media_root):
    keys_dir = tmp_path / ".keys"
    call_command(
        "content_keys", out=str(keys_dir), root_key_id="root-t", key_id="cpk-t", valid_days=30
    )
    for name in ("root-t.key", "cpk-t.key"):
        assert stat.S_IMODE((keys_dir / name).stat().st_mode) == 0o600
    key = SigningKey.objects.get()
    assert key.status == "active"
    assert "PRIVATE" not in key.public_key and len(signing.unb64(key.public_key)) == 32

    payload = tmp_path / "content.json"
    payload.write_text(json.dumps(make_payload(n_questions=2)), encoding="utf-8")
    call_command("import_content", str(payload), media_root=str(media_root), publish_synthetic=True)
    out = tmp_path / "packs"
    call_command(
        "build_content_pack",
        channel="dev",
        pack_version=1,
        key_id="cpk-t",
        key_file=str(keys_dir / "cpk-t.key"),
        out=str(out),
        media_root=str(media_root),
    )
    assert (out / "dev" / "1.sqlite").is_file()
    assert ContentPack.objects.get().pack_version == 1
    rl = tmp_path / "revocations.txt"
    call_command(
        "build_revocation_list",
        channel="dev",
        list_version=1,
        root_key_id="root-t",
        root_key_file=str(keys_dir / "root-t.key"),
        out=str(rl),
    )
    assert rl.read_text().strip()


def test_transliteration_keeps_marker_and_maps_letters():
    assert text.uz_latn_to_cyrl("[SYNTHETIC] Oʻng tomonga yoʻl") == "[SYNTHETIC] Ўнг томонга йўл"
    assert text.uz_latn_to_cyrl("Ekin shamol choy") == "Экин шамол чой"


def test_content_hash_is_option_order_independent():
    a = {"correct": True, "text": {"ru": "Да"}}
    b = {"correct": False, "text": {"ru": "Нет"}}
    assert text.content_hash({"ru": "x"}, [a, b]) == text.content_hash({"ru": " X "}, [b, a])
