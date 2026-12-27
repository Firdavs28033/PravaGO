from rest_framework import serializers


class StrictSerializer(serializers.Serializer):
    """Rejects unknown fields on write endpoints (docs/SECURITY.md §4)."""

    def to_internal_value(self, data):
        if isinstance(data, dict):
            unknown = set(data) - set(self.fields)
            if unknown:
                raise serializers.ValidationError(
                    {
                        k: [serializers.ErrorDetail("Unknown field.", code="unknown_field")]
                        for k in sorted(unknown)
                    }
                )
        return super().to_internal_value(data)
