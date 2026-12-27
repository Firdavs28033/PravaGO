"""Content pack distribution API and registration of packs signed elsewhere."""

import hashlib
import json

import pytest
from django.core.management import CommandError, call_command

from apps.content.models import (
    AnswerOption,
    Category,
    ContentPack,
    PackRevocation,
    Question,
    QuestionRevision,
    SigningKey,
)
from apps.content.services import signing
from apps.content.services.pack_builder import build_pack

from .conftest import NOW, make_payload

pytestmark = pytest.mark.django_db

LATEST = "/api/v1/content/packs/latest"


@pytest.fixture
def root_dir(settings, tmp_path):
    settings.CONTENT_PACK_ROOT = str(tmp_path / "packs")
    return tmp_path / "packs"


@pytest.fixture
def build(run_import, keys, media_root, root_dir):
    run_import(make_payload(), publish=True)

    def _build(version=1, **kw):
        kw.setdefault("out_dir", root_dir)
        return build_pack(
            channel="dev",
            pack_version=version,
            signing_key_id="cpk-test",
            signing_private_key=keys["pack"],
            media_root=media_root,
            now=NOW,
            **kw,
        )

    return _build


def _latest(client, **params):
    q = {"channel": "dev", "schema_version": 3, "app_version": "0.1.0", **params}
    return client.get(LATEST, {k: v for k, v in q.items() if v is not None})


def test_latest_returns_the_exact_signed_manifest_and_file(client, build, keys):
    build(1)
    b = build(2)
    r = _latest(client)
    assert r.status_code == 200
    body = r.json()
    assert body["pack_version"] == 2
    assert body["manifest"].encode() == b.manifest_path.read_bytes()
    assert signing.verify(
        signing.public_b64(keys["pack"]), body["manifest"].encode(), body["signature"]
    )
    f = client.get("/api/v1/content/packs/dev/2/file")
    data = b"".join(f.streaming_content)
    assert hashlib.sha256(data).hexdigest() == json.loads(body["manifest"])["sha256"]
    assert int(f["Content-Length"]) == body["size_bytes"] == len(data)


def test_an_older_app_gets_the_newest_pack_it_can_open(client, build):
    build(1)
    build(2, minimum_app_version="0.10.0")
    assert _latest(client).json()["pack_version"] == 1
    assert _latest(client, app_version="0.10.0+7").json()["pack_version"] == 2
    assert _latest(client, schema_version=99).status_code == 404


def test_revoked_packs_and_keys_are_not_served(client, build):
    build(1)
    build(2)
    PackRevocation.objects.create(channel="dev", revoked_pack_version=2, reason="test")
    assert _latest(client).json()["pack_version"] == 1
    assert client.get("/api/v1/content/packs/dev/2/file").status_code == 404
    SigningKey.objects.update(status=SigningKey.Status.REVOKED)
    assert _latest(client).status_code == 404
    assert client.get("/api/v1/content/packs/dev/1/file").status_code == 404


def test_only_configured_channels_are_served(client, build, settings):
    build(1)
    settings.CONTENT_CHANNELS = ["production"]
    assert _latest(client).json()["code"] == "channel_not_found"
    assert client.get("/api/v1/content/packs/dev/1/file").status_code == 404
    assert client.get("/api/v1/content/packs/../1/file").status_code == 404


@pytest.mark.parametrize(
    "bad", [{"schema_version": None}, {"schema_version": "x"}, {"app_version": "abc"}]
)
def test_bad_parameters_are_400(client, build, bad):
    build(1)
    assert _latest(client, **bad).status_code == 400


def test_revocation_list_is_served_as_published(client, keys, root_dir, tmp_path):
    url = "/api/v1/content/packs/revocations"
    assert client.get(url, {"channel": "dev"}).status_code == 404
    key_file = tmp_path / "root.key"
    key_file.write_text(signing.private_to_b64(keys["root"]))
    PackRevocation.objects.create(channel="dev", revoked_pack_version=1, reason="test")
    out = root_dir / "dev" / "revocations.txt"
    call_command(
        "build_revocation_list",
        channel="dev",
        list_version=1,
        root_key_id="root-test",
        root_key_file=str(key_file),
        out=str(out),
    )
    body = client.get(url, {"channel": "dev"}).json()
    assert body["revocation_list"] == out.read_text().strip()


def test_content_requests_are_rate_limited(client, build, settings):
    build(1)
    settings.RATE_LIMITS = {**settings.RATE_LIMITS, "content": "2/min"}
    assert [_latest(client).status_code for _ in range(3)] == [200, 200, 429]


# --- register_content_pack -----------------------------------------------------------


def _register(b, keys):
    call_command(
        "register_content_pack",
        str(b.manifest_path),
        root_key=[f"root-test={keys['roots']['root-test']}"],
    )


@pytest.fixture
def foreign_pack(build, tmp_path):
    """A pack built elsewhere: files exist, this database has no record."""
    b = build(5, out_dir=tmp_path / "elsewhere")
    ContentPack.objects.all().delete()
    SigningKey.objects.all().delete()
    return b


@pytest.fixture(autouse=True)
def _fresh_time(monkeypatch):
    """Registration checks expiry against the real clock; pin it to NOW."""
    import apps.content.management.commands.register_content_pack as cmd

    class _Now:
        @staticmethod
        def now(_tz=None):
            return NOW

    monkeypatch.setattr(cmd, "datetime", _Now)


def test_register_publishes_a_pack_signed_elsewhere(client, foreign_pack, keys):
    _register(foreign_pack, keys)
    assert _latest(client).json()["pack_version"] == 5
    assert client.get("/api/v1/content/packs/dev/5/file").status_code == 200
    assert ContentPack.objects.get().revisions.count() == 2
    with pytest.raises(CommandError, match="already registered"):
        _register(foreign_pack, keys)


def test_register_refuses_tampered_and_untrusted_packs(foreign_pack, keys):
    with pytest.raises(CommandError, match="bad_certificate"):
        call_command(
            "register_content_pack",
            str(foreign_pack.manifest_path),
            root_key=[f"root-test={signing.public_b64(signing.generate_key())}"],
        )
    data = bytearray(foreign_pack.sqlite_path.read_bytes())
    data[len(data) // 2] ^= 1
    foreign_pack.sqlite_path.write_bytes(data)
    with pytest.raises(CommandError, match="hash_mismatch"):
        _register(foreign_pack, keys)
    assert not ContentPack.objects.exists()


# --- Stable fixture ids ---------------------------------------------------------------


def _ids():
    return [
        sorted(str(i) for i in m.objects.values_list("id", flat=True))
        for m in (Category, Question, QuestionRevision, AnswerOption)
    ]


def test_synthetic_fixtures_get_the_same_ids_in_every_database(run_import, users):
    from django.db import transaction

    seen = []
    for _ in range(2):
        with transaction.atomic():
            run_import(make_payload(), publish=True)
            seen.append(_ids())
            transaction.set_rollback(True)
    assert seen[0] == seen[1]
    # Real content (not auto-published) keeps random ids.
    run_import(make_payload(kind="in_house"))
    assert _ids()[1] != seen[0][1]
