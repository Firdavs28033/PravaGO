"""Uzbek mobile numbers only in the MVP: +998 followed by 9 digits."""

import re

_SEPARATORS = re.compile(r"[\s\-()]")
_UZ = re.compile(r"^\+998\d{9}$")


class InvalidPhone(ValueError):
    pass


def normalize(raw: str) -> str:
    if not isinstance(raw, str) or len(raw) > 32:
        raise InvalidPhone
    s = _SEPARATORS.sub("", raw)
    if s.startswith("998") and len(s) == 12:
        s = "+" + s
    if not _UZ.match(s):
        raise InvalidPhone
    return s
