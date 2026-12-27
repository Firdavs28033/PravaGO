"""Editorial queue for AI text and learners' reports."""

from django.contrib import admin, messages
from django.core.exceptions import ValidationError

from .models import Flag, MonthlySpend, OptionExplanation, RequestLog, UniversalExplanation
from .services import review


class _ReadOnly(admin.ModelAdmin):
    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(UniversalExplanation, OptionExplanation)
class ExplanationAdmin(_ReadOnly):
    list_display = ("question_revision", "lang", "review_status", "model_id", "created_at")
    list_filter = ("review_status", "lang", "kb_version")
    search_fields = ("=id", "question_revision__question__public_code")
    actions = ["reject", "promote"]

    def _run(self, request, queryset, fn, done):
        for row in queryset:
            try:
                fn(row, actor=request.user)
                self.message_user(request, f"{row}: {done}", messages.SUCCESS)
            except ValidationError as exc:
                self.message_user(request, f"{row}: {exc}", messages.ERROR)

    @admin.action(description="Reject (never show again)", permissions=["edit_content"])
    def reject(self, request, queryset):
        self._run(request, queryset, review.reject, "rejected")

    @admin.action(
        description="Copy into a new draft revision for review", permissions=["edit_content"]
    )
    def promote(self, request, queryset):
        self._run(request, queryset, review.promote, "copied into a draft revision")

    def has_edit_content_permission(self, request):
        return request.user.has_perm("content.change_questionrevision")


@admin.register(Flag)
class FlagAdmin(admin.ModelAdmin):
    list_display = ("created_at", "target_type", "target_id", "reason", "status")
    list_filter = ("status", "target_type", "reason")
    readonly_fields = ("target_type", "target_id", "reason", "comment", "created_at")
    exclude = ("user",)  # editors do not need to know who reported

    def has_add_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(RequestLog)
class RequestLogAdmin(_ReadOnly):
    list_display = ("created_at", "kind", "status", "detail", "cache_hit", "cost_micro_usd")
    list_filter = ("status", "kind", "cache_hit", "provider")
    exclude = ("user",)


@admin.register(MonthlySpend)
class MonthlySpendAdmin(_ReadOnly):
    list_display = ("month", "committed_micro_usd")
