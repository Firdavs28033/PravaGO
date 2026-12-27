"""`/api/v1/ai/*` (API_SPECIFICATION §2.4)."""

from typing import ClassVar

from drf_spectacular.utils import OpenApiParameter, OpenApiResponse, extend_schema
from rest_framework import serializers
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.authentication import JWTAuthentication
from apps.accounts.models import Lang
from apps.accounts.permissions import IsActiveGuestOrLearner, IsLearner
from apps.core import idempotency
from apps.core.serializers import StrictSerializer
from apps.core.throttling import UserScopedThrottle

from ..models import Flag
from ..providers import get_provider
from ..services import budget, review, tutor

PROBLEM = OpenApiResponse(description="RFC 9457 problem details")
IDEMPOTENCY = OpenApiParameter("Idempotency-Key", str, OpenApiParameter.HEADER, required=True)


class ExplanationRequestSerializer(StrictSerializer):
    question_revision_id = serializers.UUIDField()
    lang = serializers.ChoiceField(choices=Lang.choices)
    selected_option_id = serializers.UUIDField(required=False, allow_null=True)


class MessageRequestSerializer(StrictSerializer):
    message = serializers.CharField(max_length=tutor.MAX_MESSAGE)
    lang = serializers.ChoiceField(choices=Lang.choices)
    question_revision_id = serializers.UUIDField(required=False, allow_null=True)
    selected_option_id = serializers.UUIDField(required=False, allow_null=True)


class FlagRequestSerializer(StrictSerializer):
    target_type = serializers.ChoiceField(choices=Flag.Target.choices)
    reason = serializers.ChoiceField(choices=Flag.Reason.choices)
    comment = serializers.CharField(max_length=500, required=False, allow_blank=True, default="")


class QuotaSerializer(serializers.Serializer):
    limit = serializers.IntegerField()
    remaining = serializers.IntegerField()
    resets_at = serializers.DateTimeField()


class QuotaStatusSerializer(QuotaSerializer):
    ai_available = serializers.BooleanField()


class RuleRefSerializer(serializers.Serializer):
    document = serializers.CharField()
    clause = serializers.CharField()
    version_label = serializers.CharField()
    excerpt = serializers.CharField()


class _OptionReasonSerializer(serializers.Serializer):
    option_id = serializers.UUIDField()
    is_correct = serializers.BooleanField()
    reason = serializers.CharField()


_FALLBACK = serializers.ChoiceField(
    choices=[tutor.INSUFFICIENT, tutor.UNAVAILABLE, tutor.QUOTA], allow_null=True
)


class ExplanationSerializer(serializers.Serializer):
    explanation_id = serializers.UUIDField()
    target_type = serializers.CharField()
    source = serializers.CharField(help_text="reviewed | ai_unreviewed | static_fallback")
    cache = serializers.CharField(help_text="hit | miss")
    insufficient_evidence = serializers.BooleanField()
    fallback_reason = _FALLBACK
    correct_reasoning = serializers.CharField()
    per_option = _OptionReasonSerializer(many=True)
    simple_summary = serializers.CharField(allow_blank=True)
    rule_refs = RuleRefSerializer(many=True)
    quota = QuotaSerializer()


class MessageAnswerSerializer(serializers.Serializer):
    message_id = serializers.UUIDField(allow_null=True)
    target_type = serializers.CharField()
    source = serializers.CharField(help_text="ai_unreviewed | static_fallback")
    cache = serializers.CharField(help_text="hit | miss")
    insufficient_evidence = serializers.BooleanField()
    fallback_reason = _FALLBACK
    answer = serializers.CharField(allow_blank=True)
    explanation = serializers.CharField(allow_blank=True)
    rule_refs = RuleRefSerializer(many=True)
    quota = QuotaSerializer()


class _AiView(APIView):
    authentication_classes: ClassVar[list] = [JWTAuthentication]
    permission_classes: ClassVar[list] = [IsLearner]
    throttle_classes: ClassVar[list] = [UserScopedThrottle]
    throttle_scope = "ai"

    def _idempotent(self, request, serializer_cls, run) -> Response:
        key = idempotency.require_key(request)
        digest = idempotency.body_digest(request)
        if (hit := idempotency.lookup(request.user.pk, key, digest)) is not None:
            return Response(hit["body"], status=hit["status"])
        ser = serializer_cls(data=request.data)
        ser.is_valid(raise_exception=True)
        body = {**run(ser.validated_data), "quota": budget.quota(request.user)}
        idempotency.store(request.user.pk, key, digest, 200, body)
        return Response(body)


class ExplanationView(_AiView):
    permission_classes: ClassVar[list] = [IsActiveGuestOrLearner]

    @extend_schema(
        request=ExplanationRequestSerializer,
        parameters=[IDEMPOTENCY],
        responses={
            200: ExplanationSerializer, 400: PROBLEM, 404: PROBLEM, 429: PROBLEM, 503: PROBLEM,
        },
        description=(
            "Reviewed explanation if it covers the request; otherwise a grounded AI "
            "explanation labelled `ai_unreviewed`, or `static_fallback` with a "
            "`fallback_reason`. 503 `ai_busy`: another request is generating the same "
            "explanation, retry shortly."
        ),
    )  # fmt: skip
    def post(self, request):
        def run(d):
            rev = tutor.get_revision(d["question_revision_id"])
            return tutor.explain(request.user, rev, d["lang"], d.get("selected_option_id"))

        return self._idempotent(request, ExplanationRequestSerializer, run)


class MessageView(_AiView):
    @extend_schema(
        request=MessageRequestSerializer,
        parameters=[IDEMPOTENCY],
        responses={
            200: MessageAnswerSerializer, 400: PROBLEM, 404: PROBLEM, 429: PROBLEM, 503: PROBLEM,
        },
        description="Free-text question about the rules. Answers are private to the learner.",
    )  # fmt: skip
    def post(self, request):
        def run(d):
            rev_id = d.get("question_revision_id")
            rev = tutor.get_revision(rev_id) if rev_id else None
            return tutor.ask(
                request.user, d["message"], d["lang"], rev, d.get("selected_option_id")
            )

        return self._idempotent(request, MessageRequestSerializer, run)


class QuotaView(_AiView):
    permission_classes: ClassVar[list] = [IsActiveGuestOrLearner]
    throttle_scope = "user"

    @extend_schema(responses={200: QuotaStatusSerializer})
    def get(self, request):
        return Response({**budget.quota(request.user), "ai_available": get_provider() is not None})


class FlagView(_AiView):
    @extend_schema(request=FlagRequestSerializer, responses={204: None, 400: PROBLEM, 404: PROBLEM})
    def post(self, request, explanation_id):
        ser = FlagRequestSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        d = ser.validated_data
        review.flag(request.user, d["target_type"], explanation_id, d["reason"], d["comment"])
        return Response(status=204)
