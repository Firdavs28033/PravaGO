from django.urls import path

from .api import views

urlpatterns = [
    path("sync/events", views.SyncEventsView.as_view(), name="sync-events"),
    path("sync/state", views.SyncStateView.as_view(), name="sync-state"),
    path("progress/summary", views.ProgressSummaryView.as_view(), name="progress-summary"),
]
