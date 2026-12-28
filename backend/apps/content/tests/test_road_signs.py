"""The road signs of YHQ Annex 1 (content/signs, docs/ROAD_SIGNS.md)."""

import json
import shutil
import sqlite3
from pathlib import Path

import pytest

from apps.content.models import Channel, MediaAsset, QuestionRevision, Sign
from apps.content.services import importer, workflow

from .conftest import make_payload
from .test_packs import _build

CONTENT = Path(__file__).resolve().parents[4] / "content"
SIGNS = CONTENT / "signs" / "signs.json"


def _import():
    return importer.import_file(SIGNS, author=importer.draft_author(), media_root=CONTENT)


def _packed_signs(built) -> list[str]:
    con = sqlite3.connect(built.sqlite_path)
    try:
        return [c for (c,) in con.execute("SELECT code FROM signs ORDER BY sort_order")]
    finally:
        con.close()


@pytest.fixture
def imported(run_import):
    return run_import(make_payload(n_questions=1), publish=True)


@pytest.fixture
def published_real(run_import):
    """One real question, approved by a reviewer and published."""
    run_import(make_payload(kind="partner", n_questions=1))
    _, reviewer = importer.system_users()
    rev = QuestionRevision.objects.get()
    workflow.submit_for_review(rev)
    workflow.approve(rev, reviewer)
    workflow.publish(rev)


@pytest.fixture
def media_root_with_signs(media_root):
    shutil.copytree(CONTENT / "signs" / "assets", media_root / "signs" / "assets")
    return media_root


@pytest.mark.django_db
def test_the_committed_signs_import():
    data = json.loads(SIGNS.read_text(encoding="utf-8"))
    result = _import()
    assert (result.signs, result.media, result.questions) == (len(data["signs"]), 254, 0)
    assert not Sign.objects.filter(reviewed=True).exists()
    s = Sign.objects.get(code="3.27")
    assert (s.group, s.name_uz_latn, s.name_ru) == (
        "prohibitory",
        "Toʻxtash taqiqlangan",
        "Остановка запрещена",
    )
    # In the order of the annex, not of the text "3.1", "3.10", "3.2".
    codes = list(Sign.objects.values_list("code", flat=True))
    assert codes.index("3.2") < codes.index("3.10") < codes.index("4.1.1")


def test_every_sign_of_the_annex_is_drawn_or_listed_as_missing():
    texts = json.loads((SIGNS.parent / "texts.json").read_text(encoding="utf-8"))
    signs = json.loads(SIGNS.read_text(encoding="utf-8"))["signs"]
    assert len(texts) == 297
    assert len({t["code"] for t in texts}) == 297
    assert {s["code"] for s in signs} == {p.stem for p in (SIGNS.parent / "assets").glob("*.svg")}
    assert {s["code"] for s in signs} < {t["code"] for t in texts}


def test_dev_pack_with_unreviewed_signs_says_so(imported, keys, media_root_with_signs, tmp_path):
    _import()
    b = _build(keys, media_root_with_signs, tmp_path)
    assert {"1.1", "7.19"} <= set(_packed_signs(b))
    assert json.loads(b.manifest_path.read_bytes())["contains_unreviewed"] is True


def test_dev_pack_with_reviewed_signs_is_not_unreviewed(
    imported, keys, media_root_with_signs, tmp_path
):
    _import()
    Sign.objects.update(reviewed=True)
    b = _build(keys, media_root_with_signs, tmp_path)
    assert json.loads(b.manifest_path.read_bytes())["contains_unreviewed"] is False


def test_other_channels_get_reviewed_signs_only(
    published_real, keys, media_root_with_signs, tmp_path
):
    _import()
    Sign.objects.filter(code__in=["1.1", "2.5"]).update(reviewed=True)
    b = _build(keys, media_root_with_signs, tmp_path, channel=Channel.STAGING)
    assert _packed_signs(b) == ["1.1", "2.5"]
    assert json.loads(b.manifest_path.read_bytes())["contains_unreviewed"] is False


@pytest.mark.django_db
def test_a_changed_sign_needs_a_new_review():
    _import()
    Sign.objects.update(reviewed=True)
    _import()
    assert not Sign.objects.filter(reviewed=False).exists()
    # As if the drawing of 2.5 and the text of 2.4 were different before.
    MediaAsset.objects.filter(storage_key="signs/assets/2.5.svg").update(sha256="0" * 64)
    Sign.objects.filter(code="2.4").update(name_ru="Другое")
    _import()
    assert set(Sign.objects.filter(reviewed=False).values_list("code", flat=True)) == {"2.4", "2.5"}
