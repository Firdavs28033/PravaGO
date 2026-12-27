from django.urls import path

from .api import views

urlpatterns = [
    path("auth/guest", views.GuestView.as_view(), name="auth-guest"),
    path("auth/telegram/start", views.TelegramStartView.as_view(), name="auth-telegram-start"),
    path(
        "auth/telegram/complete",
        views.TelegramCompleteView.as_view(),
        name="auth-telegram-complete",
    ),
    path("auth/token/refresh", views.RefreshView.as_view(), name="auth-token-refresh"),
    path("auth/logout", views.LogoutView.as_view(), name="auth-logout"),
    path("me", views.MeView.as_view(), name="me"),
    path("me/deletion/telegram", views.DeletionReauthView.as_view(), name="me-deletion-telegram"),
    path("me/deletion", views.DeletionView.as_view(), name="me-deletion"),
    path("me/export", views.ExportView.as_view(), name="me-export"),
    path("me/devices", views.DeviceView.as_view(), name="me-devices"),
]
