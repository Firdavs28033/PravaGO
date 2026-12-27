from django.urls import path

from .api import views

urlpatterns = [
    path("ai/explanations", views.ExplanationView.as_view()),
    path("ai/explanations/<uuid:explanation_id>/flags", views.FlagView.as_view()),
    path("ai/messages", views.MessageView.as_view()),
    path("ai/quota", views.QuotaView.as_view()),
]
