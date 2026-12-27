# PravaGO — System Architecture

Status: **Phase 0, v0.2** (2026-12-11). Approved by the PO (D-01) with corrections, which are applied in this version.

## 1. Principles

1. **Modular monolith first.** One Django project with strongly separated apps; no microservices until a measured need exists.
2. **Offline-first mobile.** The device is the primary runtime for learning; the server is the source of truth for content, accounts, entitlements and AI.
3. **Clean Architecture + SOLID.** Domain logic does not depend on frameworks; I/O lives at the edges behind interfaces.
4. **Security by default.** Server-side authorization for everything that matters (entitlements, AI quota, purchases, leaderboards).
5. **Explainability.** Adaptive learning is a deterministic, testable rules engine, not a black box.
6. **Boring technology.** PostgreSQL does storage, search, and vectors (pgvector) before we add anything else.

## 2. System context (C4 level 1)

```mermaid
flowchart LR
  L[Learner mobile app<br/>Flutter Android/iOS] -->|HTTPS /api/v1| API
  S[School dashboard<br/>Flutter Web - Phase 9] -->|HTTPS /api/v1| API
  E[Content editors] -->|HTTPS /admin| API
  API[PravaGO backend<br/>Django + DRF] --> PG[(PostgreSQL + pgvector)]
  API --> R[(Redis)]
  API --> OBJ[(Object storage<br/>S3-compatible)]
  W[Celery workers] --> PG
  W --> R
  W --> LLM[LLM provider(s)]
  API --> FCM[Firebase Cloud Messaging]
  API --> TG[Telegram login (OIDC)]
  API --> STORES[Google Play / App Store<br/>purchase verification]
  L --> CDN[CDN: content packs + media]
  CDN --> OBJ
  API --> SEN[Sentry]
  L --> SEN
```

## 3. Repository layout (monorepo)

```
PravaGO/
├── CLAUDE.md, README.md
├── docs/                    # this documentation
├── mobile/                  # Flutter app (Android, iOS)
├── backend/                 # Django modular monolith
├── admin_web/               # Flutter Web school dashboard (Phase 9, deferred — D-10)
├── content/
│   └── fixtures/synthetic/  # clearly labelled synthetic dev data only
├── infra/                   # docker-compose, Dockerfiles, nginx
└── .github/workflows/       # CI/CD
```

## 4. Mobile architecture (Flutter)

### 4.1 Stack
Flutter (stable), Dart 3, **Riverpod** (state + DI), **GoRouter**, **Dio**, **Drift** (SQLite), **Freezed** + `json_serializable`, **flutter_secure_storage**, `flutter_localizations` + ARB files, `sentry_flutter`, `firebase_messaging`.

### 4.2 Feature-first Clean Architecture

```
mobile/lib/
├── app/                 # bootstrap, router, theme, l10n wiring, env config
├── core/                # cross-cutting: network (Dio client, interceptors), db (Drift), errors (Failure types),
│                        # result type, logging, analytics, secure storage, design system widgets
└── features/
    └── <feature>/       # e.g. practice, exam, review, plan, signs, ai_tutor, auth, profile, paywall
        ├── domain/      # entities (Freezed), repository interfaces, use cases — pure Dart
        ├── data/        # DTOs, remote (Dio) + local (Drift DAO) data sources, repository impls
        └── presentation/# Riverpod notifiers/providers, screens, widgets
```

Rules (enforced by `import_lint`/custom lint in Phase 1):
- `domain` imports nothing from `data`, `presentation`, Flutter or packages other than Freezed annotations.
- Features communicate only via `domain` interfaces or app-level providers, never by importing another feature's `data` layer.
- Errors cross layers as typed `Failure` values (`Result<T, Failure>`), not raw exceptions.

### 4.3 Offline data and sync

#### 4.3.1 Signed content packs (correction 4)
The content DB on the device is a read-only SQLite **content pack** built by the backend and served via CDN. Each pack has a **manifest** (canonical JSON, keys sorted, UTF-8, no insignificant whitespace):

```json
{
  "format": "pravago-content-pack/1",
  "channel": "production",
  "pack_version": 42,
  "schema_version": 3,
  "kb_version": 7,
  "languages": ["uz_latn", "uz_cyrl", "ru"],
  "sha256": "<hex of the SQLite file>",
  "size_bytes": 18234567,
  "url": "https://cdn.<domain>/packs/production/42.sqlite",
  "minimum_app_version": "1.2.0",
  "issued_at": "2027-03-01T10:00:00Z",
  "expires_at": "2027-06-01T10:00:00Z",
  "contains_synthetic": false,
  "signing_key_id": "cpk-2027-01",
  "key_certificate": "<root-signed certificate for cpk-2027-01>"
}
```
The detached `signature` (Ed25519 by `signing_key_id`) covers the canonical manifest bytes; the manifest's `sha256` covers the file. The device accepts a pack only if **all** of the following hold:
1. `key_certificate` verifies against a **root public key embedded in the app**, is within its validity window, and `signing_key_id` is not in the revocation list.
2. `signature` verifies over the manifest; the downloaded file's SHA-256 equals `sha256`.
3. `channel` matches the build flavour; `contains_synthetic` is false for `beta`/`production` builds.
4. `schema_version` is supported by this app; app version ≥ `minimum_app_version` (otherwise the app keeps the current pack and asks the user to update).
5. **Rollback protection:** `pack_version` > the highest version previously accepted (stored in secure storage, not in the replaceable DB).

The new pack is written to a temporary file, verified, then swapped in atomically; the previous pack is kept until the swap succeeds.

**Bundled starter pack (first launch offline).** The APK/IPA ships an approved, signed starter pack (text content for all topics, B and A1 sets, signs, exam configs; ≤ 8 MB) in assets. On first launch it is verified exactly like a downloaded pack (signature, channel, synthetic flag) and installed; its `pack_version` becomes the rollback floor. Dev builds may bundle a synthetic starter pack; beta/production builds fail the build if the bundled pack contains synthetic items (CI check).

**Expiry policy.** `expires_at` (default: 90 days after issue) limits how long a pack is trusted as current. Offline learning is never blocked: after expiry the app keeps working but shows a non-dismissable "Content may be outdated — connect to update" banner and labels readiness estimates as based on possibly outdated content. When online, an expired pack triggers an immediate update check.

**Revocation policy.** A root-signed **revocation list** (`list_version` monotonic, `issued_at`, revoked `pack_version`s and `signing_key_id`s) is fetched with every manifest check (at least daily when online). A revoked pack is replaced as soon as a valid newer pack is available; if none is, the app falls back to the last non-revoked pack it still has, or shows a blocking "content update required" screen for test modes (signs encyclopedia stays available). A revoked key invalidates every pack it signed.

#### 4.3.2 Signing-key rotation and rollback protection (correction 5)
- **Two-tier keys.** An offline **root key** (Ed25519, generated and kept offline — hardware token or air-gapped machine, two custodians) only signs (a) certificates for online **pack-signing keys** and (b) revocation lists. The app embeds the root public key(s). Pack-signing keys live in the cloud secret manager/KMS used by the pack-builder job; their private parts never touch Git, CI logs or developer machines.
- **Scheduled rotation** every 6 months: create the `next` key and its certificate → start signing new packs with it (`active`) → old key becomes `retiring` and stays valid only for packs it already signed until its certificate expires. No app release is needed because trust flows from the root.
- **Compromise of a pack-signing key:** publish a revocation list entry for the key, rotate immediately, re-sign and publish a new pack with a higher `pack_version`.
- **Root key rotation/compromise:** the app embeds the current **and** the next root public key, so a planned root rotation needs no emergency release. On root compromise, release an app update with a new root key and raise the server-side `min_supported_version` so old apps are asked to update.
- **Rollback protection:** monotonic `pack_version` per channel enforced on the device (item 5 above) and in the DB (`UNIQUE(channel, pack_version)`, builder refuses a lower number). Revocation lists are also monotonic (`list_version`) so an attacker cannot replay an old list. To roll back bad content we **publish the previous content as a new, higher `pack_version`** — never by serving an older pack.
- Clock tampering: expiry is checked against the later of device time and the last server time seen, so setting the clock back cannot resurrect an expired pack.

#### 4.3.3 User data and sync (corrections 2 and 6)
- **User DB (read/write on device):** answers, sessions, SRS cards, plan tasks, settings. Each event row has a device-generated **UUIDv7 `client_event_id`**, globally unique.
- **Sync (Phase 5): outbox pattern.** Events are appended locally and pushed in batches. The server ingests each batch in **one transaction** using `sync_ingested_event` (`DATABASE_SCHEMA.md §4`): duplicates are no-ops, same id with a different payload or user is rejected with `409`, and side effects (attempt rows, SRS, XP) are applied only for newly inserted events. Retries after network failure are therefore safe.
- Answer events are append-only, so conflicts are resolved by union; settings use last-writer-wins by `updated_at`.
- **Historical consistency:** every attempt stores the exact `revision_id` and `selected_option_id`; correctness is recomputed on the server from that revision. Revisions are immutable and never deleted while referenced; the device keeps old revisions referenced by its local history (`DATABASE_SCHEMA.md §8`).
- Large media are downloaded lazily and cached with a size cap (default 150 MB, user-configurable).

### 4.4 Low-end device performance
- Per-ABI split APKs / App Bundle; R8 shrinking; deferred loading for heavy features (scenarios).
- Images: WebP/AVIF, pre-sized for 1x/2x/3x; signs as SVG-converted vector drawables via `flutter_svg` cached as pictures.
- Avoid heavy shaders/blur on low-end; an "Reduced effects" flag auto-enabled when device RAM < 3 GB or "reduce motion" is set.
- Lists: `ListView.builder`, `const` widgets, `RepaintBoundary` on animated parts; performance budgets checked in Phase 10 with `flutter drive --profile` on a real low-end device.

## 5. Backend architecture (Django modular monolith)

### 5.1 Stack
Python 3.12+, Django 5.2 LTS (or the then-current LTS), Django REST Framework, **drf-spectacular** (OpenAPI 3.1), PostgreSQL 16 + **pgvector**, Redis 7 (cache, rate limit, Celery broker), Celery + celery-beat, `structlog` (JSON logs), Sentry SDK, Gunicorn behind Nginx.

### 5.2 Django apps (bounded modules)

| App | Responsibility |
|---|---|
| `accounts` | Users, guest→account merge, Telegram login (OIDC + PKCE), JWT, devices, roles, account deletion |
| `content` | Categories, topics, questions, translations, options, assets, rule references, revisions, workflow, import/validation, content-pack builder |
| `knowledge` | Traffic-rule documents (versioned), chunks, embeddings, retrieval |
| `learning` | Attempts, sessions, exam configs, SRS state, mastery, plans, readiness |
| `ai_tutor` | LLM gateway, prompts (versioned), response cache, quotas, flags |
| `gamification` | XP, levels, achievements, challenges, leaderboards (Phase 7) |
| `arena` | Async friend challenges (P1); real-time battles via Django Channels + Redis channel layer inside the same deployable (P2) |
| `scenarios` | Traffic Lab scenario documents, review workflow, pack export (Phase 7) |
| `telegram` | Telegram Mini App auth (`initData` HMAC validation), account linking, bot webhooks (P2, O-10) |
| `media` | Video lessons metadata, HLS renditions, subtitles (P2) |
| `billing` | Plans, entitlements, store receipts, webhooks, promo/referral (Phase 8) |
| `organizations` | Driving schools, groups, instructor roles, reports (Phase 9) |
| `notifications` | FCM tokens, campaigns, reminders |
| `analytics` | Privacy-preserving product events |
| `audit` | Append-only audit log |
| `common` | Base models, permissions, pagination, error format, utils |

Inside each app:
```
<app>/
  domain/        # pure Python services, value objects, policies (no Django ORM imports)
  models.py      # persistence
  repositories.py# ORM access behind interfaces used by services
  api/           # serializers, views, urls (v1)
  tasks.py       # Celery tasks
  tests/
```
Cross-app calls go through each app's public `services` module, never through another app's models directly (checked with `import-linter` contracts in CI).

### 5.3 API conventions
- Base path `/api/v1/`; breaking changes → `/api/v2/`. OpenAPI schema generated and committed; CI fails on unreviewed schema drift.
- JSON, snake_case, ISO-8601 UTC timestamps, cursor pagination, RFC 9457 problem-details errors. See `API_SPECIFICATION.md`.

### 5.4 Async work (Celery)
Content-pack build and signing, embeddings, AI generation, push sends, receipt re-validation, leaderboard aggregation, data-deletion jobs, nightly backups verification.

## 6. Adaptive learning engine (explainable)

Deterministic and unit-testable; lives in `learning/domain` (server) and is mirrored in `mobile/lib/features/plan/domain` so it runs offline. Both implementations share **golden test vectors** (JSON) to guarantee identical results.

- **Spaced repetition:** SM-2 variant. Quality score q ∈ {0..5} derived from correctness and response time relative to the question's median time. Interval and ease factor stored per (user, question).
- **Topic mastery** `M_t ∈ [0,100]`: exponentially time-decayed weighted accuracy over the last N attempts, weighted by question difficulty, with a confidence factor that shrinks M toward 50 when fewer than 10 attempts exist.
- **Readiness estimate:** weighted mean of topic mastery (weights = topic share in the exam blueprint) × recent simulator performance factor; displayed with a confidence band and the mandatory "learning estimate" label.
- **Daily plan generator:** ranks candidate tasks (due reviews, weakest topics, new topics, simulator) with a scoring function; each task stores the human-readable `reason_code` shown in UI.
- All weights live in a versioned `LearningConfig` so they can be tuned without app releases.
- **Exam simulator** reads a per-category, versioned `ExamConfig` (B and A1 verified — `LEGAL_REFERENCES.md`); a category without its own approved config cannot be simulated. Sessions store the config version used.

## 7. AI instructor (RAG)

```mermaid
sequenceDiagram
  participant App
  participant API as ai_tutor API
  participant Cache as Redis/PG cache
  participant KB as knowledge (pgvector)
  participant LLM as LLM gateway
  App->>API: POST /ai/explanations {question_id, selected_option, lang}
  API->>API: auth, entitlement, quota, rate limit
  API->>Cache: lookup reviewed explanation, then AI cache by key (see below)
  alt reviewed or cached
    Cache-->>API: explanation
  else miss
    API->>KB: hybrid search (vector + full-text) over current kb_version
    KB-->>API: top-k rule chunks + scores
    alt confidence below threshold
      API-->>App: verified static explanation + "insufficient evidence" notice
    else
      API->>LLM: system prompt + chunks + question, JSON schema output
      LLM-->>API: structured JSON
      API->>API: validate schema, check cited rule IDs exist in retrieved chunks
      API->>Cache: store (status=unreviewed)
    end
  end
  API-->>App: structured explanation + citations
```

- **Reviewed vs unreviewed (correction 7):** reviewed educational explanations come only from the editorial workflow (`content_*` tables). AI output lives in separate `ai_*` tables, is always labelled "AI izohi — tekshirilmagan" in the UI, and becomes reviewed only by being promoted into a new editorial revision.
- **Cache keys (correction 3):**

  | Kind | Shared across users? | Key (SHA-256 of) |
  |---|---|---|
  | Universal explanation (why the correct answer is correct, why each option is wrong) | yes | `u1 | question_revision_id | lang | kb_version | prompt_version` |
  | Option-specific ("why is my choice wrong") | yes (no user data) | `o1 | question_revision_id | selected_option_id | lang | kb_version | prompt_version` |
  | User-specific follow-up / free-text chat | **no** | `p1 | user_id | question_revision_id | selected_option_id | lang | kb_version | prompt_version | sha256(normalized message)` |

  The model id is stored with each row but is not a key part; instead, any change of provider or model **must** bump `prompt_version` (enforced by config validation), so outputs from different models are never mixed under one key. Any `kb_version` change invalidates AI caches automatically. Only the reviewed educational explanation is bundled offline; AI caches are online-only plus a small on-device cache.
- **Provider-independent gateway (D-08):** `LLMProvider` interface (`generate_structured(prompt, schema, params)`) with adapters per vendor, configured by settings; timeouts, retries, circuit breaker, cost accounting per call.
- **Structured output** (JSON Schema): `correct_reasoning`, `per_option[]`, `rule_refs[]`, `simple_summary`, `confidence`, `insufficient_evidence`.
- **As built (Phase 6):** embeddings are lexical and in-process, no paid provider is connected, background work runs as management commands; see `AI_INSTRUCTOR.md`.
- **Guardrails:** citations must match retrieved chunk IDs, otherwise the answer is discarded; prompts are versioned; prompt-injection text in user input is never placed in the system role; output is rendered as plain text/Markdown subset, never HTML.
- **Cost control:** pre-generate and human-review explanations for all published questions in the background; live calls only for cache misses; per-user daily quotas per plan; global monthly budget kill-switch.

## 8. Infrastructure

- **Local dev:** `docker compose` with `api`, `worker`, `beat`, `postgres` (pgvector image), `redis`, `minio` (S3), `mailpit`.
- **Environments:** `dev` (local), `staging`, `production`. Same images promoted between environments.
- **Local development HTTP exceptions (correction 8)** — allowed only in the `dev` flavour/settings, never in `staging`/`beta`/`production`:
  - Android: `network_security_config.xml` permitting cleartext **only** for `10.0.2.2`, `localhost`, `127.0.0.1` lives in `android/app/src/dev/res/xml/`; the `main`, `staging` and `prod` source sets set `cleartextTrafficPermitted="false"`.
  - iOS: `NSAllowsLocalNetworking = YES` only in the Debug-dev Info.plist variant; no `NSAllowsArbitraryLoads` anywhere.
  - Dio base URL comes from the flavour config; a startup assertion rejects `http://` URLs in non-dev flavours.
  - Django `settings/dev.py` disables `SECURE_SSL_REDIRECT`/HSTS; `settings/staging.py` and `settings/production.py` enable them, plus secure cookies. CI runs `manage.py check --deploy` with production settings and fails on warnings.
  - CI checks the merged release `AndroidManifest`/Info.plist for cleartext exceptions and fails if any are found outside `dev`.
- **CI (GitHub Actions):** lint (ruff, mypy, dart analyze, custom lint), tests (pytest, flutter test), OpenAPI drift check, i18n completeness, dependency + secret scanning (pip-audit, `osv-scanner`, gitleaks), container scan (Trivy), build APK/IPA artifacts.
- **Hosting (D-06, lean):** no Kubernetes. Phases 1–4 need **no server at all** (app works offline; backend runs only locally/CI). From Phase 5: one small VPS in Uzbekistan running Docker Compose (api, worker, PostgreSQL, Redis) + object storage; scale only on measured need. PII stays in Uzbekistan, subject to legal verification.
- **Observability:** Sentry (errors, performance) for app + API; structured JSON logs; Prometheus-compatible metrics (`django-prometheus`); uptime checks.

## 8a. Competitive-upgrade modules (2026-12-11) — no new services
- **Traffic Lab:** Flutter `CustomPainter` (+ Flame if needed) renderer over versioned scenario JSON shipped in content packs (`INTERACTIVE_SIMULATOR.md`).
- **Similar-question contrast:** editor-confirmed pairs; word-level diff precomputed at pack build; contrast notes are editorial content.
- **Search:** SQLite FTS5 in the content pack with a Latin↔Cyrillic normalised column; server uses PostgreSQL full-text + `pg_trgm` for admin.
- **Arena:** async challenges are plain REST + DB; real-time (P2) uses Django Channels in the same codebase/container image (separate ASGI process), Redis as channel layer. Scores computed server-side only.
- **Telegram Mini App (P2):** web client calls the same `/api/v1`; server validates `initData` HMAC with the bot token (kept in the secret manager), rejects stale `auth_date` (> 24 h), maps Telegram user → PravaGO account via explicit linking (OTP). No separate backend.
- **Video (P2):** HLS files on object storage + CDN; app downloads lessons for offline viewing.
- **Drive 3D (P2):** separate module/track after an engine spike; must not add weight to the core app until chosen (dynamic feature module on Android if embedded).

## 9. Key architecture decisions (ADR summary)

| ADR | Decision | Status |
|---|---|---|
| ADR-001 | Monorepo with `mobile/`, `backend/`, `admin_web/` | Accepted (PO architecture review, 2026-12-11) |
| ADR-002 | Modular monolith (Django) with import-linter boundaries | Accepted (PO architecture review, 2026-12-11) |
| ADR-003 | Riverpod for state + DI on mobile | Accepted (PO architecture review, 2026-12-11) |
| ADR-004 | Signed SQLite content packs with root-certified signing keys, expiry, revocation and rollback protection | Accepted (PO architecture review, 2026-12-11) |
| ADR-005 | pgvector inside PostgreSQL for RAG (no separate vector DB) | Accepted (PO architecture review, 2026-12-11) |
| ADR-006 | JWT access (15 min) + rotating refresh tokens (30 days) with reuse detection | Accepted (PO architecture review, 2026-12-11) |
| ADR-007 | Shared golden vectors for the learning engine (Dart + Python) | Accepted (PO architecture review, 2026-12-11) |
| ADR-008 | Customized Django Admin as MVP content CMS; school dashboard deferred | Accepted (D-10) |
| ADR-009 | No table partitioning in MVP; revisit on measured need | Accepted (correction 1) |
| ADR-010 | Competitive modules (Arena, Telegram, Traffic Lab, video) live inside the modular monolith; real-time via Django Channels, not a new service | Proposed |
| ADR-011 | Drive 3D engine chosen only after a measured spike (`INTERACTIVE_SIMULATOR.md §5`) | Proposed |

Full ADRs will be added under `docs/adr/` as each is accepted.
