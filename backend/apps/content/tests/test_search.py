"""Search key and the full-text index inside content packs."""

import sqlite3
from pathlib import Path

import pytest

from apps.content.services.pack_builder import build_pack
from apps.content.services.search_vectors import build, dumps
from apps.content.services.text import search_key

from .conftest import NOW, make_payload

VECTORS = Path(__file__).resolve().parents[4] / "mobile/test/fixtures/search_vectors.json"


def test_latin_and_cyrillic_share_one_key():
    keys = {search_key(t) for t in ("Yoʻl belgilari", "Йўл белгилари", "yo'l BELGILARI")}
    # Cyrillic "йў" keeps its "y": both spellings give "yol".
    assert keys == {"yol belgilari"}
    assert search_key("[SYNTHETIC] Чорраҳа") == "chorraha"


def test_committed_vectors_are_up_to_date():
    assert VECTORS.read_text(encoding="utf-8") == dumps(build()), (
        "Regenerate with: python manage.py make_search_vectors"
    )


@pytest.mark.django_db
def test_pack_index_finds_a_question_in_any_script(run_import, keys, media_root, tmp_path):
    run_import(make_payload(n_questions=2), publish=True)
    b = build_pack(
        channel="dev",
        pack_version=1,
        signing_key_id="cpk-test",
        signing_private_key=keys["pack"],
        out_dir=tmp_path / "out",
        media_root=media_root,
        now=NOW,
    )
    con = sqlite3.connect(b.sqlite_path)

    def find(query):
        match = " ".join(f'"{t}"*' for t in search_key(query).split())
        return con.execute(
            "SELECT kind, ref FROM search WHERE search MATCH ? ORDER BY rank", (match,)
        ).fetchall()

    try:
        for q in ("raqam 2", "рақам 2", "номер 2"):
            assert [k for k, _ in find(q)] == ["question"], q
        assert find("белги") == [("sign", "S-1")]
        assert find("yoq mavjudemas") == []
        assert con.execute("SELECT kind, name FROM sources").fetchall() == [
            ("synthetic", "Test source synthetic")
        ]
        assert con.execute(
            "SELECT DISTINCT document_title, clause_ref FROM rule_refs"
        ).fetchall() == [("[SYNTHETIC] rules", "1.1")]
        missing = con.execute(
            "SELECT count(*) FROM questions q LEFT JOIN sources s ON s.id = q.source_id "
            "WHERE s.id IS NULL"
        ).fetchone()
        assert missing == (0,)
    finally:
        con.close()
