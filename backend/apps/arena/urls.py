from django.urls import path

from .api import views

urlpatterns = [
    path("arena/me", views.LobbyView.as_view(), name="arena-me"),
    path("arena/me/nickname", views.NicknameView.as_view(), name="arena-nickname"),
    path("arena/leaderboard", views.LeaderboardView.as_view(), name="arena-leaderboard"),
    path("arena/duels", views.DuelsView.as_view(), name="arena-duels"),
    path("arena/duels/<uuid:duel_id>", views.DuelView.as_view(), name="arena-duel"),
    path("arena/duels/<uuid:duel_id>/start", views.StartView.as_view(), name="arena-start"),
    path("arena/duels/<uuid:duel_id>/answers", views.AnswersView.as_view(), name="arena-answers"),
    path("arena/duels/<uuid:duel_id>/resign", views.ResignView.as_view(), name="arena-resign"),
]
