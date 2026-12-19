"""RFC 9457 problem details for every API error (`application/problem+json`)."""

from __future__ import annotations

from rest_framework import exceptions, status
from rest_framework.response import Response
from rest_framework.views import exception_handler

_DEFAULT_CODES = {
    400: "invalid_request",
    401: "not_authenticated",
    403: "permission_denied",
    404: "not_found",
    405: "method_not_allowed",
    406: "not_acceptable",
    409: "conflict",
    415: "unsupported_media_type",
    429: "rate_limited",
    503: "unavailable",
}


class ApiError(exceptions.APIException):
    def __init__(self, status_code: int, code: str, detail: str = "", errors=None):
        self.status_code = status_code
        self.code = code
        self.errors = errors or []
        super().__init__(detail or code, code)


def problem(status_code: int, code: str, detail: str = "", errors=None, headers=None) -> Response:
    body = {
        "type": f"https://pravago.uz/problems/{code}",
        "title": code.replace("_", " ").capitalize(),
        "status": status_code,
        "detail": detail or code,
        "code": code,
    }
    if errors:
        body["errors"] = errors
    resp = Response(body, status=status_code, headers=headers)
    resp.content_type = "application/problem+json"
    return resp


def _flatten(detail, prefix="") -> list[dict]:
    out = []
    if isinstance(detail, dict):
        for k, v in detail.items():
            out += _flatten(v, f"{prefix}{k}." if prefix or k != "non_field_errors" else "")
    elif isinstance(detail, list):
        for v in detail:
            out += _flatten(v, prefix)
    else:
        out.append({"field": prefix.rstrip("."), "code": getattr(detail, "code", "invalid")})
    return out


def problem_exception_handler(exc, context):
    response = exception_handler(exc, context)
    if response is None:
        return None  # unexpected error: Django's 500 handler, no details leak
    status_code = response.status_code
    headers = {k: v for k, v in response.items() if k in ("Retry-After", "WWW-Authenticate")}
    if isinstance(exc, ApiError):
        return problem(status_code, exc.code, str(exc.detail), exc.errors, headers)
    if isinstance(exc, exceptions.ValidationError):
        return problem(400, "validation_error", "Invalid input.", _flatten(exc.detail), headers)
    if isinstance(exc, exceptions.Throttled):
        return problem(429, "rate_limited", "Too many requests.", headers=headers)
    if isinstance(exc, exceptions.AuthenticationFailed | exceptions.NotAuthenticated):
        return problem(status.HTTP_401_UNAUTHORIZED, "not_authenticated", headers=headers)
    return problem(status_code, _DEFAULT_CODES.get(status_code, "error"), headers=headers)
