"""`/api/v1/sync/*` and `/api/v1/progress/summary` (API_SPECIFICATION §2.3)."""

from typing import ClassVar

from drf_spectacular.utils import OpenApiParameter, OpenApiResponse, extend_schema
from rest_framework import serializers
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.authentication import JWTAuthentication
from apps.accounts.permissions import IsLearner
from apps.core import idempotency
from apps.core.exceptions import ApiError
from apps.core.serializers import StrictSerializer
from apps.core.throttling import UserScopedThrottle

from ..services import sync

PROBLEM = OpenApiResponse(description="RFC 9457 problem details")


class SyncBatchSerializer(StrictSerializer):
    # Events are validated one by one in the service so that one bad event
    # does not reject the whole batch; only the envelope is checked here.
    events = serializers.ListField(
        child=serializers.JSONField(), max_length=sync.MAX_BATCH, allow_empty=False
    )


class _ResultSerializer(serializers.Serializer):
    client_event_id = serializers.CharField()
    status = serializers.ChoiceField(choices=["accepted", "duplicate", "conflict", "rejected"])
    code = serializers.CharField(required=False)


class SyncResultSerializer(serializers.Serializer):
    results = _ResultSerializer(many=True)
    accepted = serializers.IntegerField()
    duplicates = serializers.IntegerField()
    conflicts = serializers.IntegerField()
    rejected = serializers.IntegerField()


class _LearnerView(APIView):
    authentication_classes: ClassVar[list] = [JWTAuthentication]
    permission_classes: ClassVar[list] = [IsLearner]
    throttle_classes: ClassVar[list] = [UserScopedThrottle]


class SyncEventsView(_LearnerView):
    throttle_scope = "sync"

    @extend_schema(
        request=SyncBatchSerializer,
        parameters=[
            OpenApiParameter("Idempotency-Key", str, OpenApiParameter.HEADER, required=True)
        ],
        responses={
            200: SyncResultSerializer,
            409: SyncResultSerializer,
            400: PROBLEM,
            422: PROBLEM,
        },
        description=(
            "Upload up to 500 outbox events in one transaction. 409 when at least one "
            "event reused a client_event_id with a different payload; the other events "
            "are still applied and listed in `results`."
        ),
    )
    def post(self, request):
        key = idempotency.require_key(request)
        digest = idempotency.body_digest(request)
        if (hit := idempotency.lookup(request.user.pk, key, digest)) is not None:
            return Response(hit["body"], status=hit["status"])
        ser = SyncBatchSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        results = sync.ingest_batch(request.user, request.device, ser.validated_data["events"])
        counts = {
            k: sum(r.status == k for r in results)
            for k in ("accepted", "duplicate", "conflict", "rejected")
        }
        body = {
            "results": [r.as_dict() for r in results],
            "accepted": counts["accepted"],
            "duplicates": counts["duplicate"],
            "conflicts": counts["conflict"],
            "rejected": counts["rejected"],
        }
        code = 409 if counts["conflict"] else 200
        idempotency.store(request.user.pk, key, digest, code, body)
        return Response(body, status=code)


class SyncStateView(_LearnerView):
    throttle_scope = "sync"

    @extend_schema(
        parameters=[
            OpenApiParameter("since", int, description="Last `seq` the device has (0 = all)."),
            OpenApiParameter("limit", int, description="Max events (1..500, default 500)."),
        ],
        responses={200: OpenApiResponse(description="Events after `since`, oldest first")},
    )
    def get(self, request):
        try:
            since = int(request.query_params.get("since", "0"))
            limit = int(request.query_params.get("limit", str(sync.MAX_BATCH)))
        except ValueError:
            raise ApiError(400, "validation_error", "since/limit must be integers.") from None
        if since < 0 or not 1 <= limit <= sync.MAX_BATCH:
            raise ApiError(400, "validation_error", "since/limit out of range.")
        return Response(sync.pull(request.user, since, limit))


class ProgressSummaryView(_LearnerView):
    @extend_schema(
        responses={
            200: OpenApiResponse(
                description="Server-side aggregates over synced history",
            )
        }
    )
    def get(self, request):
        return Response(sync.summary(request.user))
