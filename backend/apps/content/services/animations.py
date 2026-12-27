"""Reads a file of question animations (docs/QUESTION_ANIMATIONS.md).

One JSON document in format `pravago-animations/1` with the pictures inside it.
It is private content like the questions it belongs to and is never committed.
The scene itself is checked by the app, which ignores one it cannot read.
"""

import base64
import json
from dataclasses import dataclass
from pathlib import Path

from ..models import LANGS

FORMAT = "pravago-animations/1"
PNG = b"\x89PNG\r\n\x1a\n"


class AnimationsError(Exception):
    pass


@dataclass(frozen=True)
class Animation:
    answer_key: str
    scene: str
    note: dict[str, str]


@dataclass(frozen=True)
class Animations:
    by_code: dict[str, Animation]
    sprites: dict[str, bytes]


def _sprite(name: str, value: str) -> bytes:
    data = base64.b64decode(value, validate=True)
    if not data.startswith(PNG):
        raise AnimationsError(f"Not a PNG picture: {name}")
    return data


def load_animations(file: Path) -> Animations:
    try:
        doc = json.loads(Path(file).read_text(encoding="utf-8"))
        if doc["format"] != FORMAT:
            raise AnimationsError(f"Unsupported format: {doc['format']!r}")
        by_code: dict[str, Animation] = {}
        for item in doc["animations"]:
            code = item["code"]
            if code in by_code:
                raise AnimationsError(f"{code}: more than one animation")
            if not isinstance(item["scene"], dict):
                raise AnimationsError(f"{code}: the scene is not an object")
            by_code[code] = Animation(
                answer_key=item["answer_key"],
                scene=json.dumps(item["scene"], ensure_ascii=False, separators=(",", ":")),
                note={lang: item["note"][lang] for lang in LANGS},
            )
        sprites = {name: _sprite(name, value) for name, value in doc["sprites"].items()}
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as e:
        raise AnimationsError(f"Broken animations file: {e!r}") from e
    return Animations(by_code, sprites)
