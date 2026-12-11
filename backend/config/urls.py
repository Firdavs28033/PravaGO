from django.conf import settings
from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("api/v1/", include("apps.core.urls")),
]

# Django Admin (future content CMS) is mounted only in dev until staff auth,
# 2FA and IP restrictions land (docs/SECURITY.md).
if settings.DEBUG:
    urlpatterns.append(path("admin/", admin.site.urls))
