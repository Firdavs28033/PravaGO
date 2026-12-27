from django.urls import path

from .api.views import LatestPackView, PackFileView, RevocationListView

urlpatterns = [
    path("content/packs/latest", LatestPackView.as_view(), name="content-pack-latest"),
    path("content/packs/revocations", RevocationListView.as_view(), name="content-revocations"),
    path(
        "content/packs/<str:channel>/<int:pack_version>/file",
        PackFileView.as_view(),
        name="content-pack-file",
    ),
]
