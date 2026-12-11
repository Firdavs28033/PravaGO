# PravaGO — Database Schema

Status: **Draft — Phase 0**. Version 0.1.0 (2026-12-11).

Server: PostgreSQL 16 (+ `pgvector`, `pg_trgm`, `citext`). Device: SQLite via Drift (content pack DB + user DB).
Conventions: primary keys are `uuid` (UUIDv7, time-ordered) unless noted; all tables have `created_at`, `updated_at` (timestamptz, UTC). Soft delete only where stated. Enum-like columns use `text` + `CHECK` constraints. Migrations are managed by Django (server) and Drift schema versions (device); every migration is reversible or documented as irreversible.

Language codes: `uz_latn`, `uz_cyrl`, `ru`.

## 1. Entity-relationship overview

```mermaid
erDiagram
  CATEGORY ||--o{ TOPIC : contains
  TOPIC ||--o{ QUESTION : groups
  QUESTION ||--o{ QUESTION_REVISION : "has history"
  QUESTION_REVISION ||--o{ QUESTION_TRANSLATION : localized
  QUESTION_REVISION ||--o{ ANSWER_OPTION : has
  ANSWER_OPTION ||--o{ ANSWER_OPTION_TRANSLATION : localized
  QUESTION_REVISION }o--o{ MEDIA_ASSET : uses
  QUESTION_REVISION }o--o{ RULE_REFERENCE : cites
  RULE_REFERENCE }o--|| RULE_DOCUMENT_VERSION : "points into"
  QUESTION }o--|| CONTENT_SOURCE : "comes from"
  CONTENT_SOURCE }o--|| CONTENT_LICENSE : "licensed under"
  TICKET ||--o{ TICKET_ITEM : contains
  TICKET_ITEM }o--|| QUESTION : references
  CONTENT_PACK ||--o{ CONTENT_PACK_ITEM : includes
  USER ||--o{ ATTEMPT : makes
  USER ||--o{ STUDY_SESSION : runs
  STUDY_SESSION ||--o{ ATTEMPT : contains
  USER ||--o{ SRS_CARD : schedules
  USER ||--o{ TOPIC_MASTERY : has
  USER ||--o{ PLAN_TASK : assigned
  USER ||--o{ AI_REQUEST : sends
  QUESTION ||--o{ AI_EXPLANATION : explained_by
  USER ||--o{ ENTITLEMENT : holds
  ORGANIZATION ||--o{ STUDENT_GROUP : has
  STUDENT_GROUP }o--o{ USER : members
```

## 2. Content domain (`content`, `knowledge`)

### `content_category`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| slug | text UNIQUE | e.g. `road-signs` |
| name_uz_latn / name_uz_cyrl / name_ru | text NOT NULL | |
| sort_order | int | |

### `content_topic`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| category_id | FK → content_category | |
| slug | text UNIQUE | |
| name_* | text ×3 | |
| exam_weight | numeric(5,4) | share in exam blueprint, used by readiness |

### `content_source`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| kind | text CHECK in (`official`,`partner`,`in_house`,`synthetic`) | `synthetic` = dev fixtures only |
| name | text | e.g. "PravaGO editorial team" |
| license_id | FK → content_license | NOT NULL |
| contact / agreement_ref | text | reference to signed agreement (no document stored in DB) |

### `content_license`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| code | text UNIQUE | e.g. `PRAVAGO-OWNED`, `PARTNER-XYZ-2027`, `SYNTHETIC-DEV` |
| allows_commercial_use | bool | |
| allows_modification | bool | |
| valid_from / valid_until | date | null = open-ended |

### `content_question` (stable identity)
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | stable across revisions |
| public_code | text UNIQUE | human ID, e.g. `Q-000123` |
| topic_id | FK → content_topic | |
| source_id | FK → content_source | |
| current_published_revision_id | FK → content_question_revision NULL | |
| status | text CHECK in (`draft`,`in_review`,`approved`,`published`,`archived`) | |

### `content_question_revision` (immutable once approved)
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| question_id | FK → content_question | |
| revision_no | int | UNIQUE (question_id, revision_no) |
| difficulty | smallint CHECK 1..5 | editorial; calibrated later from data |
| question_type | text CHECK in (`single_choice`) | MVP: single correct answer |
| effective_from | date | legal effective date of the rule version it reflects |
| effective_until | date NULL | |
| rule_doc_version_id | FK → knowledge_rule_document_version | |
| change_note | text | |
| author_id / reviewer_id | FK → accounts_user | reviewer ≠ author (CHECK + service rule) |
| reviewed_at | timestamptz NULL | |
| content_hash | char(64) | SHA-256 of normalized content, for dedup |

### `content_question_translation`
| Column | Type | Notes |
|---|---|---|
| revision_id | FK | PK (revision_id, lang) |
| lang | text CHECK in (`uz_latn`,`uz_cyrl`,`ru`) | |
| stem | text NOT NULL | |
| explanation | text NOT NULL | verified explanation |
| translation_status | text CHECK in (`machine_draft`,`human_reviewed`) | only `human_reviewed` is publishable |

### `content_answer_option` / `content_answer_option_translation`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| revision_id | FK | |
| position | smallint | display order; shuffling is a client setting |
| is_correct | bool | exactly one TRUE per revision (deferred constraint trigger) |
| (translation) option_id, lang, text, why_incorrect | | `why_incorrect` optional verified text |

### `content_media_asset`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| kind | text CHECK in (`image`,`video`,`svg`,`lottie`) | |
| storage_key | text | object-storage key, never a public bucket listing |
| sha256 | char(64) | integrity check on device |
| width/height/duration_ms/bytes | int | |
| license_id | FK → content_license | **original or licensed art only** |
| alt_text_* | text ×3 | accessibility |

`content_question_revision_media` (revision_id, asset_id, role CHECK in (`stem`,`option`), option_id NULL).

### `knowledge_rule_document` / `knowledge_rule_document_version`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| code | text | e.g. `YHQ` (traffic rules), `KODEKS-MJtK` |
| version_label | text | |
| effective_from / effective_until | date | |
| source_url / official_publication_ref | text | must point to an official publication |
| status | text CHECK in (`draft`,`verified`,`active`,`superseded`) | only `active` used by RAG |

### `knowledge_rule_clause`
id, document_version_id, clause_ref (e.g. `8.3`), lang, text, parent_clause_id. UNIQUE (document_version_id, clause_ref, lang).

### `content_rule_reference`
revision_id, clause_id. Links questions to exact clauses.

### `knowledge_chunk`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| clause_id | FK | |
| lang | text | |
| text | text | |
| embedding | vector(N) | N fixed by chosen embedding model; HNSW index |
| tsv | tsvector | full-text, GIN index |
| kb_version | int | equals active document version set |

### `content_ticket` / `content_ticket_item`
ticket: id, code, name_*, status, kind CHECK in (`exam_ticket`,`custom_set`). item: ticket_id, question_id, position. UNIQUE(ticket_id, position).

### `content_pack` / `content_pack_item`
pack: id, version (int, monotonic), channel CHECK in (`dev`,`staging`,`production`), languages, sha256, signature (Ed25519), storage_key, built_at, contains_synthetic bool (**production channel requires FALSE — CHECK constraint**). item: pack_id, revision_id.

## 3. Identity and access (`accounts`)

### `accounts_user`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| phone_e164 | text UNIQUE NULL | stored encrypted-at-rest by disk/DB encryption; hashed copy `phone_hash` for lookups |
| display_name | text NULL | optional |
| preferred_lang | text | |
| region_code | text NULL | for regional leaderboards (opt-in) |
| is_guest | bool | |
| status | text CHECK in (`active`,`locked`,`pending_deletion`,`deleted`) | |
| deletion_requested_at | timestamptz NULL | |

### `accounts_role` / `accounts_user_role`
Roles: `learner`, `content_editor`, `content_reviewer`, `instructor`, `school_admin`, `support`, `superadmin`. Org-scoped roles carry `organization_id`.

### `accounts_device`
id, user_id, platform, app_version, fcm_token (nullable), last_seen_at, attestation_status.

### `accounts_refresh_token`
id (jti), user_id, device_id, family_id, token_hash, expires_at, revoked_at, replaced_by_id. Reuse of a revoked token revokes the whole family.

### `accounts_otp_challenge`
id, phone_hash, code_hash, attempts, expires_at, consumed_at, ip_hash. Short TTL; purged daily.

## 4. Learning (`learning`)

### `learning_exam_config`
id, code (`default`), question_count, time_limit_sec, max_mistakes, extra_questions_per_mistake, blueprint (jsonb topic → count), version, is_active. **Values to be filled from an official source (PRD D-03).**

### `learning_study_session`
id (client UUIDv7), user_id, mode CHECK in (`topic`,`ticket`,`exam`,`review`,`placement`,`daily`), exam_config_version NULL, content_pack_version, started_at, finished_at, score, passed NULL.

### `learning_attempt` (append-only; partitioned monthly by `answered_at`)
id (client UUIDv7), user_id, session_id, question_id, revision_id, selected_option_id, is_correct, response_ms, answered_at, client_event_id UNIQUE (idempotency).

### `learning_srs_card`
PK (user_id, question_id); ease_factor numeric(4,2), interval_days int, repetitions int, due_at timestamptz, last_quality smallint, lapses int.

### `learning_topic_mastery`
PK (user_id, topic_id); mastery numeric(5,2), confidence numeric(4,3), attempts_count, computed_at, learning_config_version.

### `learning_plan` / `learning_plan_task`
plan: id, user_id, start_date, target_exam_date NULL, length_days (14), config_version. task: id, plan_id, day_index, kind, params jsonb, reason_code, status, completed_at.

### `learning_readiness_snapshot`
id, user_id, score, lower, upper, computed_at, inputs_hash.

### `learning_config`
version, params jsonb (weights, thresholds), is_active.

## 5. AI (`ai_tutor`)

### `ai_explanation`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| question_revision_id | FK | |
| lang | text | |
| kb_version / prompt_version / model_id | text | cache key parts |
| payload | jsonb | structured response |
| cited_clause_ids | uuid[] | |
| review_status | text CHECK in (`unreviewed`,`approved`,`rejected`) | |
| UNIQUE | (question_revision_id, lang, kb_version, prompt_version) | |

### `ai_request`
id, user_id, kind, question_revision_id NULL, cache_hit bool, provider, model_id, input_tokens, output_tokens, cost_micro_usd, latency_ms, status, created_at. **No raw free-text user prompts stored beyond 30 days.**

### `ai_quota_usage`
PK (user_id, date); used int. Redis is the fast path; this table is the durable ledger.

### `ai_flag`
id, explanation_id, user_id, reason, comment, status.

## 6. Gamification (Phase 7), Billing (Phase 8), Organizations (Phase 9)

- `gam_xp_ledger` (append-only: user_id, amount, reason, ref_id), `gam_level`, `gam_achievement`, `gam_user_achievement`, `gam_daily_challenge`, `gam_leaderboard_snapshot` (period, region_code, rank rows — computed server-side only).
- `billing_plan` (code, period, price_uzs, features jsonb), `billing_entitlement` (user_id or organization_id, plan_id, source CHECK in (`google_play`,`app_store`,`b2b_invoice`,`promo`), valid_from, valid_until, status), `billing_store_transaction` (store, original_transaction_id UNIQUE, purchase_token_hash, raw_payload_encrypted, verified_at), `billing_webhook_event` (idempotent by provider event id), `billing_promo_code`, `billing_referral`.
- `org_organization` (name, inn/tax id, status), `org_membership` (user_id, organization_id, role), `org_student_group`, `org_group_member`, `org_seat_allocation`, `org_report_export`.

## 7. Cross-cutting

- `audit_event` (append-only; actor_id, actor_role, action, target_type, target_id, ip_hash, user_agent_hash, metadata jsonb, created_at). DB role used by the app has INSERT-only privilege on this table.
- `analytics_event` (anonymous_id, user_id NULL, name, props jsonb with allow-listed keys, app_version, occurred_at) — partitioned monthly, retention 13 months.
- `notifications_reminder`, `notifications_campaign`.

## 8. Device schemas (Drift / SQLite)

**content.db (read-only, replaced atomically per pack):** `meta(pack_version, kb_version, channel, contains_synthetic, signature)`, `categories`, `topics`, `questions`(id, public_code, topic_id, revision_id, difficulty, source_kind), `question_texts`(revision_id, lang, stem, explanation), `options`, `option_texts`, `media`(id, path, sha256), `question_media`, `rule_clauses`, `question_rules`, `tickets`, `ticket_items`, `signs`, `sign_texts`, `exam_configs`, `learning_config`. FTS5 virtual table for sign/question search.

**user.db (read/write):** `sessions`, `attempts`, `srs_cards`, `topic_mastery`, `plan`, `plan_tasks`, `readiness_snapshots`, `ai_cache`(question_revision_id, lang, kb_version, payload, fetched_at), `outbox`(id, event_type, payload, created_at, sent_at, retry_count), `settings`, `kv`.

Tokens are stored in **flutter_secure_storage** (Android Keystore / iOS Keychain), never in SQLite.

## 9. Indexing and retention summary

| Table | Key indexes | Retention |
|---|---|---|
| learning_attempt | (user_id, answered_at DESC), (question_id) | life of account; deleted on account deletion |
| knowledge_chunk | HNSW(embedding), GIN(tsv) | per kb_version |
| ai_request | (user_id, created_at) | 13 months, then aggregated |
| accounts_otp_challenge | (phone_hash, created_at) | 24 h |
| audit_event | (target_type, target_id), (actor_id, created_at) | 3 years (to confirm with legal) |
| analytics_event | (name, occurred_at) | 13 months |
