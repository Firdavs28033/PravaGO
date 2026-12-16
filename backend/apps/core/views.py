"""Health endpoints for container orchestration and local checks.

/live  - the process is up (no dependencies touched).
/ready - PostgreSQL and Redis answer; 503 otherwise. Errors are logged
         server-side and never returned to the caller.
"""

from typing import ClassVar

import redis
import structlog
from django.conf import settings
from django.db import connection
from drf_spectacular.utils import OpenApiResponse, extend_schema
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

logger = structlog.get_logger(__name__)


class _PublicHealthView(APIView):
    permission_classes: ClassVar[list] = [AllowAny]
    authentication_classes: ClassVar[list] = []
    throttle_classes: ClassVar[list] = []


class LiveView(_PublicHealthView):
    @extend_schema(responses={200: OpenApiResponse(description="Process is up")})
    def get(self, request):
        return Response({"status": "ok"})


def _check_database() -> bool:
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
            return cursor.fetchone() == (1,)
    except Exception:
        logger.exception("health.database_failed")
        return False


def _check_redis() -> bool:
    try:
        client = redis.Redis.from_url(
            settings.REDIS_URL, socket_connect_timeout=2, socket_timeout=2
        )
        try:
            return bool(client.ping())
        finally:
            client.close()
    except Exception:
        logger.exception("health.redis_failed")
        return False


class ReadyView(_PublicHealthView):
    @extend_schema(
        responses={
            200: OpenApiResponse(description="Dependencies answer"),
            503: OpenApiResponse(description="A dependency is unavailable"),
        }
    )
    def get(self, request):
        checks = {"database": _check_database(), "redis": _check_redis()}
        ok = all(checks.values())
        body = {
            "status": "ok" if ok else "unavailable",
            "checks": {k: "ok" if v else "fail" for k, v in checks.items()},
        }
        return Response(body, status=200 if ok else 503)
