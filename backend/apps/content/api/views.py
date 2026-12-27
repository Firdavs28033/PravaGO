"""`/api/v1/content/packs/*`: distribution of signed content packs.

Public on purpose: packs hold no personal data, the app works for offline
guests without an account, and authenticity comes from the signature chain
(docs/ARCHITECTURE.md §4.3.1). Requests are limited per IP.
"""

from typing import ClassVar

from django.conf import settings
from django.http import FileResponse
from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, OpenApiResponse, extend_schema
from rest_framework import serializers
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.core.exceptions import ApiError
from apps.core.throttling import IpThrottle

from ..services import pack_catalog

PROBLEM = OpenApiResponse(description="RFC 9457 problem details")
CHANNEL = OpenApiParameter("channel", str, required=True)


class PackOfferSerializer(serializers.Serializer):
    manifest = serializers.CharField(help_text="Canonical JSON; verify these exact bytes.")
    signature = serializers.CharField(help_text="Base64 Ed25519 signature of `manifest`.")
    pack_version = serializers.IntegerField()
    size_bytes = serializers.IntegerField()


class RevocationsSerializer(serializers.Serializer):
    revocation_list = serializers.CharField(help_text="Root-signed document (base64).")


class _PublicContentView(APIView):
    authentication_classes: ClassVar[list] = []
    permission_classes: ClassVar[list] = [AllowAny]
    throttle_classes: ClassVar[list] = [IpThrottle]
    throttle_scope = "content"

    @staticmethod
    def channel(value: str | None) -> str:
        if value not in settings.CONTENT_CHANNELS:
            raise ApiError(404, "channel_not_found", "Unknown content channel.")
        return value


class LatestPackView(_PublicContentView):
    @extend_schema(
        parameters=[
            CHANNEL,
            OpenApiParameter("schema_version", int, required=True),
            OpenApiParameter("app_version", str, required=True),
        ],
        responses={200: PackOfferSerializer, 400: PROBLEM, 404: PROBLEM},
        description="Newest published, not revoked pack that this app version can open.",
    )
    def get(self, request):
        channel = self.channel(request.query_params.get("channel"))
        try:
            pack = pack_catalog.latest_pack(
                channel,
                schema_version=int(request.query_params["schema_version"]),
                app_version=request.query_params["app_version"][:32],
            )
        except (KeyError, ValueError):
            raise ApiError(
                400, "validation_error", "schema_version and app_version are required."
            ) from None
        if pack is None:
            raise ApiError(404, "pack_not_found", "No content pack for this app version.")
        return Response(
            {
                "manifest": pack.manifest,
                "signature": pack.signature,
                "pack_version": pack.pack_version,
                "size_bytes": pack.size_bytes,
            }
        )


class PackFileView(_PublicContentView):
    throttle_scope = "content_download"

    @extend_schema(
        responses={(200, "application/octet-stream"): OpenApiTypes.BINARY, 404: PROBLEM},
        description="The pack's SQLite file; its SHA-256 is in the signed manifest.",
    )
    def get(self, request, channel: str, pack_version: int):
        channel = self.channel(channel)
        pack = pack_catalog.available_packs(channel).filter(pack_version=pack_version).first()
        path = pack and pack_catalog.pack_file(channel, pack.pack_version)
        if not path or not path.is_file():
            raise ApiError(404, "pack_not_found", "No such content pack.")
        return FileResponse(path.open("rb"), content_type="application/octet-stream")


class RevocationListView(_PublicContentView):
    @extend_schema(
        parameters=[CHANNEL],
        responses={200: RevocationsSerializer, 404: PROBLEM},
        description="Latest root-signed revocation list; 404 when none was published.",
    )
    def get(self, request):
        channel = self.channel(request.query_params.get("channel"))
        encoded = pack_catalog.revocation_list(channel)
        if encoded is None:
            raise ApiError(404, "revocations_not_found", "No revocation list published.")
        return Response({"revocation_list": encoded})
