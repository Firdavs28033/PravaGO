"""Content pack builder (docs/ARCHITECTURE.md §4.3.1).

Produces three files per pack:
  <channel>/<pack_version>.sqlite         read-only content DB for the app
  <channel>/<pack_version>.manifest.json  canonical JSON manifest
  <channel>/<pack_version>.sig            base64 Ed25519 signature of the manifest
"""

import hashlib
import json
import sqlite3
import tempfile
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from pathlib import Path

from django.db import transaction
from django.db.models import Max

from ..models import (
    LANGS,
    Category,
    Channel,
    ContentPack,
    ExamConfig,
    MediaAsset,
    Question,
    Sign,
    SigningKey,
    Ticket,
    Topic,
)
from . import signing
from .text import search_key

PACK_FORMAT = "pravago-content-pack/1"
# 2: exam_configs table. 3: sources, rule document titles, search index.
SCHEMA_VERSION = 3
NON_SYNTHETIC_CHANNELS = {Channel.BETA, Channel.PRODUCTION}

SCHEMA = """
CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
CREATE TABLE categories (id TEXT PRIMARY KEY, slug TEXT NOT NULL, name_uz_latn TEXT NOT NULL,
  name_uz_cyrl TEXT NOT NULL, name_ru TEXT NOT NULL, sort_order INTEGER NOT NULL);
CREATE TABLE topics (id TEXT PRIMARY KEY, category_id TEXT NOT NULL, slug TEXT NOT NULL,
  name_uz_latn TEXT NOT NULL, name_uz_cyrl TEXT NOT NULL, name_ru TEXT NOT NULL,
  exam_weight REAL NOT NULL, sort_order INTEGER NOT NULL);
CREATE TABLE questions (revision_id TEXT PRIMARY KEY, question_id TEXT NOT NULL,
  public_code TEXT NOT NULL, topic_id TEXT NOT NULL, revision_no INTEGER NOT NULL,
  difficulty INTEGER NOT NULL, content_hash TEXT NOT NULL, synthetic INTEGER NOT NULL,
  source_id TEXT NOT NULL);
CREATE TABLE sources (id TEXT PRIMARY KEY, kind TEXT NOT NULL, name TEXT NOT NULL);
CREATE TABLE question_texts (revision_id TEXT NOT NULL, lang TEXT NOT NULL, stem TEXT NOT NULL,
  explanation TEXT NOT NULL, PRIMARY KEY (revision_id, lang));
CREATE TABLE options (id TEXT PRIMARY KEY, revision_id TEXT NOT NULL, position INTEGER NOT NULL,
  is_correct INTEGER NOT NULL);
CREATE TABLE option_texts (option_id TEXT NOT NULL, lang TEXT NOT NULL, text TEXT NOT NULL,
  why_incorrect TEXT NOT NULL, PRIMARY KEY (option_id, lang));
CREATE TABLE media (id TEXT PRIMARY KEY, storage_key TEXT NOT NULL, kind TEXT NOT NULL,
  sha256 TEXT NOT NULL, width INTEGER, height INTEGER, alt_uz_latn TEXT NOT NULL,
  alt_uz_cyrl TEXT NOT NULL, alt_ru TEXT NOT NULL, data BLOB NOT NULL);
CREATE TABLE question_media (revision_id TEXT NOT NULL, media_id TEXT NOT NULL, role TEXT NOT NULL);
CREATE TABLE rule_refs (revision_id TEXT NOT NULL, document_code TEXT NOT NULL,
  document_title TEXT NOT NULL, version_label TEXT NOT NULL, clause_ref TEXT NOT NULL);
CREATE VIRTUAL TABLE search USING fts5(kind UNINDEXED, ref UNINDEXED, title, body,
  detail=column, tokenize='ascii');
CREATE TABLE tickets (id TEXT PRIMARY KEY, code TEXT NOT NULL, name_uz_latn TEXT NOT NULL,
  name_uz_cyrl TEXT NOT NULL, name_ru TEXT NOT NULL, kind TEXT NOT NULL,
  category_code TEXT NOT NULL);
CREATE TABLE ticket_items (ticket_id TEXT NOT NULL, revision_id TEXT NOT NULL,
  position INTEGER NOT NULL, PRIMARY KEY (ticket_id, position));
CREATE TABLE signs (code TEXT PRIMARY KEY, sign_group TEXT NOT NULL, name_uz_latn TEXT NOT NULL,
  name_uz_cyrl TEXT NOT NULL, name_ru TEXT NOT NULL, description_uz_latn TEXT NOT NULL,
  description_uz_cyrl TEXT NOT NULL, description_ru TEXT NOT NULL, media_id TEXT NOT NULL,
  synthetic INTEGER NOT NULL, sort_order INTEGER NOT NULL);
CREATE TABLE exam_configs (code TEXT NOT NULL, version INTEGER NOT NULL,
  license_category TEXT NOT NULL UNIQUE, question_count INTEGER NOT NULL,
  time_limit_sec INTEGER NOT NULL, min_correct INTEGER NOT NULL, max_incorrect INTEGER NOT NULL,
  unanswered_counts_as_incorrect INTEGER NOT NULL, free_answer_order INTEGER NOT NULL,
  confirm_answer INTEGER NOT NULL, blueprint TEXT, legal_reference TEXT NOT NULL,
  PRIMARY KEY (code, version));
CREATE INDEX idx_questions_topic ON questions(topic_id);
CREATE INDEX idx_options_revision ON options(revision_id);
"""


class PackBuildRefused(Exception):
    pass


@dataclass(frozen=True)
class BuiltPack:
    pack: ContentPack
    sqlite_path: Path
    manifest_path: Path
    signature_path: Path


def _index(con, kind: str, ref, titles: list[str], bodies: list[str]) -> None:
    con.execute(
        "INSERT INTO search VALUES (?,?,?,?)",
        (kind, str(ref), search_key(" ".join(titles)), search_key(" ".join(bodies))),
    )


def _write_sqlite(path: Path, questions, signs, *, media_root: Path) -> None:
    con = sqlite3.connect(path)
    try:
        con.executescript(SCHEMA)
        # The app opens the pack with Drift, which treats user_version as the
        # schema version; setting it means the read-only pack is never migrated.
        con.execute(f"PRAGMA user_version = {SCHEMA_VERSION}")
        con.execute("INSERT INTO meta VALUES ('schema_version', ?)", (str(SCHEMA_VERSION),))
        for c in Category.objects.all():
            con.execute(
                "INSERT INTO categories VALUES (?,?,?,?,?,?)",
                (str(c.id), c.slug, c.name_uz_latn, c.name_uz_cyrl, c.name_ru, c.sort_order),
            )
        for t in Topic.objects.all():
            con.execute(
                "INSERT INTO topics VALUES (?,?,?,?,?,?,?,?)",
                (
                    str(t.id), str(t.category_id), t.slug, t.name_uz_latn, t.name_uz_cyrl,
                    t.name_ru, float(t.exam_weight), t.sort_order,
                ),
            )  # fmt: skip
        media_ids = set()
        included_questions = set()
        for q in questions:
            rev = q.current_published_revision
            included_questions.add(q.id)
            con.execute(
                "INSERT INTO questions VALUES (?,?,?,?,?,?,?,?,?)",
                (
                    str(rev.id), str(q.id), q.public_code, str(q.topic_id), rev.revision_no,
                    rev.difficulty, rev.content_hash, int(q.is_synthetic), str(q.source_id),
                ),
            )  # fmt: skip
            for t in rev.translations.all():
                con.execute(
                    "INSERT INTO question_texts VALUES (?,?,?,?)",
                    (str(rev.id), t.lang, t.stem, t.explanation),
                )
            for o in rev.options.all():
                con.execute(
                    "INSERT INTO options VALUES (?,?,?,?)",
                    (str(o.id), str(rev.id), o.position, int(o.is_correct)),
                )
                for ot in o.translations.all():
                    con.execute(
                        "INSERT INTO option_texts VALUES (?,?,?,?)",
                        (str(o.id), ot.lang, ot.text, ot.why_incorrect),
                    )
            texts = list(rev.translations.all())
            _index(
                con,
                "question",
                rev.id,
                [t.stem for t in texts],
                [ot.text for o in rev.options.all() for ot in o.translations.all()]
                + [t.explanation for t in texts],
            )
            for m in rev.media.all():
                media_ids.add(m.asset_id)
                con.execute(
                    "INSERT INTO question_media VALUES (?,?,?)",
                    (str(rev.id), str(m.asset_id), m.role),
                )
            for cl in rev.rule_clauses.select_related("document_version__document").distinct():
                con.execute(
                    "INSERT INTO rule_refs VALUES (?,?,?,?,?)",
                    (
                        str(rev.id),
                        cl.document_version.document.code,
                        cl.document_version.document.title,
                        cl.document_version.version_label,
                        cl.clause_ref,
                    ),
                )
        for sg in signs:
            media_ids.add(sg.media_id)
            con.execute(
                "INSERT INTO signs VALUES (?,?,?,?,?,?,?,?,?,?,?)",
                (
                    sg.code, sg.group, sg.name_uz_latn, sg.name_uz_cyrl, sg.name_ru,
                    sg.description_uz_latn, sg.description_uz_cyrl, sg.description_ru,
                    str(sg.media_id), int(sg.source.kind == "synthetic"), sg.sort_order,
                ),
            )  # fmt: skip
            _index(
                con,
                "sign",
                sg.code,
                [sg.code, sg.name_uz_latn, sg.name_uz_cyrl, sg.name_ru],
                [sg.description_uz_latn, sg.description_uz_cyrl, sg.description_ru],
            )
        for s in {q.source_id: q.source for q in questions}.values():
            con.execute("INSERT INTO sources VALUES (?,?,?)", (str(s.id), s.kind, s.name))
        for a in MediaAsset.objects.filter(id__in=media_ids):
            root = Path(media_root).resolve()
            path = (root / a.storage_key).resolve()
            if not path.is_relative_to(root):
                raise PackBuildRefused(f"Media path escapes the media root: {a.storage_key}")
            data = path.read_bytes()
            if hashlib.sha256(data).hexdigest() != a.sha256:
                raise PackBuildRefused(f"Media checksum mismatch: {a.storage_key}")
            con.execute(
                "INSERT INTO media VALUES (?,?,?,?,?,?,?,?,?,?)",
                (
                    str(a.id), a.storage_key, a.kind, a.sha256, a.width, a.height,
                    a.alt_text_uz_latn, a.alt_text_uz_cyrl, a.alt_text_ru, data,
                ),
            )  # fmt: skip
        for ec in ExamConfig.objects.filter(status=ExamConfig.Status.ACTIVE):
            con.execute(
                "INSERT INTO exam_configs VALUES (?,?,?,?,?,?,?,?,?,?,?,?)",
                (
                    ec.code, ec.version, ec.license_category, ec.question_count,
                    ec.time_limit_sec, ec.min_correct, ec.max_incorrect,
                    int(ec.unanswered_counts_as_incorrect), int(ec.free_answer_order),
                    int(ec.confirm_answer),
                    None if ec.blueprint is None else json.dumps(ec.blueprint),
                    ec.legal_reference,
                ),
            )  # fmt: skip
        for tk in Ticket.objects.filter(status=Question.Status.PUBLISHED).prefetch_related(
            "items__question"
        ):
            items = list(tk.items.all())
            if not items or any(i.question_id not in included_questions for i in items):
                continue
            con.execute(
                "INSERT INTO tickets VALUES (?,?,?,?,?,?,?)",
                (
                    str(tk.id), tk.code, tk.name_uz_latn, tk.name_uz_cyrl, tk.name_ru,
                    tk.kind, tk.category_code,
                ),
            )  # fmt: skip
            for i in items:
                con.execute(
                    "INSERT INTO ticket_items VALUES (?,?,?)",
                    (str(tk.id), str(i.question.current_published_revision_id), i.position),
                )
        con.commit()
        con.execute("VACUUM")
    finally:
        con.close()


@transaction.atomic
def build_pack(
    *,
    channel: str,
    pack_version: int,
    signing_key_id: str,
    signing_private_key,
    out_dir: Path,
    media_root: Path,
    minimum_app_version: str = "0.1.0",
    expires_in: timedelta = timedelta(days=90),
    now: datetime | None = None,
    base_url: str = "",
) -> BuiltPack:
    now = now or datetime.now(UTC)
    if channel not in Channel.values:
        raise PackBuildRefused(f"Unknown channel {channel!r}")

    latest = ContentPack.objects.filter(channel=channel).aggregate(v=Max("pack_version"))["v"]
    if latest is not None and pack_version <= latest:
        raise PackBuildRefused(
            f"pack_version {pack_version} must be greater than {latest} (rollback protection)"
        )

    key = SigningKey.objects.filter(key_id=signing_key_id).first()
    if key is None or key.status not in (SigningKey.Status.ACTIVE, SigningKey.Status.NEXT):
        raise PackBuildRefused(f"Signing key {signing_key_id!r} is not usable")
    if not key.valid_from <= now <= key.valid_until:
        raise PackBuildRefused(f"Signing key {signing_key_id!r} is outside its validity window")
    if signing.public_b64(signing_private_key) != key.public_key:
        raise PackBuildRefused("Private key does not match the registered public key")

    questions = list(
        Question.objects.filter(
            status=Question.Status.PUBLISHED, current_published_revision__isnull=False
        )
        .select_related("source", "current_published_revision")
        .prefetch_related(
            "current_published_revision__translations",
            "current_published_revision__options__translations",
            "current_published_revision__media",
        )
    )
    if not questions:
        raise PackBuildRefused("No published questions")
    signs = list(Sign.objects.select_related("source"))
    contains_synthetic = any(q.is_synthetic for q in questions) or any(
        s.source.kind == "synthetic" for s in signs
    )
    if contains_synthetic and channel in NON_SYNTHETIC_CHANNELS:
        raise PackBuildRefused(f"Synthetic content cannot be packed for the {channel} channel")

    target = Path(out_dir) / channel
    target.mkdir(parents=True, exist_ok=True)
    final = target / f"{pack_version}.sqlite"
    with tempfile.NamedTemporaryFile(dir=target, suffix=".tmp", delete=False) as tmp:
        tmp_path = Path(tmp.name)
    try:
        tmp_path.unlink()
        _write_sqlite(tmp_path, questions, signs, media_root=media_root)
        data = tmp_path.read_bytes()
        tmp_path.replace(final)
    finally:
        tmp_path.unlink(missing_ok=True)

    manifest = {
        "format": PACK_FORMAT,
        "channel": channel,
        "pack_version": pack_version,
        "schema_version": SCHEMA_VERSION,
        "kb_version": 0,
        "languages": list(LANGS),
        "sha256": hashlib.sha256(data).hexdigest(),
        "size_bytes": len(data),
        "url": f"{base_url}{channel}/{pack_version}.sqlite",
        "minimum_app_version": minimum_app_version,
        "issued_at": signing.iso(now),
        "expires_at": signing.iso(now + expires_in),
        "contains_synthetic": contains_synthetic,
        "signing_key_id": key.key_id,
        "key_certificate": key.key_certificate,
    }
    manifest_bytes = signing.canonical_json(manifest)
    signature = signing.sign(signing_private_key, manifest_bytes)
    manifest_path = target / f"{pack_version}.manifest.json"
    signature_path = target / f"{pack_version}.sig"
    manifest_path.write_bytes(manifest_bytes)
    signature_path.write_text(signature)

    pack = ContentPack.objects.create(
        channel=channel,
        pack_version=pack_version,
        schema_version=SCHEMA_VERSION,
        languages=list(LANGS),
        sha256=manifest["sha256"],
        size_bytes=len(data),
        signing_key=key,
        manifest=manifest_bytes.decode(),
        signature=signature,
        minimum_app_version=minimum_app_version,
        issued_at=now,
        expires_at=now + expires_in,
        storage_key=f"packs/{channel}/{pack_version}.sqlite",
        contains_synthetic=contains_synthetic,
        status=ContentPack.Status.PUBLISHED,
    )
    pack.revisions.set([q.current_published_revision for q in questions])
    return BuiltPack(pack, final, manifest_path, signature_path)
