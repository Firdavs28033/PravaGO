from django.conf import settings
from django.contrib import admin
from django.urls import include, path
from drf_spectacular.views import SpectacularAPIView

urlpatterns = [
    path("api/v1/", include("apps.core.urls")),
    path("api/v1/", include("apps.accounts.urls")),
    path("api/v1/", include("apps.content.urls")),
    path("api/v1/", include("apps.learning.urls")),
    path("api/v1/", include("apps.arena.urls")),
]

# OpenAPI schema: outside production only (docs/API_SPECIFICATION.md §2.9).
if settings.EXPOSE_API_SCHEMA:
    urlpatterns.append(path("api/v1/schema", SpectacularAPIView.as_view(), name="schema"))

# Django Admin (content CMS) is mounted only in dev until staff auth,
# 2FA and IP restrictions land (docs/SECURITY.md).
if settings.DEBUG:
    urlpatterns.append(path("admin/", admin.site.urls))
