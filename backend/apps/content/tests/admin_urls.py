"""URLconf used only by admin tests (the real admin is mounted only when DEBUG)."""

from django.contrib import admin
from django.urls import path

urlpatterns = [path("admin/", admin.site.urls)]
