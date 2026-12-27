"""structlog + stdlib logging configuration."""

import logging
import re

import structlog

# Keys whose values are never logged (docs/SECURITY.md §6).
SENSITIVE_KEYS = frozenset(
    {
        "phone",
        "phone_e164",
        "code",
        "code_verifier",
        "binding_verifier",
        "id_token",
        "client_secret",
        "password",
        "token",
        "access_token",
        "refresh_token",
        "guest_refresh_token",
        "fcm_token",
        "authorization",
        "secret",
        "api_key",
        "message",
    }
)
# +998 numbers and bare 12-digit 998... numbers anywhere in a string;
# JWT-shaped strings; refresh tokens (<32 hex>.<43 urlsafe>).
_PATTERNS = [
    (re.compile(r"\+?998[\s-]?\d{2}[\s-]?\d{3}[\s-]?\d{2}[\s-]?\d{2}"), "[PHONE]"),
    (re.compile(r"eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+"), "[JWT]"),
    (re.compile(r"\b[0-9a-f]{32}\.[A-Za-z0-9_-]{40,}"), "[TOKEN]"),
]


def _scrub(value):
    if isinstance(value, str):
        for pattern, repl in _PATTERNS:
            value = pattern.sub(repl, value)
        return value
    if isinstance(value, dict):
        return {
            k: "[REDACTED]" if str(k).lower() in SENSITIVE_KEYS else _scrub(v)
            for k, v in value.items()
        }
    if isinstance(value, list | tuple):
        return [_scrub(v) for v in value]
    return value


def redact(_logger, _method, event_dict):
    """structlog processor: drop secrets and personal data from every record."""
    return _scrub(event_dict)


def build_logging(*, level: str, json: bool) -> dict:
    shared = [
        structlog.contextvars.merge_contextvars,
        structlog.stdlib.add_log_level,
        structlog.stdlib.add_logger_name,
        structlog.processors.TimeStamper(fmt="iso", utc=True),
        redact,
    ]
    structlog.configure(
        processors=[
            *shared,
            structlog.stdlib.ProcessorFormatter.wrap_for_formatter,
        ],
        logger_factory=structlog.stdlib.LoggerFactory(),
        wrapper_class=structlog.stdlib.BoundLogger,
        cache_logger_on_first_use=True,
    )
    renderer = (
        structlog.processors.JSONRenderer() if json else structlog.dev.ConsoleRenderer(colors=False)
    )
    return {
        "version": 1,
        "disable_existing_loggers": False,
        "formatters": {
            "structured": {
                "()": structlog.stdlib.ProcessorFormatter,
                "processors": [
                    structlog.stdlib.ProcessorFormatter.remove_processors_meta,
                    structlog.processors.format_exc_info,
                    renderer,
                ],
                "foreign_pre_chain": shared,
            }
        },
        "handlers": {
            "console": {"class": "logging.StreamHandler", "formatter": "structured"},
        },
        "root": {"handlers": ["console"], "level": level},
        "loggers": {
            "django.server": {"level": logging.getLevelName(logging.WARNING)},
        },
    }
