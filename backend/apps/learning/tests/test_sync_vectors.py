import json
from pathlib import Path

from apps.learning.sync_vectors import build

FILE = Path(__file__).resolve().parents[4] / "mobile" / "test" / "fixtures" / "sync_vectors.json"


def test_sync_vectors_file_is_current():
    expected = build()
    if not FILE.exists():  # pragma: no cover - regenerate helper
        raise AssertionError(f"missing {FILE}")
    assert json.loads(FILE.read_text(encoding="utf-8")) == expected
