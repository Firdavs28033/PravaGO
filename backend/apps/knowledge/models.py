"""Verified knowledge base (docs/DATABASE_SCHEMA.md §2, ARCHITECTURE §7).

Rule documents and clauses are editorial content (``apps.content``). This app
holds the searchable form: numbered knowledge-base builds and their chunks.
A build is made only from documents whose version is ``active``.
"""

import uuid

from django.contrib.postgres.indexes import GinIndex
from django.contrib.postgres.search import SearchVectorField
from django.db import models
from django.db.models import Q
from pgvector.django import HnswIndex, VectorField

from apps.content.models import LANG_CHOICES, RuleClause

EMBEDDING_DIM = 384


class KnowledgeBase(models.Model):
    """One immutable build. ``version`` is part of every AI cache key, so
    activating a new build makes all older AI answers unreachable."""

    class Status(models.TextChoices):
        ACTIVE = "active"
        RETIRED = "retired"

    version = models.PositiveIntegerField(primary_key=True)
    status = models.CharField(max_length=16, choices=Status.choices)
    embedder = models.CharField(max_length=64)
    # SHA-256 over the clauses and the embedder: an unchanged corpus is not rebuilt.
    fingerprint = models.CharField(max_length=64)
    contains_synthetic = models.BooleanField()
    chunk_count = models.PositiveIntegerField(default=0)
    documents = models.JSONField(default=list)  # ["YHQ 172/2022 …"], informational
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "knowledge_base"
        constraints = [
            models.UniqueConstraint(
                fields=["status"], condition=Q(status="active"), name="one_active_knowledge_base"
            )
        ]

    def __str__(self):
        return f"kb {self.version} ({self.status})"


class KnowledgeChunk(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    kb = models.ForeignKey(KnowledgeBase, on_delete=models.CASCADE, related_name="chunks")
    clause = models.ForeignKey(RuleClause, on_delete=models.PROTECT, related_name="+")
    lang = models.CharField(max_length=8, choices=LANG_CHOICES)
    position = models.PositiveSmallIntegerField(default=0)
    text = models.TextField()
    # Script- and apostrophe-insensitive form used for matching (services.text).
    search_text = models.TextField()
    tsv = SearchVectorField()
    embedding = VectorField(dimensions=EMBEDDING_DIM)

    class Meta:
        db_table = "knowledge_chunk"
        constraints = [
            models.UniqueConstraint(fields=["kb", "clause", "position"], name="uniq_chunk_position")
        ]
        indexes = [
            models.Index(fields=["kb", "lang"], name="chunk_kb_lang"),
            GinIndex(fields=["tsv"], name="chunk_tsv"),
            HnswIndex(
                name="chunk_embedding_hnsw",
                fields=["embedding"],
                m=16,
                ef_construction=64,
                opclasses=["vector_cosine_ops"],
            ),
        ]
