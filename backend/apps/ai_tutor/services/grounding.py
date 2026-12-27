"""Checks every model answer must pass before anyone sees it.

They catch invented rule numbers and citations, wrong structure and unsafe
markup. They cannot prove that an explanation is right: unreviewed answers
stay labelled, and people can report them.
"""

from __future__ import annotations

import re
from typing import Any

import jsonschema

from apps.content.services.text import FORBIDDEN, HTML
from apps.knowledge.services.kb import Evidence

MAX_FIELD = 1500
_URL = re.compile(r"https?://|www\.|\bt\.me/", re.IGNORECASE)
_NUM = r"(\d{1,4}[¹²³⁴⁵⁶⁷⁸⁹⁰]*(?:\.\d{1,3})*)"
# "13-band", "8.3-modda", "131 модда" and "пункт 8.3", "п. 13", "ст. 128".
_REF_AFTER = re.compile(
    _NUM + r"\s*[-–]?\s*(?:band|modda|qism|bob|belgi|банд|модда|қисм|боб|белги)", re.IGNORECASE
)
_REF_BEFORE = re.compile(
    r"\b(?:пункт\w*|стать\w*|част\w*|глав\w*|знак\w*|п\.|ст\.|band|modda|belgi|банд|модда|белги)"
    r"\s*№?\s*" + _NUM,
    re.IGNORECASE,
)
# Speeds, distances, fines, shares: must be written in the rules or question.
_QUANTITY = re.compile(
    _NUM + r"\s*(?:km|км|metr|метр|m\b|м\b|soʻm|сўм|сум|%|foiz|фоиз|процент|promille|промилле"
    r"|bhm|бҳм|брв|yosh|ёш|лет\b|год)",
    re.IGNORECASE,
)
_ANY_NUM = re.compile(_NUM)


class Ungrounded(Exception):
    def __init__(self, code: str):
        self.code = code
        super().__init__(code)


def _strings(data: dict[str, Any]) -> list[str]:
    out = [v for v in data.values() if isinstance(v, str)]
    return out + [o["reason"] for o in data.get("per_option", [])]


def check(
    data: Any, schema: dict[str, Any], evidence: list[Evidence], *, context: str
) -> list[Evidence]:
    """Validate ``data``; returns the cited evidence. ``context`` is the
    question text (never the learner's message: it proves nothing)."""
    try:
        jsonschema.validate(data, schema)
    except jsonschema.ValidationError as exc:
        raise Ungrounded("schema") from exc
    texts = _strings(data)
    if data["insufficient_evidence"]:
        return []
    for t in texts:
        if not t.strip():
            raise Ungrounded("empty_text")
        if len(t) > MAX_FIELD:
            raise Ungrounded("too_long")
        if HTML.search(t) or _URL.search(t) or FORBIDDEN.search(t):
            raise Ungrounded("markup")
    if "per_option" in data:
        wanted = schema["properties"]["per_option"]["items"]["properties"]["option"]["enum"]
        if sorted(o["option"] for o in data["per_option"]) != sorted(wanted):
            raise Ungrounded("options")
    ids = list(dict.fromkeys(data["citations"]))
    if not ids:
        raise Ungrounded("no_citation")
    cited = [evidence[int(i[1:]) - 1] for i in ids]
    known = set(_ANY_NUM.findall(context))
    for e in cited:
        known.add(e.clause)
        known.update(_ANY_NUM.findall(e.text))
    for t in texts:
        refs = _REF_AFTER.findall(t) + _REF_BEFORE.findall(t) + _QUANTITY.findall(t)
        if any(r not in known for r in refs):
            raise Ungrounded("unknown_reference")
    return cited
