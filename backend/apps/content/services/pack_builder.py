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
from dataclasses import dataclass, field
from datetime import UTC, date, datetime, timedelta
from pathlib import Path

from django.db import transaction
from django.db.models import Max, Prefetch, Q
from django.utils import timezone

from ..models import (
    LANGS,
    Category,
    Channel,
    ContentPack,
    ExamConfig,
    MediaAsset,
    Question,
    QuestionRevision,
    Sign,
    SigningKey,
    Ticket,
    Topic,
)
from . import signing
from .animations import Animations, load_animations
from .text import search_key

PACK_FORMAT = "pravago-content-pack/1"
# 2: exam_configs table. 3: sources, rule document titles, search index.
# 4: questions.review. 5: animations.
SCHEMA_VERSION = 5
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
  source_id TEXT NOT NULL, review TEXT NOT NULL);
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
CREATE TABLE animations (revision_id TEXT PRIMARY KEY, scene TEXT NOT NULL,
  note_uz_latn TEXT NOT NULL, note_uz_cyrl TEXT NOT NULL, note_ru TEXT NOT NULL);
CREATE TABLE animation_sprites (name TEXT PRIMARY KEY, data BLOB NOT NULL);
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
    animated: list[str] = field(default_factory=list)
    # Animations left out because the question or its answer is no longer the same.
    animations_outdated: list[str] = field(default_factory=list)


def answer_key(rev: QuestionRevision) -> str:
    """Identifies what an animation explains: the question text and its right answer."""
    stem = next(t.stem for t in rev.translations.all() if t.lang == "uz_latn")
    right = next(
        ot.text
        for o in rev.options.all()
        if o.is_correct
        for ot in o.translations.all()
        if ot.lang == "uz_latn"
    )
    return hashlib.sha256(f"{stem}\n{right}".encode()).hexdigest()


def review_level(question: Question, rev: QuestionRevision) -> str:
    """Who checked the question; the app shows it to the learner."""
    if question.is_synthetic:
        return "none"
    if rev.reviewer_id is not None:
        return "instructor"
    if rev.rules_check == QuestionRevision.RulesCheck.CONFIRMED:
        return "rules_text"
    return "none"


def _with_content(prefix: str = "") -> list[str]:
    return [f"{prefix}translations", f"{prefix}options__translations", f"{prefix}media"]


def _published_items() -> list[tuple[Question, QuestionRevision]]:
    questions = (
        Question.objects.filter(
            status=Question.Status.PUBLISHED, current_published_revision__isnull=False
        )
        .select_related("source", "current_published_revision")
        .prefetch_related(*_with_content("current_published_revision__"))
    )
    return [(q, q.current_published_revision) for q in questions]


def _preview_items(on: date) -> list[tuple[Question, QuestionRevision]]:
    """Newest revision of every real question that agrees with the rules text.

    Unreviewed translations and missing picture descriptions are allowed here;
    a missing text, a broken answer key or a missing licence is not.
    """
    revisions = QuestionRevision.objects.order_by("-revision_no").prefetch_related(
        "translations", "options__translations", "media__asset__license"
    )
    items = []
    problems = []
    for q in (
        Question.objects.exclude(source__kind="synthetic")
        .exclude(status=Question.Status.ARCHIVED)
        .select_related("source__license")
        .prefetch_related(Prefetch("revisions", queryset=revisions))
    ):
        rev = next(iter(q.revisions.all()), None)
        if rev is None or rev.rules_check != QuestionRevision.RulesCheck.CONFIRMED:
            continue
        options = list(rev.options.all())
        texts = list(rev.translations.all())
        option_texts = [ot for o in options for ot in o.translations.all()]
        complete = (
            {t.lang for t in texts if t.stem.strip() and t.explanation.strip()} == set(LANGS)
            and 2 <= len(options) <= 5
            and sum(o.is_correct for o in options) == 1
            and sum(bool(ot.text.strip()) for ot in option_texts) == len(options) * len(LANGS)
        )
        licences = [q.source.license, *(m.asset.license for m in rev.media.all())]
        if not complete:
            problems.append(f"{q.public_code}: incomplete")
        elif not all(lic.allows_commercial_use and lic.is_valid_on(on) for lic in licences):
            problems.append(f"{q.public_code}: licence")
        else:
            items.append((q, rev))
    if problems:
        raise PackBuildRefused(
            f"{len(problems)} questions cannot be previewed: " + ", ".join(problems[:20])
        )
    return items


def _write_animations(path: Path, animations: Animations, items) -> tuple[list[str], list[str]]:
    """Add the animations of the packed questions; return (added, outdated) codes."""
    added, outdated = [], []
    con = sqlite3.connect(path)
    try:
        for q, rev in items:
            a = animations.by_code.get(q.public_code)
            if a is None:
                continue
            if a.answer_key != answer_key(rev):
                outdated.append(q.public_code)
                continue
            con.execute(
                "INSERT INTO animations VALUES (?,?,?,?,?)",
                (str(rev.id), a.scene, *(a.note[lang] for lang in LANGS)),
            )
            added.append(q.public_code)
        if added:
            con.executemany(
                "INSERT INTO animation_sprites VALUES (?,?)", sorted(animations.sprites.items())
            )
        con.commit()
    finally:
        con.close()
    return sorted(added), sorted(outdated)


def _index(con, kind: str, ref, titles: list[str], bodies: list[str]) -> None:
    con.execute(
        "INSERT INTO search VALUES (?,?,?,?)",
        (kind, str(ref), search_key(" ".join(titles)), search_key(" ".join(bodies))),
    )


def _write_sqlite(path: Path, items, signs, *, media_root: Path, tickets) -> None:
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
        revision_ids = {q.id: rev.id for q, rev in items}
        for q, rev in items:
            con.execute(
                "INSERT INTO questions VALUES (?,?,?,?,?,?,?,?,?,?)",
                (
                    str(rev.id), str(q.id), q.public_code, str(q.topic_id), rev.revision_no,
                    rev.difficulty, rev.content_hash, int(q.is_synthetic), str(q.source_id),
                    review_level(q, rev),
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
        for s in {q.source_id: q.source for q, _ in items}.values():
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
        for tk in tickets.prefetch_related("items"):
            ticket_items = list(tk.items.all())
            if not ticket_items or any(i.question_id not in revision_ids for i in ticket_items):
                continue
            con.execute(
                "INSERT INTO tickets VALUES (?,?,?,?,?,?,?)",
                (
                    str(tk.id), tk.code, tk.name_uz_latn, tk.name_uz_cyrl, tk.name_ru,
                    tk.kind, tk.category_code,
                ),
            )  # fmt: skip
            for i in ticket_items:
                con.execute(
                    "INSERT INTO ticket_items VALUES (?,?,?)",
                    (str(tk.id), str(revision_ids[i.question_id]), i.position),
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
    preview: bool = False,
    animations_file: Path | None = None,
) -> BuiltPack:
    """Build and sign a pack of the published questions.

    With `preview`, build one of real questions that nobody qualified has
    reviewed yet, so the PO can look at them in the dev app. Only the dev
    channel may carry it, and the manifest says `contains_unreviewed`.

    `animations_file` adds animated explanations (docs/QUESTION_ANIMATIONS.md).
    They have no review workflow yet, so a pack with animations counts as
    unreviewed too, whatever its questions are.
    """
    now = now or datetime.now(UTC)
    if preview and channel != Channel.DEV:
        raise PackBuildRefused("Unreviewed questions can only be packed for the dev channel")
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

    signs = Sign.objects.select_related("source")
    tickets = Ticket.objects.all()
    if preview:
        items = _preview_items(timezone.localdate(now))
        signs = signs.exclude(source__kind="synthetic")
        tickets = tickets.exclude(status=Question.Status.ARCHIVED)
    else:
        items = _published_items()
        tickets = tickets.filter(status=Question.Status.PUBLISHED)
    if channel != Channel.DEV:
        signs = signs.filter(Q(reviewed=True) | Q(source__kind="synthetic"))
    signs = list(signs)
    if not items:
        raise PackBuildRefused("No published questions" if not preview else "Nothing to preview")
    contains_synthetic = any(q.is_synthetic for q, _ in items) or any(
        s.source.kind == "synthetic" for s in signs
    )
    contains_unreviewed = any(
        not q.is_synthetic and review_level(q, rev) != "instructor" for q, rev in items
    ) or any(not s.reviewed and s.source.kind != "synthetic" for s in signs)
    animations = None if animations_file is None else load_animations(animations_file)
    if animations is not None:
        if channel != Channel.DEV:
            raise PackBuildRefused("Unreviewed animations can only be packed for the dev channel")
        contains_unreviewed = True
    if contains_synthetic and channel in NON_SYNTHETIC_CHANNELS:
        raise PackBuildRefused(f"Synthetic content cannot be packed for the {channel} channel")

    target = Path(out_dir) / channel
    target.mkdir(parents=True, exist_ok=True)
    final = target / f"{pack_version}.sqlite"
    with tempfile.NamedTemporaryFile(dir=target, suffix=".tmp", delete=False) as tmp:
        tmp_path = Path(tmp.name)
    try:
        tmp_path.unlink()
        _write_sqlite(tmp_path, items, signs, media_root=media_root, tickets=tickets)
        animated, outdated = (
            ([], []) if animations is None else _write_animations(tmp_path, animations, items)
        )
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
        "contains_unreviewed": contains_unreviewed,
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
        contains_unreviewed=contains_unreviewed,
        status=ContentPack.Status.PUBLISHED,
    )
    pack.revisions.set([rev for _, rev in items])
    return BuiltPack(pack, final, manifest_path, signature_path, animated, outdated)
