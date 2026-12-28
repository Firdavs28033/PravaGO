"""Content CMS on Django Admin (docs/ARCHITECTURE.md, Phase 2).

Editorial rules enforced here (and again in the model/DB layer):
- only `draft` revisions are editable; everything else is read-only;
- corrections go through the "Create new revision" action;
- approval requires a reviewer who is not the author;
- signing keys and packs are created by management commands only, never by
  hand (private keys never touch the database).
"""

from django.contrib import admin, messages
from django.core.exceptions import PermissionDenied, ValidationError

from .models import (
    AnswerOption,
    AnswerOptionTranslation,
    Category,
    ContentPack,
    ExamConfig,
    License,
    MediaAsset,
    PackRevocation,
    Question,
    QuestionRevision,
    QuestionTranslation,
    RevisionMedia,
    RuleClause,
    RuleDocument,
    RuleDocumentVersion,
    Sign,
    SigningKey,
    Source,
    Ticket,
    TicketItem,
    Topic,
)
from .services import workflow


class ReadOnlyAdminMixin:
    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


class DraftOnlyInlineMixin:
    """Inline children of a revision are editable only while it is a draft."""

    def _editable(self, obj):
        rev = obj if isinstance(obj, QuestionRevision) else getattr(obj, "revision", None)
        return rev is None or rev.is_draft

    def has_add_permission(self, request, obj=None):
        return self._editable(obj) and super().has_add_permission(request, obj)

    def has_change_permission(self, request, obj=None):
        return self._editable(obj) and super().has_change_permission(request, obj)

    def has_delete_permission(self, request, obj=None):
        return self._editable(obj) and super().has_delete_permission(request, obj)


@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ("slug", "name_uz_latn", "sort_order")


@admin.register(Topic)
class TopicAdmin(admin.ModelAdmin):
    list_display = ("slug", "name_uz_latn", "category", "exam_weight", "sort_order")
    list_filter = ("category",)
    search_fields = ("slug", "name_uz_latn", "name_ru")


@admin.register(License)
class LicenseAdmin(admin.ModelAdmin):
    list_display = ("code", "allows_commercial_use", "allows_modification", "valid_until")


@admin.register(Source)
class SourceAdmin(admin.ModelAdmin):
    list_display = ("name", "kind", "license")
    list_filter = ("kind",)


class RuleDocumentVersionInline(admin.TabularInline):
    model = RuleDocumentVersion
    extra = 0


@admin.register(RuleDocument)
class RuleDocumentAdmin(admin.ModelAdmin):
    list_display = ("code", "title")
    inlines = [RuleDocumentVersionInline]


@admin.register(RuleClause)
class RuleClauseAdmin(admin.ModelAdmin):
    list_display = ("document_version", "clause_ref", "lang")
    list_filter = ("lang", "document_version__status")
    search_fields = ("clause_ref", "text")


@admin.register(MediaAsset)
class MediaAssetAdmin(admin.ModelAdmin):
    list_display = ("storage_key", "kind", "license", "bytes", "alt_text_uz_latn")
    search_fields = ("storage_key",)


class QuestionTranslationInline(DraftOnlyInlineMixin, admin.StackedInline):
    model = QuestionTranslation
    extra = 0


class AnswerOptionInline(DraftOnlyInlineMixin, admin.TabularInline):
    model = AnswerOption
    extra = 0
    show_change_link = True


class RevisionMediaInline(DraftOnlyInlineMixin, admin.TabularInline):
    model = RevisionMedia
    extra = 0


@admin.register(QuestionRevision)
class QuestionRevisionAdmin(admin.ModelAdmin):
    list_display = (
        "__str__", "status", "rules_check", "difficulty", "author", "reviewer", "created_at",
    )  # fmt: skip
    list_filter = ("status", "rules_check", "question__topic")
    search_fields = ("question__public_code", "translations__stem")
    inlines = [QuestionTranslationInline, AnswerOptionInline, RevisionMediaInline]
    filter_horizontal = ("rule_clauses",)
    actions = ["submit_for_review", "approve", "publish", "create_new_revision"]
    readonly_fields = ("status", "reviewer", "reviewed_at", "content_hash", "created_at")

    def get_readonly_fields(self, request, obj=None):
        if obj is not None and not obj.is_draft:
            return [f.name for f in self.model._meta.fields] + ["rule_clauses"]
        return self.readonly_fields

    def has_delete_permission(self, request, obj=None):
        return False  # revisions are kept forever (attempts reference them)

    def save_model(self, request, obj, form, change):
        if not change and obj.author_id is None:
            obj.author = request.user
        super().save_model(request, obj, form, change)

    def _run(self, request, queryset, fn, done):
        ok = 0
        for rev in queryset:
            try:
                fn(rev)
                ok += 1
            except (ValidationError, PermissionDenied) as exc:
                self.message_user(request, f"{rev}: {exc}", messages.ERROR)
        if ok:
            self.message_user(request, f"{ok} {done}", messages.SUCCESS)

    @admin.action(description="Submit for review")
    def submit_for_review(self, request, queryset):
        self._run(request, queryset, workflow.submit_for_review, "submitted for review")

    @admin.action(description="Approve (reviewer must not be the author)")
    def approve(self, request, queryset):
        self._run(request, queryset, lambda r: workflow.approve(r, request.user), "approved")

    @admin.action(description="Publish")
    def publish(self, request, queryset):
        self._run(request, queryset, workflow.publish, "published")

    @admin.action(description="Create new draft revision for corrections")
    def create_new_revision(self, request, queryset):
        self._run(
            request,
            queryset,
            lambda r: workflow.new_revision(
                r, author=request.user, change_note=f"Correction of r{r.revision_no}"
            ),
            "new draft revisions created",
        )


class AnswerOptionTranslationInline(admin.TabularInline):
    model = AnswerOptionTranslation
    extra = 0

    def _editable(self, obj):
        return obj is None or obj.revision.is_draft

    def has_add_permission(self, request, obj=None):
        return self._editable(obj) and super().has_add_permission(request, obj)

    def has_change_permission(self, request, obj=None):
        return self._editable(obj) and super().has_change_permission(request, obj)

    def has_delete_permission(self, request, obj=None):
        return self._editable(obj) and super().has_delete_permission(request, obj)


@admin.register(AnswerOption)
class AnswerOptionAdmin(admin.ModelAdmin):
    list_display = ("revision", "position", "is_correct")
    inlines = [AnswerOptionTranslationInline]

    def has_change_permission(self, request, obj=None):
        return (obj is None or obj.revision.is_draft) and super().has_change_permission(
            request, obj
        )

    def has_delete_permission(self, request, obj=None):
        return (obj is None or obj.revision.is_draft) and super().has_delete_permission(
            request, obj
        )


class RevisionInline(admin.TabularInline):
    model = QuestionRevision
    fields = ("revision_no", "status", "author", "reviewer", "created_at")
    readonly_fields = fields
    extra = 0
    show_change_link = True
    can_delete = False

    def has_add_permission(self, request, obj=None):
        return False


@admin.register(Question)
class QuestionAdmin(admin.ModelAdmin):
    list_display = ("public_code", "topic", "status", "source", "current_published_revision")
    list_filter = ("status", "topic", "source__kind")
    search_fields = ("public_code",)
    readonly_fields = ("status", "current_published_revision", "created_at")
    inlines = [RevisionInline]
    actions = ["archive"]

    def has_delete_permission(self, request, obj=None):
        return False

    @admin.action(description="Archive (removed from the next pack)")
    def archive(self, request, queryset):
        for q in queryset:
            workflow.archive(q)
        self.message_user(request, f"{queryset.count()} archived", messages.SUCCESS)


class TicketItemInline(admin.TabularInline):
    model = TicketItem
    extra = 0
    raw_id_fields = ("question",)


@admin.register(Ticket)
class TicketAdmin(admin.ModelAdmin):
    list_display = ("code", "name_uz_latn", "kind", "category_code", "status")
    list_filter = ("kind", "category_code", "status")
    inlines = [TicketItemInline]


@admin.register(Sign)
class SignAdmin(admin.ModelAdmin):
    list_display = ("code", "group", "name_uz_latn", "source", "reviewed")
    list_filter = ("reviewed", "group", "source__kind")
    search_fields = ("code", "name_uz_latn", "name_ru")


@admin.register(SigningKey)
class SigningKeyAdmin(ReadOnlyAdminMixin, admin.ModelAdmin):
    """Keys are registered by `manage.py content_keys` / offline ceremony only."""

    list_display = ("key_id", "status", "valid_from", "valid_until", "revoked_at")


@admin.register(ContentPack)
class ContentPackAdmin(ReadOnlyAdminMixin, admin.ModelAdmin):
    """Packs are built by `manage.py build_content_pack` only."""

    list_display = (
        "channel",
        "pack_version",
        "status",
        "contains_synthetic",
        "contains_unreviewed",
        "issued_at",
    )
    list_filter = ("channel", "status")
    exclude = ("revisions",)


@admin.register(ExamConfig)
class ExamConfigAdmin(admin.ModelAdmin):
    """Exam parameters are legal facts approved by the PO; changing an active
    config means adding a new version, never editing the old one."""

    list_display = (
        "code", "version", "license_category", "question_count", "time_limit_sec",
        "min_correct", "status",
    )  # fmt: skip
    list_filter = ("license_category", "status")

    def get_readonly_fields(self, request, obj=None):
        if obj is not None and obj.status != ExamConfig.Status.DRAFT:
            return [f.name for f in self.model._meta.fields]
        return ()

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(PackRevocation)
class PackRevocationAdmin(admin.ModelAdmin):
    list_display = ("channel", "revoked_pack_version", "revoked_key_id", "reason", "revoked_at")

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False
