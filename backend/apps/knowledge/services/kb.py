"""Knowledge-base builds and retrieval (public API of this app)."""

from __future__ import annotations

import hashlib
import math
import re
from dataclasses import dataclass

from django.conf import settings
from django.contrib.postgres.search import SearchQuery, SearchVector
from django.db import transaction
from django.db.models import F, Max
from pgvector.django import CosineDistance

from apps.audit import services as audit
from apps.content.models import QuestionRevision, RuleClause, RuleDocumentVersion
from apps.content.services.text import SYNTHETIC_MARKER

from ..models import KnowledgeBase, KnowledgeChunk
from . import text as T
from .embeddings import get_embedder

MAX_CHUNK = 1200
_CANDIDATES = 20


class KnowledgeBaseError(Exception):
    pass


@dataclass(frozen=True)
class Evidence:
    chunk_id: str
    clause_id: str
    document: str
    version_label: str
    clause: str
    lang: str
    text: str
    # Share of the query's (rarity-weighted) content words found in the
    # chunk, 0..1; 1.0 for a clause an editor linked to the question.
    confidence: float
    score: float


def split_text(text: str, limit: int = MAX_CHUNK) -> list[str]:
    """Split at paragraph, then sentence borders; never drops characters
    other than whitespace at the borders."""
    parts, buf = [], ""
    for piece in re.split(r"(?<=[.;!?])\s+|\n+", text.strip()):
        while len(piece) > limit:  # one very long sentence
            cut = piece.rfind(" ", 0, limit)
            cut = cut if cut > 0 else limit
            if buf:
                parts.append(buf)
                buf = ""
            parts.append(piece[:cut])
            piece = piece[cut:].strip()
        if buf and len(buf) + 1 + len(piece) > limit:
            parts.append(buf)
            buf = piece
        else:
            buf = f"{buf} {piece}".strip()
    if buf:
        parts.append(buf)
    return parts


def active() -> KnowledgeBase | None:
    kb = KnowledgeBase.objects.filter(status=KnowledgeBase.Status.ACTIVE).first()
    if kb is not None and kb.contains_synthetic and not settings.ALLOW_SYNTHETIC_CONTENT:
        return None  # development data must never answer real learners
    return kb


@transaction.atomic
def build(*, actor=None) -> tuple[KnowledgeBase, bool]:
    """Index every clause of every active document version and activate the
    build. Returns ``(kb, created)``; an unchanged corpus keeps the current
    version, so reviewed and paid-for AI answers stay cached."""
    # Serialize concurrent builds.
    list(KnowledgeBase.objects.select_for_update().order_by("version"))
    clauses = list(
        RuleClause.objects.filter(document_version__status=RuleDocumentVersion.Status.ACTIVE)
        .select_related("document_version__document")
        .order_by("document_version__document__code", "clause_ref", "lang")
    )
    if not clauses:
        raise KnowledgeBaseError("No active rule document: import and activate one first.")
    synthetic = any(SYNTHETIC_MARKER in c.text for c in clauses) or any(
        c.document_version.document.code.startswith("SYN") for c in clauses
    )
    if synthetic and not settings.ALLOW_SYNTHETIC_CONTENT:
        raise KnowledgeBaseError("Synthetic rules may not be indexed in this environment.")
    embedder = get_embedder()
    h = hashlib.sha256(embedder.id.encode())
    for c in clauses:
        h.update(f"\0{c.pk}\0{c.text}".encode())
    fingerprint = h.hexdigest()
    current = KnowledgeBase.objects.filter(status=KnowledgeBase.Status.ACTIVE).first()
    if current is not None and current.fingerprint == fingerprint:
        return current, False

    last = KnowledgeBase.objects.aggregate(v=Max("version"))["v"] or 0
    KnowledgeBase.objects.filter(status=KnowledgeBase.Status.ACTIVE).update(
        status=KnowledgeBase.Status.RETIRED
    )
    kb = KnowledgeBase.objects.create(
        version=last + 1,
        status=KnowledgeBase.Status.ACTIVE,
        embedder=embedder.id,
        fingerprint=fingerprint,
        contains_synthetic=synthetic,
        documents=sorted({str(c.document_version) for c in clauses}),
    )
    chunks = [
        KnowledgeChunk(
            kb=kb,
            clause=c,
            lang=c.lang,
            position=i,
            text=part,
            search_text=T.search_form(part, c.lang),
            embedding=embedder.embed(part, c.lang),
        )
        for c in clauses
        for i, part in enumerate(split_text(c.text))
    ]
    KnowledgeChunk.objects.bulk_create(chunks, batch_size=500)
    KnowledgeChunk.objects.filter(kb=kb).update(tsv=SearchVector("search_text", config="simple"))
    # Retired chunks are never searched; answers keep their own citations.
    KnowledgeChunk.objects.exclude(kb=kb).delete()
    kb.chunk_count = len(chunks)
    kb.save(update_fields=["chunk_count"])
    audit.record(
        "knowledge.kb_activated",
        actor=actor,
        target_type="knowledge_base",
        target_id=kb.version,
        chunks=len(chunks),
    )
    return kb, True


def _evidence(chunk: KnowledgeChunk, *, confidence: float, score: float) -> Evidence:
    v = chunk.clause.document_version
    return Evidence(
        chunk_id=str(chunk.pk),
        clause_id=str(chunk.clause_id),
        document=v.document.code,
        version_label=v.version_label,
        clause=chunk.clause.clause_ref,
        lang=chunk.lang,
        text=chunk.text,
        confidence=round(confidence, 4),
        score=round(score, 4),
    )


def search(kb: KnowledgeBase, query: str, lang: str, *, limit: int = 5) -> list[Evidence]:
    """Hybrid search: full-text and vector candidates, one ranking."""
    stems = T.query_stems(query, lang)
    if not stems:
        return []
    base = KnowledgeChunk.objects.filter(kb=kb, lang=lang).select_related(
        "clause__document_version__document"
    )
    total = base.count()
    if total == 0:
        return []
    # Stems contain only letters and digits, so the raw tsquery is safe.
    weights = {}
    for s in stems:
        df = base.filter(tsv=SearchQuery(f"{s}:*", search_type="raw", config="simple")).count()
        weights[s] = math.log(1 + total / (1 + df))
    total_weight = sum(weights.values())

    vector = get_embedder().embed(query, lang)
    ranked = base.annotate(distance=CosineDistance("embedding", vector))
    any_stem = SearchQuery(" | ".join(f"{s}:*" for s in stems), search_type="raw", config="simple")
    pool = {c.pk: c for c in ranked.order_by("distance")[:_CANDIDATES]}
    pool |= {c.pk: c for c in ranked.filter(tsv=any_stem).order_by("distance")[:_CANDIDATES]}

    hits = []
    for c in pool.values():
        ws = T.words(c.search_text)
        found = sum(w for s, w in weights.items() if any(x.startswith(s) for x in ws))
        coverage = found / total_weight
        if coverage == 0:
            continue
        hits.append((0.7 * coverage + 0.3 * max(0.0, 1 - c.distance), coverage, c))
    hits.sort(key=lambda h: (-h[0], h[2].clause.clause_ref, h[2].position))
    return [_evidence(c, confidence=cov, score=score) for score, cov, c in hits[:limit]]


def linked_evidence(
    kb: KnowledgeBase, revision: QuestionRevision, lang: str, *, limit: int = 5
) -> list[Evidence]:
    """Chunks of the clauses an editor linked to the question. A link to a
    superseded version is followed to the clause with the same number in the
    version in force."""
    refs = set(revision.rule_clauses.values_list("document_version__document_id", "clause_ref"))
    if not refs:
        return []
    chunks = (
        KnowledgeChunk.objects.filter(
            kb=kb,
            lang=lang,
            clause__clause_ref__in={r for _, r in refs},
            clause__document_version__document_id__in={d for d, _ in refs},
        )
        .annotate(doc=F("clause__document_version__document_id"))
        .select_related("clause__document_version__document")
        .order_by("clause__clause_ref", "position")
    )
    out = [c for c in chunks if (c.doc, c.clause.clause_ref) in refs]
    return [_evidence(c, confidence=1.0, score=1.0) for c in out[:limit]]
