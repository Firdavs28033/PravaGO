"""Text helpers: normalisation, content hashing, lint and transliteration."""

import hashlib
import json
import re
import unicodedata

MAX_STEM = 600
MAX_OPTION = 300
MAX_EXPLANATION = 2000

# Uzbek Latin uses U+02BB (oʻ, gʻ) and U+02BC (tutuq belgisi). ASCII and
# typographic quotes are common mistakes and are rejected in uz_latn text.
WRONG_APOSTROPHES = re.compile(r"[A-Za-z][\'`‘’]|[\'`‘’][A-Za-z]")
HTML = re.compile(r"<[^>]+>|&[a-zA-Z]+;|&#\d+;")
# Control characters (except \n), zero-width and bidi override characters.
FORBIDDEN = re.compile(r"[\x00-\x09\x0b-\x1f\x7f​-‏‪-‮⁦-⁩﻿]")

SYNTHETIC_MARKER = "[SYNTHETIC]"


def normalize(text: str) -> str:
    text = unicodedata.normalize("NFC", text)
    return re.sub(r"\s+", " ", text).strip().casefold()


def content_hash(stem_by_lang: dict, options: list[dict]) -> str:
    """SHA-256 over normalised stems and options (order-independent options)."""
    payload = {
        "stems": {lang: normalize(stem_by_lang[lang]) for lang in sorted(stem_by_lang)},
        "options": sorted(
            json.dumps(
                {
                    "correct": bool(o["correct"]),
                    "text": {k: normalize(v) for k, v in sorted(o["text"].items())},
                },
                ensure_ascii=False,
                sort_keys=True,
            )
            for o in options
        ),
    }
    raw = json.dumps(payload, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(raw.encode()).hexdigest()


_LAT2CYR_MULTI = [
    ("yoʻ", "йў"), ("Yoʻ", "Йў"), ("oʻ", "ў"), ("Oʻ", "Ў"), ("gʻ", "ғ"), ("Gʻ", "Ғ"),
    ("sh", "ш"), ("Sh", "Ш"), ("SH", "Ш"), ("ch", "ч"), ("Ch", "Ч"), ("CH", "Ч"),
    ("yo", "ё"), ("Yo", "Ё"), ("yu", "ю"), ("Yu", "Ю"), ("ya", "я"), ("Ya", "Я"),
    ("ye", "е"), ("Ye", "Е"), ("ʼ", "ъ"),
]  # fmt: skip
_LAT2CYR = dict(
    zip(
        "abdefghijklmnopqrstuvxyzABDEFGHIJKLMNOPQRSTUVXYZ",
        "абдэфгҳижклмнопқрстувхйзАБДЭФГҲИЖКЛМНОПҚРСТУВХЙЗ",
        strict=True,
    )
)


def uz_latn_to_cyrl(text: str) -> str:
    """Rule-based transliteration for synthetic fixtures (machine draft only).

    Real content is translated and reviewed by editors; this helper exists so
    development fixtures cover the Cyrillic script.
    """
    out = []
    i = 0
    while i < len(text):
        if text.startswith(SYNTHETIC_MARKER, i):
            out.append(SYNTHETIC_MARKER)
            i += len(SYNTHETIC_MARKER)
            continue
        for lat, cyr in _LAT2CYR_MULTI:
            if text.startswith(lat, i):
                out.append(cyr)
                i += len(lat)
                break
        else:
            ch = text[i]
            prev = text[i - 1] if i else " "
            if ch in "eE" and not prev.isalpha():
                out.append("э" if ch == "e" else "Э")
            elif ch in "eE":
                out.append("е" if ch == "e" else "Е")
            else:
                out.append(_LAT2CYR.get(ch, ch))
            i += 1
    return "".join(out)


_SEARCH_MAP = {
    **dict(zip("абвгдезийклмнопрстуфхыэ", "abvgdeziyklmnoprstufxie", strict=True)),
    "ё": "yo", "ж": "j", "ц": "ts", "ч": "ch", "ш": "sh", "щ": "sh", "ю": "yu", "я": "ya",
    "ў": "o", "қ": "q", "ғ": "g", "ҳ": "h", "ъ": "", "ь": "",
    **dict.fromkeys("ʻʼ'`‘’´", ""),
}  # fmt: skip


def search_key(text: str) -> str:
    """Script-independent search form: lower-case Latin letters and digits.

    Uzbek Latin, Uzbek Cyrillic and Russian all map to one alphabet, so a
    query typed in any script finds the same question. The app applies the
    same function to the query (mobile/lib/features/search/domain/
    search_key.dart); both are tested against search_vectors.json.
    """
    out = []
    for ch in unicodedata.normalize("NFC", text).replace(SYNTHETIC_MARKER, " ").lower():
        if ch in _SEARCH_MAP:
            out.append(_SEARCH_MAP[ch])
        elif ch.isascii() and ch.isalnum():
            out.append(ch)
        else:
            out.append(" ")
    return " ".join("".join(out).split())


def lint(text: str, *, lang: str, max_len: int) -> list[str]:
    """Return lint error codes for a single text field."""
    errors = []
    if not text or not text.strip():
        return ["text_empty"]
    if len(text) > max_len:
        errors.append("text_too_long")
    if FORBIDDEN.search(text):
        errors.append("forbidden_characters")
    if HTML.search(text):
        errors.append("html_not_allowed")
    if lang == "uz_latn" and WRONG_APOSTROPHES.search(text):
        errors.append("uz_apostrophe")
    return errors
