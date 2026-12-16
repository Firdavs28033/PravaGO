from django.urls import path

from .api import views

urlpatterns = [
    path("auth/guest", views.GuestView.as_view(), name="auth-guest"),
    path("auth/otp/request", views.OtpRequestView.as_view(), name="auth-otp-request"),
    path("auth/otp/verify", views.OtpVerifyView.as_view(), name="auth-otp-verify"),
    path("auth/token/refresh", views.RefreshView.as_view(), name="auth-token-refresh"),
    path("auth/logout", views.LogoutView.as_view(), name="auth-logout"),
    path("me", views.MeView.as_view(), name="me"),
    path("me/deletion/otp", views.DeletionOtpView.as_view(), name="me-deletion-otp"),
    path("me/deletion", views.DeletionView.as_view(), name="me-deletion"),
    path("me/export", views.ExportView.as_view(), name="me-export"),
    path("me/devices", views.DeviceView.as_view(), name="me-devices"),
]
