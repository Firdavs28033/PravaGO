"""Content domain (docs/DATABASE_SCHEMA.md §2).

Key invariants:
- A question has a stable identity; its text lives in immutable revisions.
- A revision is editable only while `draft`; afterwards corrections create a
  new revision (enforced in `save()` and by a PostgreSQL trigger).
- Revisions referenced by packs (and later by attempts) are never deleted
  (`on_delete=PROTECT`).
"""

import uuid

from django.conf import settings
from django.core.exceptions import ValidationError
from django.db import models
from django.db.models import Q

LANGS = ("uz_latn", "uz_cyrl", "ru")
LANG_CHOICES = [(code, code) for code in LANGS]


class UUIDModel(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)

    class Meta:
        abstract = True


class Category(UUIDModel):
    slug = models.SlugField(unique=True)
    name_uz_latn = models.CharField(max_length=120)
    name_uz_cyrl = models.CharField(max_length=120)
    name_ru = models.CharField(max_length=120)
    sort_order = models.IntegerField(default=0)

    class Meta:
        ordering = ["sort_order", "slug"]
        verbose_name_plural = "categories"

    def __str__(self):
        return self.name_uz_latn


class Topic(UUIDModel):
    category = models.ForeignKey(Category, on_delete=models.PROTECT, related_name="topics")
    slug = models.SlugField(unique=True)
    name_uz_latn = models.CharField(max_length=160)
    name_uz_cyrl = models.CharField(max_length=160)
    name_ru = models.CharField(max_length=160)
    exam_weight = models.DecimalField(max_digits=5, decimal_places=4, default=0)
    sort_order = models.IntegerField(default=0)

    class Meta:
        ordering = ["sort_order", "slug"]

    def __str__(self):
        return self.name_uz_latn


class License(UUIDModel):
    code = models.CharField(max_length=64, unique=True)
    allows_commercial_use = models.BooleanField(default=False)
    allows_modification = models.BooleanField(default=False)
    valid_from = models.DateField(null=True, blank=True)
    valid_until = models.DateField(null=True, blank=True)

    def is_valid_on(self, day) -> bool:
        return (self.valid_from is None or self.valid_from <= day) and (
            self.valid_until is None or day <= self.valid_until
        )

    def __str__(self):
        return self.code


class Source(UUIDModel):
    class Kind(models.TextChoices):
        OFFICIAL = "official"
        PARTNER = "partner"
        IN_HOUSE = "in_house"
        SYNTHETIC = "synthetic"

    kind = models.CharField(max_length=16, choices=Kind.choices)
    name = models.CharField(max_length=200)
    license = models.ForeignKey(License, on_delete=models.PROTECT)
    contact = models.CharField(max_length=200, blank=True)
    agreement_ref = models.CharField(max_length=200, blank=True)

    def __str__(self):
        return f"{self.name} ({self.kind})"


class RuleDocument(UUIDModel):
    code = models.CharField(max_length=64, unique=True)
    title = models.CharField(max_length=300)

    def __str__(self):
        return self.code


class RuleDocumentVersion(UUIDModel):
    class Status(models.TextChoices):
        DRAFT = "draft"
        VERIFIED = "verified"
        ACTIVE = "active"
        SUPERSEDED = "superseded"

    document = models.ForeignKey(RuleDocument, on_delete=models.PROTECT, related_name="versions")
    version_label = models.CharField(max_length=64)
    effective_from = models.DateField()
    effective_until = models.DateField(null=True, blank=True)
    source_url = models.URLField(blank=True)
    official_publication_ref = models.CharField(max_length=300, blank=True)
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.DRAFT)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["document", "version_label"], name="uniq_doc_version")
        ]

    def __str__(self):
        return f"{self.document.code} {self.version_label}"


class RuleClause(UUIDModel):
    document_version = models.ForeignKey(
        RuleDocumentVersion, on_delete=models.PROTECT, related_name="clauses"
    )
    clause_ref = models.CharField(max_length=32)
    lang = models.CharField(max_length=8, choices=LANG_CHOICES)
    text = models.TextField()

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=["document_version", "clause_ref", "lang"], name="uniq_clause_lang"
            )
        ]

    @property
    def is_active(self) -> bool:
        return self.document_version.status == RuleDocumentVersion.Status.ACTIVE

    def __str__(self):
        return f"{self.document_version} §{self.clause_ref} ({self.lang})"


class MediaAsset(UUIDModel):
    class Kind(models.TextChoices):
        IMAGE = "image"
        SVG = "svg"

    kind = models.CharField(max_length=8, choices=Kind.choices)
    storage_key = models.CharField(max_length=300, unique=True)
    sha256 = models.CharField(max_length=64)
    width = models.IntegerField(null=True, blank=True)
    height = models.IntegerField(null=True, blank=True)
    bytes = models.IntegerField()
    license = models.ForeignKey(License, on_delete=models.PROTECT)
    alt_text_uz_latn = models.CharField(max_length=300)
    alt_text_uz_cyrl = models.CharField(max_length=300)
    alt_text_ru = models.CharField(max_length=300)

    def __str__(self):
        return self.storage_key


class Question(UUIDModel):
    class Status(models.TextChoices):
        DRAFT = "draft"
        IN_REVIEW = "in_review"
        APPROVED = "approved"
        PUBLISHED = "published"
        ARCHIVED = "archived"

    public_code = models.CharField(max_length=32, unique=True)
    topic = models.ForeignKey(Topic, on_delete=models.PROTECT, related_name="questions")
    source = models.ForeignKey(Source, on_delete=models.PROTECT)
    current_published_revision = models.ForeignKey(
        "QuestionRevision",
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="+",
    )
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.DRAFT)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["public_code"]

    @property
    def is_synthetic(self) -> bool:
        return self.source.kind == Source.Kind.SYNTHETIC

    def __str__(self):
        return self.public_code


class RevisionImmutableError(ValidationError):
    pass


class QuestionRevision(UUIDModel):
    class Status(models.TextChoices):
        DRAFT = "draft"
        IN_REVIEW = "in_review"
        APPROVED = "approved"
        PUBLISHED = "published"
        SUPERSEDED = "superseded"

    class RulesCheck(models.TextChoices):
        """Result of comparing the item with the text of the traffic rules.

        It is a desk check against the law, not the instructor review that
        `status`/`reviewer` record.
        """

        NOT_CHECKED = "not_checked"
        CONFIRMED = "confirmed"
        UNCONFIRMED = "unconfirmed"  # the rules text alone does not settle it
        CONFLICT = "conflict"  # contradicts the rules text; blocks publication

    question = models.ForeignKey(Question, on_delete=models.PROTECT, related_name="revisions")
    revision_no = models.PositiveIntegerField()
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.DRAFT)
    difficulty = models.PositiveSmallIntegerField(default=3)
    question_type = models.CharField(max_length=16, default="single_choice")
    effective_from = models.DateField(null=True, blank=True)
    effective_until = models.DateField(null=True, blank=True)
    change_note = models.CharField(max_length=500, blank=True)
    rules_check = models.CharField(
        max_length=16, choices=RulesCheck.choices, default=RulesCheck.NOT_CHECKED
    )
    rules_check_note = models.TextField(blank=True)
    author = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    reviewer = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    reviewed_at = models.DateTimeField(null=True, blank=True)
    content_hash = models.CharField(max_length=64, blank=True, db_index=True)
    rule_clauses = models.ManyToManyField(RuleClause, blank=True, related_name="revisions")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["question__public_code", "revision_no"]
        constraints = [
            models.UniqueConstraint(fields=["question", "revision_no"], name="uniq_revision_no"),
            models.CheckConstraint(
                condition=Q(difficulty__gte=1) & Q(difficulty__lte=5), name="difficulty_1_5"
            ),
            models.CheckConstraint(
                condition=Q(reviewer__isnull=True) | ~Q(reviewer=models.F("author")),
                name="reviewer_not_author",
            ),
        ]

    @property
    def is_draft(self) -> bool:
        return self.status == self.Status.DRAFT

    def save(self, *args, **kwargs):
        if not self._state.adding:
            stored = type(self).objects.only("status").get(pk=self.pk)
            if stored.status != self.Status.DRAFT:
                # Only workflow metadata may change after draft.
                allowed = {"status", "reviewer", "reviewed_at"}
                fields = set(kwargs.get("update_fields") or [])
                if not fields or not fields <= allowed:
                    raise RevisionImmutableError(
                        "Revision is immutable once it leaves draft; create a new revision."
                    )
        super().save(*args, **kwargs)

    def __str__(self):
        return f"{self.question.public_code} r{self.revision_no}"


class _RevisionChild(UUIDModel):
    """Children of a revision may only change while the revision is draft."""

    class Meta:
        abstract = True

    def _revision(self):
        raise NotImplementedError

    def save(self, *args, **kwargs):
        if not self._revision().is_draft:
            raise RevisionImmutableError("Revision content is immutable once it leaves draft.")
        super().save(*args, **kwargs)

    def delete(self, *args, **kwargs):
        if not self._revision().is_draft:
            raise RevisionImmutableError("Revision content is immutable once it leaves draft.")
        return super().delete(*args, **kwargs)


class QuestionTranslation(_RevisionChild):
    class Status(models.TextChoices):
        MACHINE_DRAFT = "machine_draft"
        HUMAN_REVIEWED = "human_reviewed"

    revision = models.ForeignKey(
        QuestionRevision, on_delete=models.PROTECT, related_name="translations"
    )
    lang = models.CharField(max_length=8, choices=LANG_CHOICES)
    stem = models.TextField()
    explanation = models.TextField()
    translation_status = models.CharField(
        max_length=16, choices=Status.choices, default=Status.MACHINE_DRAFT
    )

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["revision", "lang"], name="uniq_translation_lang")
        ]

    def _revision(self):
        return self.revision


class AnswerOption(_RevisionChild):
    revision = models.ForeignKey(QuestionRevision, on_delete=models.PROTECT, related_name="options")
    position = models.PositiveSmallIntegerField()
    is_correct = models.BooleanField(default=False)

    class Meta:
        ordering = ["position"]
        constraints = [
            models.UniqueConstraint(fields=["revision", "position"], name="uniq_option_position")
        ]

    def _revision(self):
        return self.revision


class AnswerOptionTranslation(_RevisionChild):
    option = models.ForeignKey(AnswerOption, on_delete=models.PROTECT, related_name="translations")
    lang = models.CharField(max_length=8, choices=LANG_CHOICES)
    text = models.CharField(max_length=500)
    why_incorrect = models.TextField(blank=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["option", "lang"], name="uniq_option_translation")
        ]

    def _revision(self):
        return self.option.revision


class RevisionMedia(_RevisionChild):
    class Role(models.TextChoices):
        STEM = "stem"
        OPTION = "option"

    revision = models.ForeignKey(QuestionRevision, on_delete=models.PROTECT, related_name="media")
    asset = models.ForeignKey(MediaAsset, on_delete=models.PROTECT)
    role = models.CharField(max_length=8, choices=Role.choices, default=Role.STEM)

    def _revision(self):
        return self.revision


class Ticket(UUIDModel):
    class Kind(models.TextChoices):
        EXAM_TICKET = "exam_ticket"
        CUSTOM_SET = "custom_set"

    code = models.CharField(max_length=32, unique=True)
    name_uz_latn = models.CharField(max_length=120)
    name_uz_cyrl = models.CharField(max_length=120)
    name_ru = models.CharField(max_length=120)
    kind = models.CharField(max_length=16, choices=Kind.choices, default=Kind.CUSTOM_SET)
    category_code = models.CharField(max_length=8, default="B")
    status = models.CharField(
        max_length=16, choices=Question.Status.choices, default=Question.Status.DRAFT
    )

    class Meta:
        ordering = ["code"]

    def __str__(self):
        return self.code


class TicketItem(models.Model):
    ticket = models.ForeignKey(Ticket, on_delete=models.CASCADE, related_name="items")
    question = models.ForeignKey(Question, on_delete=models.PROTECT)
    position = models.PositiveSmallIntegerField()

    class Meta:
        ordering = ["position"]
        constraints = [
            models.UniqueConstraint(fields=["ticket", "position"], name="uniq_ticket_position")
        ]


class SigningKey(models.Model):
    """Public half of a pack-signing key. Private keys are never stored here."""

    class Status(models.TextChoices):
        NEXT = "next"
        ACTIVE = "active"
        RETIRING = "retiring"
        REVOKED = "revoked"

    key_id = models.CharField(max_length=64, primary_key=True)
    algorithm = models.CharField(max_length=16, default="ed25519")
    public_key = models.CharField(max_length=128)  # base64
    key_certificate = models.TextField()  # base64 canonical JSON + signature
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.NEXT)
    valid_from = models.DateTimeField()
    valid_until = models.DateTimeField()
    revoked_at = models.DateTimeField(null=True, blank=True)
    revocation_reason = models.CharField(max_length=300, blank=True)

    def __str__(self):
        return self.key_id


class Channel(models.TextChoices):
    DEV = "dev"
    STAGING = "staging"
    BETA = "beta"
    PRODUCTION = "production"


class ContentPack(UUIDModel):
    class Status(models.TextChoices):
        BUILDING = "building"
        PUBLISHED = "published"
        REVOKED = "revoked"

    channel = models.CharField(max_length=16, choices=Channel.choices)
    pack_version = models.BigIntegerField()
    schema_version = models.IntegerField()
    languages = models.JSONField(default=list)
    sha256 = models.CharField(max_length=64)
    size_bytes = models.BigIntegerField()
    signing_key = models.ForeignKey(SigningKey, on_delete=models.PROTECT)
    manifest = models.TextField()  # canonical JSON bytes as text
    signature = models.CharField(max_length=128)  # base64
    minimum_app_version = models.CharField(max_length=32)
    issued_at = models.DateTimeField()
    expires_at = models.DateTimeField()
    storage_key = models.CharField(max_length=300)
    contains_synthetic = models.BooleanField()
    # Real questions that no qualified reviewer has approved (dev previews).
    contains_unreviewed = models.BooleanField(default=False)
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.BUILDING)
    revisions = models.ManyToManyField(QuestionRevision, related_name="packs")

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["channel", "pack_version"], name="uniq_channel_pack"),
            models.CheckConstraint(
                condition=~Q(channel__in=["beta", "production"]) | Q(contains_synthetic=False),
                name="no_synthetic_in_beta_production",
            ),
            models.CheckConstraint(
                condition=Q(channel="dev") | Q(contains_unreviewed=False),
                name="unreviewed_only_in_dev",
            ),
        ]

    def __str__(self):
        return f"{self.channel} #{self.pack_version}"


class PackRevocation(UUIDModel):
    channel = models.CharField(max_length=16, choices=Channel.choices)
    revoked_pack_version = models.BigIntegerField(null=True, blank=True)
    revoked_key_id = models.CharField(max_length=64, blank=True)
    reason = models.CharField(max_length=300)
    revoked_at = models.DateTimeField(auto_now_add=True)
    published_in_list_version = models.IntegerField(null=True, blank=True)


class Sign(UUIDModel):
    """Road-sign encyclopedia entry (artwork must be original or licensed)."""

    code = models.CharField(max_length=16, unique=True)
    group = models.CharField(max_length=32)
    name_uz_latn = models.CharField(max_length=200)
    name_uz_cyrl = models.CharField(max_length=200)
    name_ru = models.CharField(max_length=200)
    description_uz_latn = models.TextField()
    description_uz_cyrl = models.TextField()
    description_ru = models.TextField()
    media = models.ForeignKey(MediaAsset, on_delete=models.PROTECT)
    source = models.ForeignKey(Source, on_delete=models.PROTECT)
    sort_order = models.IntegerField(default=0)
    reviewed = models.BooleanField(
        default=False,
        help_text="An instructor compared the picture and the texts with the official annex. "
        "Without it the sign is packed for the dev channel only.",
    )

    class Meta:
        ordering = ["sort_order", "code"]

    def __str__(self):
        return self.code


class ExamConfig(UUIDModel):
    """Versioned exam-simulator parameters for ONE licence category.

    Values must come from a verified legal source (docs/LEGAL_REFERENCES.md)
    and be approved by the PO. A category without its own active config
    cannot be simulated; one category's config is never reused for another.
    """

    class Status(models.TextChoices):
        DRAFT = "draft"
        APPROVED = "approved"
        ACTIVE = "active"
        RETIRED = "retired"

    code = models.CharField(max_length=32)
    license_category = models.CharField(max_length=8)
    version = models.PositiveIntegerField()
    question_count = models.PositiveSmallIntegerField()
    time_limit_sec = models.PositiveIntegerField()
    min_correct = models.PositiveSmallIntegerField()
    max_incorrect = models.PositiveSmallIntegerField()
    unanswered_counts_as_incorrect = models.BooleanField(default=True)
    free_answer_order = models.BooleanField(default=True)
    confirm_answer = models.BooleanField(default=False)
    options_min = models.PositiveSmallIntegerField(default=2)
    options_max = models.PositiveSmallIntegerField(default=5)
    blueprint = models.JSONField(null=True, blank=True)
    legal_reference = models.CharField(max_length=300)
    effective_from = models.DateField()
    effective_until = models.DateField(null=True, blank=True)
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.DRAFT)

    class Meta:
        ordering = ["license_category", "code", "version"]
        constraints = [
            models.UniqueConstraint(fields=["code", "version"], name="uniq_exam_config_version"),
            models.UniqueConstraint(
                fields=["license_category"],
                condition=Q(status="active"),
                name="one_active_exam_config_per_category",
            ),
            models.CheckConstraint(
                condition=Q(max_incorrect=models.F("question_count") - models.F("min_correct")),
                name="exam_max_incorrect_consistent",
            ),
            models.CheckConstraint(
                condition=Q(min_correct__gte=1)
                & Q(min_correct__lte=models.F("question_count"))
                & Q(time_limit_sec__gt=0),
                name="exam_limits_sane",
            ),
        ]

    def __str__(self):
        return f"{self.code} v{self.version} ({self.license_category}, {self.status})"
