"""SMS delivery behind a small interface.

No paid SMS provider is contracted yet (docs/BUDGET.md): production and
staging use ``disabled`` until the PO approves one, so OTP requests answer
503 ``sms_unavailable``. ``dev_console`` prints the code to the dev server's
terminal (never through logging); ``memory`` is for tests.
"""

from __future__ import annotations

import sys
from typing import Protocol

from django.conf import settings
from django.core.exceptions import ImproperlyConfigured


class SmsUnavailable(Exception):
    pass


class SmsSender(Protocol):
    def send_otp(self, phone_e164: str, code: str, lang: str) -> None: ...


class DisabledSender:
    def send_otp(self, phone_e164: str, code: str, lang: str) -> None:
        raise SmsUnavailable


class DevConsoleSender:
    def send_otp(self, phone_e164: str, code: str, lang: str) -> None:
        # Development only: production settings refuse this provider.
        sys.stderr.write(f"[DEV SMS] {phone_e164}: PravaGO code {code}\n")


class MemorySender:
    outbox: list[tuple[str, str]] = []  # noqa: RUF012 - test inspection only

    def send_otp(self, phone_e164: str, code: str, lang: str) -> None:
        MemorySender.outbox.append((phone_e164, code))


_PROVIDERS = {"disabled": DisabledSender, "dev_console": DevConsoleSender, "memory": MemorySender}


def get_sender() -> SmsSender:
    try:
        return _PROVIDERS[settings.SMS_PROVIDER]()
    except KeyError as exc:
        raise ImproperlyConfigured(f"Unknown SMS_PROVIDER {settings.SMS_PROVIDER!r}") from exc
