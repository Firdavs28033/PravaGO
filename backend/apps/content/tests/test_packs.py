"""Signed content packs: build refusals and verifier rules (ARCHITECTURE §4.3.1)."""

import json
import sqlite3
from datetime import timedelta

import pytest

from apps.content.models import ContentPack, License, Question, SigningKey
from apps.content.services import pack_builder, signing
from apps.content.services.pack_builder import PackBuildRefused, build_pack
from apps.content.services.pack_verifier import (
    Rejection,
    parse_revocation_list,
    verify_pack,
)

from .conftest import NOW, make_payload

pytestmark = pytest.mark.django_db


@pytest.fixture
def content(run_import):
    return run_import(make_payload(n_questions=3), publish=True)


def _build(keys, media_root, tmp_path, *, channel="dev", version=1, **kw):
    return build_pack(
        channel=channel,
        pack_version=version,
        signing_key_id="cpk-test",
        signing_private_key=keys["pack"],
        out_dir=tmp_path / "out",
        media_root=media_root,
        now=NOW,
        **kw,
    )


@pytest.fixture
def built(content, keys, media_root, tmp_path):
    b = _build(keys, media_root, tmp_path, minimum_app_version="0.1.0")
    return {
        "manifest": b.manifest_path.read_bytes(),
        "sig": b.signature_path.read_text(),
        "pack": b.sqlite_path.read_bytes(),
        "built": b,
    }


def _verify(built, keys, **overrides):
    args = {
        "manifest_bytes": built["manifest"],
        "signature": built["sig"],
        "pack_bytes": built["pack"],
        "root_public_keys": keys["roots"],
        "channel": "dev",
        "allow_synthetic": True,
        "app_version": "0.1.0+1",
        "highest_accepted_version": 0,
        "revocations": None,
        "now": NOW,
    }
    args.update(overrides)
    return verify_pack(**args)


# --- Builder -----------------------------------------------------------------------


def test_dev_pack_is_built_and_accepted(built, keys):
    v = _verify(built, keys)
    assert v.accepted, v.reason
    assert not v.expired
    m = json.loads(built["manifest"])
    assert m["contains_synthetic"] is True
    assert m["format"] == "pravago-content-pack/1"
    assert built["manifest"] == signing.canonical_json(m)
    pack = ContentPack.objects.get()
    assert pack.revisions.count() == 3


def test_pack_sqlite_contents(built):
    con = sqlite3.connect(built["built"].sqlite_path)
    try:
        assert con.execute("SELECT count(*) FROM questions").fetchone() == (3,)
        assert con.execute("SELECT count(*) FROM question_texts").fetchone() == (9,)
        assert con.execute("SELECT count(*) FROM options WHERE is_correct=1").fetchone() == (3,)
        assert con.execute("SELECT count(*) FROM media").fetchone() == (1,)
        assert con.execute("SELECT count(*) FROM signs").fetchone() == (1,)
        assert con.execute("SELECT count(*) FROM ticket_items").fetchone() == (3,)
        assert con.execute("SELECT count(*) FROM rule_refs").fetchone() == (3,)
        assert con.execute("SELECT value FROM meta WHERE key='schema_version'").fetchone() == ("4",)
    finally:
        con.close()


@pytest.mark.parametrize("channel", ["production", "beta"])
def test_production_pack_with_synthetic_content_is_refused(
    content, keys, media_root, tmp_path, channel
):
    with pytest.raises(PackBuildRefused, match="Synthetic"):
        _build(keys, media_root, tmp_path, channel=channel)
    assert not ContentPack.objects.exists()
    assert not (tmp_path / "out" / channel / "1.sqlite").exists()


def test_db_constraint_forbids_synthetic_production_pack(built):
    from django.db import IntegrityError, transaction

    pack = ContentPack.objects.get()
    with pytest.raises(IntegrityError), transaction.atomic():
        ContentPack.objects.filter(pk=pack.pk).update(channel="production")


def test_builder_refuses_rollback(built, keys, media_root, tmp_path):
    with pytest.raises(PackBuildRefused, match="rollback"):
        _build(keys, media_root, tmp_path, version=1)
    with pytest.raises(PackBuildRefused, match="rollback"):
        _build(keys, media_root, tmp_path, version=0)
    assert _build(keys, media_root, tmp_path, version=2).pack.pack_version == 2


def test_builder_refuses_revoked_key(content, keys, media_root, tmp_path):
    SigningKey.objects.update(status=SigningKey.Status.REVOKED)
    with pytest.raises(PackBuildRefused, match="not usable"):
        _build(keys, media_root, tmp_path)


def test_builder_refuses_mismatched_private_key(content, keys, media_root, tmp_path):
    with pytest.raises(PackBuildRefused, match="does not match"):
        build_pack(
            channel="dev",
            pack_version=1,
            signing_key_id="cpk-test",
            signing_private_key=signing.generate_key(),
            out_dir=tmp_path / "out",
            media_root=media_root,
            now=NOW,
        )


def test_builder_refuses_key_outside_validity(content, keys, media_root, tmp_path):
    with pytest.raises(PackBuildRefused, match="validity"):
        build_pack(
            channel="dev",
            pack_version=1,
            signing_key_id="cpk-test",
            signing_private_key=keys["pack"],
            out_dir=tmp_path / "out",
            media_root=media_root,
            now=NOW + timedelta(days=400),
        )


def test_builder_refuses_empty_content(keys, media_root, tmp_path):
    with pytest.raises(PackBuildRefused, match="No published"):
        _build(keys, media_root, tmp_path)


def test_builder_refuses_tampered_media(content, keys, media_root, tmp_path):
    (media_root / "img-1.svg").write_bytes(b"<svg/>")
    with pytest.raises(PackBuildRefused, match="checksum"):
        _build(keys, media_root, tmp_path)


def test_superseded_revision_not_in_pack(built, keys, media_root, tmp_path, users, run_import):
    p = make_payload(n_questions=3)
    p["questions"][0]["translations"]["ru"]["explanation"] = "Исправлено."
    run_import(p, publish=True)
    b = _build(keys, media_root, tmp_path, version=2)
    con = sqlite3.connect(b.sqlite_path)
    try:
        rows = con.execute("SELECT revision_no FROM questions WHERE public_code='Q-001'").fetchall()
    finally:
        con.close()
    assert rows == [(2,)]


# --- Verifier ----------------------------------------------------------------------


def test_tampered_pack_one_byte_is_rejected(built, keys):
    data = bytearray(built["pack"])
    data[len(data) // 2] ^= 0x01
    assert _verify(built, keys, pack_bytes=bytes(data)).reason == Rejection.HASH_MISMATCH


def test_tampered_manifest_is_rejected(built, keys):
    m = json.loads(built["manifest"])
    m["contains_synthetic"] = False
    v = _verify(built, keys, manifest_bytes=signing.canonical_json(m))
    assert v.reason == Rejection.BAD_SIGNATURE


def test_non_canonical_manifest_is_rejected(built, keys):
    pretty = json.dumps(json.loads(built["manifest"]), indent=2).encode()
    assert _verify(built, keys, manifest_bytes=pretty).reason == Rejection.MALFORMED


def test_garbage_manifest_is_rejected(built, keys):
    assert _verify(built, keys, manifest_bytes=b"{}").reason == Rejection.BAD_CERTIFICATE
    assert _verify(built, keys, manifest_bytes=b"\xff").reason == Rejection.MALFORMED


def test_wrong_signature_is_rejected(built, keys):
    other = signing.sign(signing.generate_key(), built["manifest"])
    assert _verify(built, keys, signature=other).reason == Rejection.BAD_SIGNATURE


def test_untrusted_root_is_rejected(built, keys):
    roots = {"root-test": signing.public_b64(signing.generate_key())}
    assert _verify(built, keys, root_public_keys=roots).reason == Rejection.BAD_CERTIFICATE


def test_lower_pack_version_rollback_is_rejected(built, keys):
    assert _verify(built, keys, highest_accepted_version=2).reason == Rejection.ROLLBACK
    # Re-verifying the same version (e.g. app restart) is fine.
    assert _verify(built, keys, highest_accepted_version=1).accepted


def test_expired_pack_is_accepted_but_flagged(built, keys):
    v = _verify(built, keys, now=NOW + timedelta(days=91))
    assert v.accepted and v.expired


def _revocations(keys, *, packs=(), key_ids=(), list_version=1, channel="dev"):
    encoded = signing.make_revocation_list(
        keys["root"],
        root_key_id="root-test",
        channel=channel,
        list_version=list_version,
        issued_at=NOW,
        revoked_pack_versions=list(packs),
        revoked_key_ids=list(key_ids),
    )
    return encoded


def test_revoked_key_is_rejected(built, keys):
    rl = parse_revocation_list(
        _revocations(keys, key_ids=["cpk-test"]), channel="dev", root_public_keys=keys["roots"]
    )
    assert _verify(built, keys, revocations=rl).reason == Rejection.KEY_REVOKED


def test_revoked_pack_is_rejected(built, keys):
    rl = parse_revocation_list(
        _revocations(keys, packs=[1]), channel="dev", root_public_keys=keys["roots"]
    )
    assert _verify(built, keys, revocations=rl).reason == Rejection.PACK_REVOKED


def test_revocation_list_must_be_root_signed_and_fresh(keys):
    enc = _revocations(keys, packs=[1], list_version=3)
    roots = keys["roots"]
    assert parse_revocation_list(enc, channel="dev", root_public_keys=roots).list_version == 3
    assert parse_revocation_list(enc, channel="staging", root_public_keys=roots) is None
    assert (
        parse_revocation_list(enc, channel="dev", root_public_keys=roots, min_list_version=4)
        is None
    )
    fake = {"root-test": signing.public_b64(signing.generate_key())}
    assert parse_revocation_list(enc, channel="dev", root_public_keys=fake) is None
    assert parse_revocation_list("not-base64!", channel="dev", root_public_keys=roots) is None


def test_wrong_channel_is_rejected(built, keys):
    assert _verify(built, keys, channel="production").reason == Rejection.WRONG_CHANNEL


def test_synthetic_pack_rejected_when_not_allowed(built, keys):
    assert _verify(built, keys, allow_synthetic=False).reason == Rejection.SYNTHETIC_NOT_ALLOWED


def test_app_too_old_is_rejected(content, keys, media_root, tmp_path):
    b = _build(keys, media_root, tmp_path, minimum_app_version="0.3.0")
    built = {
        "manifest": b.manifest_path.read_bytes(),
        "sig": b.signature_path.read_text(),
        "pack": b.sqlite_path.read_bytes(),
    }
    assert _verify(built, keys, app_version="0.2.9+5").reason == Rejection.APP_TOO_OLD
    assert _verify(built, keys, app_version="0.3.0").accepted


def test_certificate_must_cover_issue_time(content, keys, media_root, tmp_path):
    # A manifest claiming issue outside the certificate window is rejected even if signed.
    b = _build(keys, media_root, tmp_path)
    m = json.loads(b.manifest_path.read_bytes())
    m["issued_at"] = signing.iso(NOW + timedelta(days=500))
    body = signing.canonical_json(m)
    built = {
        "manifest": body,
        "sig": signing.sign(keys["pack"], body),
        "pack": b.sqlite_path.read_bytes(),
    }
    assert _verify(built, keys).reason == Rejection.CERTIFICATE_EXPIRED


def test_schema_version_constant():
    assert pack_builder.SCHEMA_VERSION == 4


def test_pack_ships_only_active_exam_configs(built):
    con = sqlite3.connect(built["built"].sqlite_path)
    try:
        rows = con.execute(
            "SELECT license_category, question_count, time_limit_sec, min_correct, "
            "max_incorrect, unanswered_counts_as_incorrect, free_answer_order "
            "FROM exam_configs ORDER BY license_category"
        ).fetchall()
    finally:
        con.close()
    assert rows == [("A1", 20, 1500, 16, 4, 1, 1), ("B", 20, 1500, 18, 2, 1, 1)]


# --- Preview of real questions that have no instructor review ----------------------


@pytest.fixture
def drafts(run_import):
    """Real (non-synthetic) drafts: 1 and 2 agree with the rules, 3 does not."""
    payload = make_payload(kind="partner", n_questions=3)
    for q, result in zip(
        payload["questions"], ["confirmed", "confirmed", "unconfirmed"], strict=True
    ):
        q["rules_check"] = {"result": result}
        for t in q["translations"].values():
            t["status"] = "machine_draft"
    payload["media"][0]["alt"] = {"uz_latn": "", "uz_cyrl": "", "ru": ""}
    payload["tickets"][0]["questions"] = ["Q-001", "Q-002"]
    payload["tickets"].append({**payload["tickets"][0], "code": "T-2", "questions": ["Q-003"]})
    return run_import(payload, drafts=True)


def test_preview_pack_has_only_questions_that_agree_with_the_rules(
    drafts, keys, media_root, tmp_path
):
    b = _build(keys, media_root, tmp_path, preview=True)
    m = json.loads(b.manifest_path.read_bytes())
    assert (m["contains_unreviewed"], m["contains_synthetic"]) == (True, False)
    con = sqlite3.connect(b.sqlite_path)
    try:
        rows = con.execute("SELECT public_code, review FROM questions ORDER BY 1").fetchall()
        assert rows == [("Q-001", "rules_text"), ("Q-002", "rules_text")]
        assert con.execute("SELECT code FROM tickets").fetchall() == [("T-1",)]
    finally:
        con.close()
    # Nothing was published on the way.
    assert not Question.objects.exclude(status=Question.Status.DRAFT).exists()


def test_preview_pack_is_refused_unless_allowed(drafts, keys, media_root, tmp_path):
    b = _build(keys, media_root, tmp_path, preview=True)
    files = {
        "manifest": b.manifest_path.read_bytes(),
        "sig": b.signature_path.read_text(),
        "pack": b.sqlite_path.read_bytes(),
    }
    assert _verify(files, keys).reason == Rejection.UNREVIEWED_NOT_ALLOWED
    assert _verify(files, keys, allow_unreviewed=True).accepted


@pytest.mark.parametrize("channel", ["staging", "beta", "production"])
def test_preview_is_for_the_dev_channel_only(drafts, keys, media_root, tmp_path, channel):
    with pytest.raises(PackBuildRefused, match="dev channel"):
        _build(keys, media_root, tmp_path, channel=channel, preview=True)
    with pytest.raises(PackBuildRefused, match="No published"):
        _build(keys, media_root, tmp_path, channel=channel)


def test_db_constraint_keeps_unreviewed_packs_in_dev(drafts, keys, media_root, tmp_path):
    from django.db import IntegrityError, transaction

    _build(keys, media_root, tmp_path, preview=True)
    with pytest.raises(IntegrityError), transaction.atomic():
        ContentPack.objects.update(channel="beta")


def test_preview_refuses_an_incomplete_question(run_import, keys, media_root, tmp_path):
    payload = make_payload(kind="partner", n_questions=1)
    payload["questions"][0]["rules_check"] = {"result": "confirmed"}
    payload["questions"][0]["translations"]["ru"]["explanation"] = ""
    run_import(payload, drafts=True)
    with pytest.raises(PackBuildRefused, match="Q-001: incomplete"):
        _build(keys, media_root, tmp_path, preview=True)


def test_preview_refuses_an_expired_licence(drafts, keys, media_root, tmp_path):
    License.objects.filter(code="TEST-OK").update(valid_until=NOW.date() - timedelta(days=1))
    with pytest.raises(PackBuildRefused, match="licence"):
        _build(keys, media_root, tmp_path, preview=True)


def test_preview_never_contains_synthetic_content(content, keys, media_root, tmp_path):
    with pytest.raises(PackBuildRefused, match="Nothing to preview"):
        _build(keys, media_root, tmp_path, preview=True)


def test_synthetic_pack_is_not_called_unreviewed(built):
    assert json.loads(built["manifest"])["contains_unreviewed"] is False
    con = sqlite3.connect(built["built"].sqlite_path)
    try:
        assert con.execute("SELECT DISTINCT review FROM questions").fetchall() == [("none",)]
    finally:
        con.close()
