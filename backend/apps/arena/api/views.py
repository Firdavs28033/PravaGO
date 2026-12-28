"""`/api/v1/arena/*`: rated duels (API_SPECIFICATION §2.6, docs/DUELS.md)."""

from typing import ClassVar

from drf_spectacular.utils import OpenApiResponse, extend_schema
from rest_framework import serializers
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.authentication import JWTAuthentication
from apps.accounts.permissions import IsLearner
from apps.core.serializers import StrictSerializer
from apps.core.throttling import UserScopedThrottle

from ..services import duels

PROBLEM = OpenApiResponse(description="RFC 9457 problem details")
STATE = OpenApiResponse(description="Duel state for this player (docs/DUELS.md §5)")
LOBBY = OpenApiResponse(description="Nickname, rating, record, rank and the duel in progress")


class SearchSerializer(StrictSerializer):
    channel = serializers.CharField(max_length=16)
    pack_version = serializers.IntegerField(min_value=1, max_value=2**53)


class AnswerSerializer(StrictSerializer):
    position = serializers.IntegerField(min_value=0, max_value=duels.QUESTIONS - 1)
    option_id = serializers.UUIDField()


class _ArenaView(APIView):
    authentication_classes: ClassVar[list] = [JWTAuthentication]
    permission_classes: ClassVar[list] = [IsLearner]
    throttle_classes: ClassVar[list] = [UserScopedThrottle]


class LobbyView(_ArenaView):
    @extend_schema(responses={200: LOBBY})
    def get(self, request):
        return Response(duels.lobby(request.user))


class NicknameView(_ArenaView):
    throttle_scope = "duel_nickname"

    @extend_schema(
        request=None,
        responses={200: LOBBY},
        description="Draw another generated nickname. Free text is not accepted.",
    )
    def post(self, request):
        duels.change_nickname(request.user)
        return Response(duels.lobby(request.user))


class LeaderboardView(_ArenaView):
    @extend_schema(responses={200: OpenApiResponse(description="Top players and own rank")})
    def get(self, request):
        return Response(duels.leaderboard(request.user))


class DuelsView(_ArenaView):
    def get_throttles(self):
        self.throttle_scope = "duel_search" if self.request.method == "POST" else "user"
        return super().get_throttles()

    @extend_schema(
        operation_id="arena_duels_list",
        responses={200: OpenApiResponse(description="The last 20 duels")},
    )
    def get(self, request):
        return Response({"duels": duels.history(request.user)})

    @extend_schema(
        request=SearchSerializer,
        responses={200: STATE, 400: PROBLEM, 409: PROBLEM},
        description=(
            "Look for an opponent of a similar rating. Returns the duel already in "
            "progress if there is one. Poll the duel while it is `waiting`."
        ),
    )
    def post(self, request):
        ser = SearchSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        pack = duels.usable_pack(**ser.validated_data)
        return Response(duels.state(request.user, duels.search(request.user, pack)))


class DuelView(_ArenaView):
    @extend_schema(
        responses={200: STATE, 404: PROBLEM},
        description="Poll. While searching, the answer may carry another duel's id: follow it.",
    )
    def get(self, request, duel_id):
        return Response(duels.state(request.user, duels.poll(request.user, duel_id)))


class StartView(_ArenaView):
    @extend_schema(
        request=None,
        responses={200: STATE, 404: PROBLEM, 409: PROBLEM},
        description="Stop waiting and play now; an opponent can join within 48 hours.",
    )
    def post(self, request, duel_id):
        return Response(duels.state(request.user, duels.start_alone(request.user, duel_id)))


class AnswersView(_ArenaView):
    @extend_schema(
        request=AnswerSerializer,
        responses={200: STATE, 400: PROBLEM, 404: PROBLEM, 409: PROBLEM},
        description="Answer the current question. Safe to repeat with the same option.",
    )
    def post(self, request, duel_id):
        ser = AnswerSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        duel = duels.answer(request.user, duel_id, **ser.validated_data)
        return Response(duels.state(request.user, duel))


class ResignView(_ArenaView):
    @extend_schema(
        request=None,
        responses={200: STATE, 204: None, 404: PROBLEM},
        description="Resign, or cancel a search (204).",
    )
    def post(self, request, duel_id):
        duel = duels.resign(request.user, duel_id)
        if duel is None:
            return Response(status=204)
        return Response(duels.state(request.user, duel))
