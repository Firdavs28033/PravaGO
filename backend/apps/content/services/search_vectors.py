"""Shared vectors for ``search_key`` (Python here, Dart in the app)."""

import json

from .text import search_key

TEXTS = [
    "Yoʻl belgilari",
    "Йўл белгилари",
    "yo'l BELGILARI",
    "Yo‘l — belgilari!",
    "Дорожные знаки",
    "Перекрёсток, щит, объезд, цвет",
    "Чорраҳа ва ғилдирак, қоида",
    "Chorraha va gʻildirak, qoida",
    "ЭЪЛОН Юз Ямоқ Ёмғир жой ҳайдовчи",
    "[SYNTHETIC] Belgi 1.1",
    "A1 toifa: 20 savol / 25 daqiqa",
    "  \n ",
    "🚗 №7",
]


def build() -> list[dict]:
    return [{"text": t, "key": search_key(t)} for t in TEXTS]


def dumps(vectors: list[dict]) -> str:
    return json.dumps(vectors, ensure_ascii=False, indent=1) + "\n"
