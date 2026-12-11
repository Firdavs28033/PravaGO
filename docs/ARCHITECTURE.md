# PravaGO — System Architecture

Status: **Draft — Phase 0**. Version 0.1.0 (2026-12-11).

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
  API --> SMS[SMS/OTP provider]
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
├── admin_web/               # Flutter Web school dashboard (Phase 9)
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
- **Content DB (read-only on device):** a versioned *content pack* (SQLite file produced by the backend, signed with Ed25519, downloaded via CDN). Mobile verifies the signature and `pack_version` before swapping it in atomically.
- **User DB (read/write on device):** answers, sessions, SRS cards, plan tasks, settings. Each row has a client-generated UUIDv7 and `updated_at`.
- **Sync (Phase 5):** outbox pattern. Events (`answer_recorded`, `session_finished`, …) are appended locally and pushed in batches with an idempotency key; server returns aggregated state. Answer events are append-only, so conflicts are resolved by union; settings use last-writer-wins by `updated_at`.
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
| `accounts` | Users, guest→account merge, OTP, JWT, devices, roles, account deletion |
| `content` | Categories, topics, questions, translations, options, assets, rule references, revisions, workflow, import/validation, content-pack builder |
| `knowledge` | Traffic-rule documents (versioned), chunks, embeddings, retrieval |
| `learning` | Attempts, sessions, exam configs, SRS state, mastery, plans, readiness |
| `ai_tutor` | LLM gateway, prompts (versioned), response cache, quotas, flags |
| `gamification` | XP, levels, achievements, challenges, leaderboards (Phase 7) |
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
  API->>Cache: lookup (question, lang, kb_version, prompt_version)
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

- **Provider-independent gateway:** `LLMProvider` interface (`generate_structured(prompt, schema, params)`) with adapters per vendor, configured by settings; timeouts, retries, circuit breaker, cost accounting per call.
- **Structured output** (JSON Schema): `correct_reasoning`, `per_option[]`, `rule_refs[]`, `simple_summary`, `confidence`, `insufficient_evidence`.
- **Guardrails:** citations must match retrieved chunk IDs, otherwise the answer is discarded; prompts are versioned; prompt-injection text in user input is never placed in the system role; output is rendered as plain text/Markdown subset, never HTML.
- **Cost control:** pre-generate and human-review explanations for all published questions in the background; live calls only for cache misses; per-user daily quotas per plan; global monthly budget kill-switch.

## 8. Infrastructure

- **Local dev:** `docker compose` with `api`, `worker`, `beat`, `postgres` (pgvector image), `redis`, `minio` (S3), `mailpit`.
- **Environments:** `dev` (local), `staging`, `production`. Same images promoted between environments.
- **CI (GitHub Actions):** lint (ruff, mypy, dart analyze, custom lint), tests (pytest, flutter test), OpenAPI drift check, i18n completeness, dependency + secret scanning (pip-audit, `osv-scanner`, gitleaks), container scan (Trivy), build APK/IPA artifacts.
- **Hosting:** to be decided with D-06 (personal-data localization). Target: managed VMs/Kubernetes-lite in an Uzbek data centre for PII + S3-compatible storage; CDN for non-personal content packs.
- **Observability:** Sentry (errors, performance) for app + API; structured JSON logs; Prometheus-compatible metrics (`django-prometheus`); uptime checks.

## 9. Key architecture decisions (ADR summary)

| ADR | Decision | Status |
|---|---|---|
| ADR-001 | Monorepo with `mobile/`, `backend/`, `admin_web/` | Proposed |
| ADR-002 | Modular monolith (Django) with import-linter boundaries | Proposed |
| ADR-003 | Riverpod for state + DI on mobile | Proposed (per PO stack) |
| ADR-004 | Signed SQLite content packs for offline content | Proposed |
| ADR-005 | pgvector inside PostgreSQL for RAG (no separate vector DB) | Proposed |
| ADR-006 | JWT access (15 min) + rotating refresh tokens (30 days) with reuse detection | Proposed |
| ADR-007 | Shared golden vectors for the learning engine (Dart + Python) | Proposed |
| ADR-008 | Customized Django Admin as MVP content CMS | Proposed (D-10) |

Full ADRs will be added under `docs/adr/` as each is accepted.
