"""Phone numbers. Telegram shares a verified number as digits without "+";
any E.164 number is kept (Uzbek +998 numbers are the common case)."""

import re

_SEPARATORS = re.compile(r"[\s\-()]")
_E164 = re.compile(r"^\+[1-9]\d{6,14}$")


def from_telegram(raw) -> str | None:
    """Normalize a Telegram ``phone_number`` claim; None when absent or invalid."""
    if not isinstance(raw, str) or len(raw) > 32:
        return None
    s = _SEPARATORS.sub("", raw)
    if not s.startswith("+"):
        s = "+" + s
    return s if _E164.match(s) else None
