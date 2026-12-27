"""Animated explanations in content packs (docs/QUESTION_ANIMATIONS.md)."""

import base64
import json
import sqlite3
from io import StringIO

import pytest
from django.core.management import call_command

from apps.content.models import QuestionRevision
from apps.content.services import signing
from apps.content.services.animations import PNG, AnimationsError, load_animations
from apps.content.services.pack_builder import PackBuildRefused, answer_key, build_pack

from .conftest import NOW, make_payload

pytestmark = pytest.mark.django_db

SPRITE = PNG + b"[SYNTHETIC] not a real picture"
SCENE = {"kind": "signal", "cars": [{"id": "sedan", "paths": ["M485 540V-110"], "w": 88}]}


def _key(code: str) -> str:
    return answer_key(
        QuestionRevision.objects.filter(question__public_code=code).order_by("-revision_no")[0]
    )


@pytest.fixture
def animations(tmp_path, run_import):
    """Animations for Q-001 and for a question that is not in the pack."""
    run_import(make_payload(n_questions=3), publish=True)
    file = tmp_path / "animations.json"
    note = {"uz_latn": "Izoh.", "uz_cyrl": "Изоҳ.", "ru": "Пояснение."}
    doc = {
        "format": "pravago-animations/1",
        "sprites": {"sedan": base64.b64encode(SPRITE).decode()},
        "animations": [
            {"code": "Q-001", "answer_key": _key("Q-001"), "note": note, "scene": SCENE},
            {"code": "Q-900", "answer_key": "0" * 64, "note": note, "scene": SCENE},
        ],
    }

    def write(change=lambda doc: None):
        change(doc)
        file.write_text(json.dumps(doc), encoding="utf-8")
        return file

    write()
    return write


@pytest.fixture
def build(keys, media_root, tmp_path):
    def _build(**kw):
        args = {"channel": "dev", "pack_version": 1, "out_dir": tmp_path / "out", **kw}
        return build_pack(
            signing_key_id="cpk-test",
            signing_private_key=keys["pack"],
            media_root=media_root,
            now=NOW,
            **args,
        )

    return _build


def _rows(built, sql):
    con = sqlite3.connect(built.sqlite_path)
    try:
        return con.execute(sql).fetchall()
    finally:
        con.close()


def test_animations_are_stored_by_revision(animations, build):
    b = build(animations_file=animations())
    assert (b.animated, b.animations_outdated) == (["Q-001"], [])
    rows = _rows(
        b,
        "SELECT q.public_code, a.scene, a.note_uz_latn, a.note_uz_cyrl, a.note_ru "
        "FROM animations a JOIN questions q USING (revision_id)",
    )
    assert [(r[0], json.loads(r[1]), *r[2:]) for r in rows] == [
        ("Q-001", SCENE, "Izoh.", "Изоҳ.", "Пояснение.")
    ]
    assert _rows(b, "SELECT name, data FROM animation_sprites") == [("sedan", SPRITE)]


def test_a_pack_with_animations_counts_as_unreviewed(animations, build):
    assert json.loads(build().manifest_path.read_bytes())["contains_unreviewed"] is False
    b = build(pack_version=2, animations_file=animations())
    assert json.loads(b.manifest_path.read_bytes())["contains_unreviewed"] is True


@pytest.mark.parametrize("channel", ["staging", "beta", "production"])
def test_animations_are_for_the_dev_channel_only(animations, build, channel):
    with pytest.raises(PackBuildRefused, match="dev channel"):
        build(channel=channel, animations_file=animations())


def test_an_animation_of_a_changed_question_is_left_out(animations, build, run_import):
    payload = make_payload(n_questions=3)
    # The other option becomes the right one: the animation would now mislead.
    options = payload["questions"][0]["options"]
    options[0]["correct"], options[1]["correct"] = False, True
    options[0]["why_incorrect"] = options[1].pop("why_incorrect")
    run_import(payload, publish=True)
    b = build(animations_file=animations())
    assert (b.animated, b.animations_outdated) == ([], ["Q-001"])
    assert _rows(b, "SELECT count(*) FROM animations") == [(0,)]
    assert _rows(b, "SELECT count(*) FROM animation_sprites") == [(0,)]


def _not_a_png(doc):
    doc["sprites"]["sedan"] = base64.b64encode(b"<svg/>").decode()


def _not_base64(doc):
    doc["sprites"]["sedan"] = "data:image/png,?"


def _duplicate(doc):
    doc["animations"].append(doc["animations"][0])


def _other_format(doc):
    doc["format"] = "something/2"


def _no_russian(doc):
    del doc["animations"][0]["note"]["ru"]


@pytest.mark.parametrize(
    ("change", "message"),
    [
        (_not_a_png, "Not a PNG"),
        (_not_base64, "Broken"),
        (_duplicate, "more than one"),
        (_other_format, "Unsupported format"),
        (_no_russian, "Broken"),
    ],
)
def test_a_broken_file_is_refused(animations, change, message):
    with pytest.raises(AnimationsError, match=message):
        load_animations(animations(change))


def test_command_reports_animations(animations, keys, media_root, tmp_path):
    key_file = tmp_path / "k"
    key_file.write_text(signing.private_to_b64(keys["pack"]))
    out = StringIO()
    call_command(
        "build_content_pack", channel="dev", pack_version=1, key_id="cpk-test",
        key_file=str(key_file), out=str(tmp_path / "o"), media_root=str(media_root),
        animations=str(animations(lambda d: d["animations"][0].update(answer_key="x"))), stdout=out,
    )  # fmt: skip
    assert "0 questions animated" in out.getvalue()
    assert "changed: Q-001" in out.getvalue()
