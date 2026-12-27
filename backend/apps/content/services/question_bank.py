"""Converts a partner question bank into `pravago-content-import/1` drafts.

Input (docs/QUESTION_BANK_IMPORT.md):
- `questions`: the bank, one language (Uzbek Latin), options keyed A-D;
- `originals`: the partner's own rows, which also carry the Russian text;
- `enrichment`: our editorial data per question id (topic, rule references,
  result of the check against the traffic rules);
- `profile`: licence, source, categories, topics and rule documents.

Everything produced here is an unreviewed draft. The bank itself is licensed
content and is never committed: this module holds no question text.
"""

import hashlib
import re
from collections import Counter
from pathlib import Path
from urllib.parse import urlsplit

from . import text as T
from .importer import FORMAT

LETTERS = "ABCDE"
MAX_IMAGE_WIDTH = 960
DRAFT = "machine_draft"
_QUOTES = "'`‘’ʼ"
_PARTNER_LETTERS = str.maketrans(
    {"ö": "o", "ğ": "g", "ş": "sh", "ç": "ch", "Ö": "O", "Ğ": "G", "Ş": "Sh", "Ç": "Ch"}
)


class BankError(Exception):
    pass


def normalize_uz(value: str) -> str:
    """Correct Uzbek apostrophes: ʻ in oʻ/gʻ, ʼ (tutuq belgisi) elsewhere."""
    value = re.sub(rf"(?<=[oOgG])[{_QUOTES}](?=[A-Za-z]|\W|$)", "ʻ", value)
    value = re.sub(rf"(?<!\w)[{_QUOTES}]([A-Za-z])[{_QUOTES}]", r"“\1”", value)  # 'A'da
    # ʻ is not in _QUOTES, so the oʻ/gʻ fixed above stay as they are.
    value = re.sub(rf"(?<=[A-Za-z])[{_QUOTES}](?=[A-Za-z])", "ʼ", value)
    # What is left are single quotes around a quoted word: use “ ”.
    value = re.sub(rf"(?<!\w)[{_QUOTES}]([^{_QUOTES}“”]+)[{_QUOTES}](?!\w)", r"“\1”", value)
    return re.sub(r"[ \t]+", " ", value).strip()


def _same(ours: str, partner: str) -> bool:
    """Same wording, ignoring the partner's spelling of sh/ch/oʻ/gʻ and punctuation."""

    def key(s):
        return re.sub(r"[\W_]+", "", s.translate(_PARTNER_LETTERS).casefold())

    return key(ours) == key(partner)


def _russian(item: dict, original: dict | None, letters: list[str]) -> tuple[str, dict, str]:
    """Partner's Russian, but only where the Uzbek was not edited afterwards.

    Options are kept or dropped together. A dropped field stays empty and is
    reported by the importer, so a stale translation can never look finished.
    """
    if original is None:
        return "", dict.fromkeys(letters, ""), ""
    stem = original["savol_ru"] if _same(item["question"], original["savol"]) else ""
    same_options = all(
        _same(item["options"][k], original.get(f"javob_{k.lower()}") or "") for k in letters
    )
    options = {
        k: ((original.get(f"javob_{k.lower()}_ru") or "") if same_options else "").strip()
        for k in letters
    }
    explanation = original["izoh_ru"] if _same(item["explanation"], original["izoh"]) else ""
    return (stem or "").strip(), options, (explanation or "").strip()


def _webp_size(data: bytes) -> tuple[int, int] | None:
    """Width and height from the header of a WebP file; None if it is not one."""
    if len(data) < 30 or data[:4] != b"RIFF" or data[8:12] != b"WEBP":
        return None
    chunk = data[12:16]
    if chunk == b"VP8X":  # extended: 24-bit width - 1 and height - 1
        return (
            int.from_bytes(data[24:27], "little") + 1,
            int.from_bytes(data[27:30], "little") + 1,
        )
    if chunk == b"VP8L" and data[20] == 0x2F:  # lossless: 14 bits each, minus 1
        bits = int.from_bytes(data[21:25], "little")
        return (bits & 0x3FFF) + 1, (bits >> 14 & 0x3FFF) + 1
    if chunk == b"VP8 " and data[23:26] == b"\x9d\x01\x2a":  # lossy: 14 bits each
        return (
            int.from_bytes(data[26:28], "little") & 0x3FFF,
            int.from_bytes(data[28:30], "little") & 0x3FFF,
        )
    return None


def _media(name: str, media_root: Path, out_root: Path, license_code: str) -> dict:
    root = media_root.resolve()
    path = (root / name).resolve()
    if not path.is_relative_to(root) or not path.is_file() or path.suffix != ".webp":
        raise BankError(f"no such .webp image under the media root: {name}")
    data = path.read_bytes()
    size = _webp_size(data)
    if size is None:
        raise BankError(f"not a WebP image: {name}")
    width, height = size
    if width > MAX_IMAGE_WIDTH:
        raise BankError(f"{name} is {width} px wide; shrink it to {MAX_IMAGE_WIDTH} px first")
    target = out_root / name
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data)
    return {
        "key": name,
        "kind": "image",
        "file": name,
        "sha256": hashlib.sha256(data).hexdigest(),
        "bytes": len(data),
        "width": width,
        "height": height,
        "license": license_code,
        "alt": dict.fromkeys(("uz_latn", "uz_cyrl", "ru"), ""),
    }


def convert(
    questions: list[dict],
    *,
    originals: dict[int, dict],
    enrichment: dict[int, dict],
    profile: dict,
    media_root: Path,
    out_root: Path,
) -> tuple[dict, Counter]:
    """Return the import payload and counts of what still has to be done.

    Shrunken copies of the images are written under `out_root`.
    """
    prefix = profile["code_prefix"]
    host = profile["source_host"]
    todo: Counter = Counter()
    media: dict[str, dict] = {}
    out = []
    tickets: dict[int, list[tuple[int, str]]] = {}
    for item in questions:
        qid = item["id"]
        # The permission covers one site only.
        if urlsplit(item["source_url"]).hostname != host:
            raise BankError(f"{qid}: not from {host}: {item['source_url']}")
        letters = [k for k in LETTERS if (item["options"].get(k) or "").strip()]
        if item["correct_answer"] not in letters:
            raise BankError(f"{qid}: the correct answer is not one of the options")
        extra = enrichment.get(qid, {})
        stem = normalize_uz(item["question"])
        explanation = normalize_uz(item["explanation"])
        options = {k: normalize_uz(item["options"][k]) for k in letters}
        ru_stem, ru_options, ru_explanation = _russian(item, originals.get(qid), letters)
        if not (ru_stem and ru_explanation and all(ru_options.values())):
            todo["russian_incomplete"] += 1
        if "topic" not in extra:
            raise BankError(f"{qid}: no topic")
        check = extra.get("rules_check") or {"result": "not_checked", "note": ""}
        todo[f"rules_{check['result']}"] += 1
        code = f"{prefix}-{qid:05d}"
        image = item.get("image")
        if image and image not in media:
            media[image] = _media(image, media_root, out_root, profile["source"]["license"])
        out.append(
            {
                "code": code,
                "topic": extra["topic"],
                "difficulty": 3,
                "change_note": f"Imported from {item['source_url']}; unreviewed",
                "rules_check": check,
                "rule_refs": extra.get("rule_refs", []),
                "media": [image] if image else [],
                "translations": {
                    "uz_latn": {"stem": stem, "explanation": explanation, "status": DRAFT},
                    "uz_cyrl": {
                        "stem": T.uz_latn_to_cyrl(stem),
                        "explanation": T.uz_latn_to_cyrl(explanation),
                        "status": DRAFT,
                    },
                    "ru": {"stem": ru_stem, "explanation": ru_explanation, "status": DRAFT},
                },
                "options": [
                    {
                        "correct": k == item["correct_answer"],
                        "text": {
                            "uz_latn": options[k],
                            "uz_cyrl": T.uz_latn_to_cyrl(options[k]),
                            "ru": ru_options[k],
                        },
                    }
                    for k in letters
                ],
            }
        )
        tickets.setdefault(item["ticket"], []).append((item["number"], code))
    todo["images_without_alt_text"] = len(media)
    payload = {
        "format": FORMAT,
        **{k: profile[k] for k in ("licenses", "categories", "topics", "source")},
        "rule_documents": profile.get("rule_documents", []),
        "media": list(media.values()),
        "questions": out,
        "tickets": [
            {
                "code": f"{prefix}-T{n:03d}",
                "name": {"uz_latn": f"Bilet {n}", "uz_cyrl": f"Билет {n}", "ru": f"Билет {n}"},
                "kind": "custom_set",
                "category": "B",
                "questions": [code for _, code in sorted(items)],
            }
            for n, items in sorted(tickets.items())
        ],
    }
    return payload, todo
