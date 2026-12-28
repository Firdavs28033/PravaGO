# PravaGO — Database Schema

Status: **Phase 0, v0.2** (2026-12-11) — includes PO architecture corrections 1, 2, 3, 4, 6, 7.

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
  QUESTION_REVISION ||--o{ AI_UNIVERSAL_EXPLANATION : explained_by
  ANSWER_OPTION ||--o{ AI_OPTION_EXPLANATION : explained_by
  ATTEMPT }o--|| QUESTION_REVISION : "answered exactly"
  CONTENT_PACK }o--|| CONTENT_SIGNING_KEY : "signed by"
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
| rules_check, rules_check_note | enum, text | Desk check against the Traffic Rules text: `not_checked`, `confirmed`, `unconfirmed`, `conflict` (blocks publication); not an instructor review |
| author_id / reviewer_id | FK → accounts_user | reviewer ≠ author (CHECK + service rule) |
| reviewed_at | timestamptz NULL | |
| content_hash | char(64) | SHA-256 of normalized content, for dedup |

### `content_question_translation`
| Column | Type | Notes |
|---|---|---|
| revision_id | FK | PK (revision_id, lang) |
| lang | text CHECK in (`uz_latn`,`uz_cyrl`,`ru`) | |
| stem | text NOT NULL | |
| explanation | text NOT NULL | **reviewed educational explanation** (editorial, never AI output that has not been reviewed) |
| translation_status | text CHECK in (`machine_draft`,`human_reviewed`) | only `human_reviewed` is publishable |

### Revision immutability (correction 6)
- A revision becomes **immutable** when it leaves `draft` (DB trigger rejects UPDATE of stem/options/correctness on non-draft revisions; corrections create a new revision).
- Revisions, their options and translations are **never deleted** while any attempt references them (`ON DELETE PROTECT`); archiving a question only hides it from new packs.
- Historical attempts therefore always resolve to the exact text, options and correct answer the learner saw.

### `content_answer_option` / `content_answer_option_translation`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| revision_id | FK | |
| position | smallint | display order; shuffling is a client setting |
| is_correct | bool | exactly one TRUE per revision (deferred constraint trigger); **2–5 options per revision** (matches the exam format, L2 item 24) |
| UNIQUE | (revision_id, id) | target of the composite FK from `learning_attempt` |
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

### `content_pack` / `content_pack_item` (correction 4)
pack: id, **pack_version** (bigint, strictly increasing per channel), **schema_version** (int, device DB schema the pack targets), channel CHECK in (`dev`,`staging`,`beta`,`production`), languages text[], **sha256** (of the SQLite file), **signing_key_id** → `content_signing_key`, **signature** (Ed25519 over the canonical manifest), **minimum_app_version** (semver), **issued_at**, **expires_at**, storage_key, contains_synthetic bool (**`beta` and `production` channels require FALSE — CHECK constraint**), status CHECK in (`building`,`published`,`revoked`). UNIQUE(channel, pack_version).
item: pack_id, revision_id.

### `content_signing_key` (correction 5)
key_id (text PK, e.g. `cpk-2027-01`), algorithm (`ed25519`), public_key, key_certificate (root-signed statement: key_id, public key, valid_from, valid_until), status CHECK in (`next`,`active`,`retiring`,`revoked`), valid_from, valid_until, revoked_at, revocation_reason. **Private keys are never stored in the database** (see ARCHITECTURE §4.3.2).

### `content_pack_revocation`
id, channel, revoked_pack_version NULL, revoked_key_id NULL, reason, revoked_at, published_in_list_version. The revocation list is published as a root-signed document with its own monotonic `list_version`.

### Competitive-upgrade content tables (P1/P2)
- `content_similar_pair` (id, revision_a_id, revision_b_id, similarity, diff_json, contrast_note revision via editorial workflow, status) — A6.
- `content_distractor_tag` (option_id, misconception_code) — mistake classification, P1.
- `scenario` / `scenario_revision` (id, code, kind, schema_version, document jsonb, rule clause refs, author_id, reviewer_id **must hold `scenario_reviewer` role**, status) — Traffic Lab, shipped in packs.
- `media_video_lesson` (id, topic_id, misconception_codes[], duration_s, hls_storage_key, subtitles per language, license_id, status) — P2.

## 3. Identity and access (`accounts`)

### `accounts_user`
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| telegram_sub | text UNIQUE NULL | Telegram OIDC `sub`: the learner's identity key; NULL for guests, staff and deleted accounts |
| phone_e164 | text NULL (indexed) | verified number shared by Telegram (optional); encrypted at rest by disk/DB encryption |
| display_name | text NULL | optional |
| preferred_lang | text | |
| region_code | text NULL | for regional leaderboards (opt-in) |
| is_guest | bool | |
| status | text CHECK in (`active`,`locked`,`pending_deletion`,`deleted`) | |
| deletion_requested_at | timestamptz NULL | |

### `accounts_role` / `accounts_user_role`
Roles: `learner`, `content_editor`, `content_reviewer`, `instructor`, `school_admin`, `support`, `superadmin`. Org-scoped roles carry `organization_id`.

### `accounts_telegram_identity` (P2)
telegram_user_id bigint UNIQUE, user_id FK, linked_at, last_auth_date. No Telegram profile data stored beyond the id (minimisation).

### `accounts_device`
id, user_id, platform, app_version, fcm_token (nullable), last_seen_at, attestation_status.

### `accounts_refresh_token`
id (jti), user_id, device_id, family_id, token_hash, expires_at, revoked_at, replaced_by_id. Reuse of a revoked token revokes the whole family.

### `accounts_telegram_login_request`
id (= OAuth `state`), purpose (`login` / `deletion`), user_id (deletion only), code_verifier (PKCE, never leaves the server), nonce, binding_hash (base64url SHA-256 of the app's binding verifier), expires_at (10 min), consumed_at, ip_hash. Single use; purged daily.

## 4. Learning (`learning`)

### `learning_exam_config` (versioned, per licence category)
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| code | text | e.g. `theory_b`, `theory_a1` |
| license_category | text | `B`, `A1`, … — one config per category, never shared |
| version | int | UNIQUE (code, version) |
| question_count | smallint | B: 20, A1: 20 |
| time_limit_sec | int | B: 1500, A1: 1500 |
| min_correct | smallint | B: 18, A1: 16 |
| max_incorrect | smallint | B: 2, A1: 4; CHECK `question_count - min_correct = max_incorrect` |
| unanswered_counts_as_incorrect | bool | TRUE (L2 item 31) |
| free_answer_order | bool | TRUE (L2 item 28) |
| confirm_answer | bool | optional double-confirm (L2 item 29) |
| options_min / options_max | smallint | 2 / 5 (L2 item 24) |
| blueprint | jsonb | topic → count; NULL until a sourced blueprint exists (random sampling across topics otherwise) |
| legal_reference | text | e.g. `VM 408/2018, Annex 21, items 24, 27, 31 (ed. 01.04.2026, 09/26/125/0297)` |
| effective_from / effective_until | date | |
| status | text CHECK in (`draft`,`approved`,`active`,`retired`) | approved = PO sign-off |

Seed data: `theory_b` v1 and `theory_a1` v1 as in `LEGAL_REFERENCES.md`.

### `learning_study_session`
id (client UUIDv7), user_id, mode CHECK in (`topic`,`ticket`,`exam`,`review`,`placement`,`daily`), exam_config_id NULL (FK to the exact config version used), content_pack_version, started_at, finished_at, correct_count, incorrect_count, unanswered_count, passed NULL.

### `learning_attempt` (append-only; **not partitioned in MVP** — correction 1)
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | server-generated |
| client_event_id | uuid **UNIQUE (global)** | UUIDv7 generated on the device; unique across all users, not per user (correction 2) |
| user_id | FK | |
| session_id | FK | |
| question_id | FK | |
| revision_id | FK → content_question_revision (PROTECT) | the exact revision shown (correction 6) |
| selected_option_id | uuid NULL | NULL = unanswered; composite FK (revision_id, selected_option_id) → content_answer_option(revision_id, id) guarantees the option belongs to that revision |
| is_correct | bool | computed **server-side** from the revision at ingest time, never trusted from the client |
| response_ms | int | |
| answered_at | timestamptz | client time, clamped to server receive time |
| payload_sha256 | char(64) | hash of the canonical event payload, for idempotency conflict detection |

Partitioning is revisited when the table exceeds ~100 M rows or VACUUM/index maintenance becomes a measured problem.

### `sync_ingested_event` (correction 2 — transactional idempotency for all event types)
client_event_id uuid **PK**, user_id, event_type, payload_sha256, ingested_at, result_ref. 
Ingest algorithm per batch, in **one database transaction**:
1. `INSERT … ON CONFLICT (client_event_id) DO NOTHING RETURNING` into `sync_ingested_event`.
2. If the row already existed: same `user_id` and `payload_sha256` → treat as duplicate (success, no side effects); different → reject that event with `409 idempotency_conflict`.
3. Only newly inserted events apply side effects (attempt row, SRS update, XP ledger) in the same transaction; the batch commits or rolls back atomically.
The batch request itself also carries an `Idempotency-Key`; its response is cached for 24 h.

**Phase 5 implementation notes.** `sync_ingested_event` also stores `payload` (jsonb, for pulls and export), `device_id` and a per-user, gap-free `user_seq` (UNIQUE (user_id, user_seq)) assigned under a row lock on `sync_cursor (user_id PK, last_seq)`; this lock serializes one learner's batches and makes `user_seq` the pull cursor. Merged guest events are re-numbered at the end of the account's stream. `learning_exam_session` (synced simulator runs, `passed` recomputed) and `learning_user_setting` (UNIQUE (user_id, key), last-writer-wins) hold the other event types. `learning_attempt` follows the table above with a nullable `selected_option_id` checked against the revision in the ingest service. The device DB is schema 4: `sync_state` on `attempts` and `exam_sessions` (0 pending, 1 synced, 2 refused) and a `pending_settings` table.

**Phase 5b:** saved questions are `learning_user_setting` rows with the key `saved.<question uuid>` (removal = `deleted`), so they need no new table. A marathon is the set of attempts with `mode='marathon'` and the run id as `source_id`; the current run id is a device-local key.

**Clear progress (2026-12-28):** `learning_user_setting` with the key `progress.reset`; its `updated_at` is the cut-off. Covered `learning_attempt` and `learning_exam_session` rows are deleted and their `sync_ingested_event.payload` becomes `{}`; the event id and hash stay for idempotency. No new table or migration.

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

## 5. AI (`ai_tutor`) — corrections 3 and 7

Three kinds of explanation text are stored **in separate tables** so unreviewed AI output can never be mistaken for reviewed educational content:

| Kind | Table | Reviewed? | Shown as |
|---|---|---|---|
| Educational explanation | `content_question_translation.explanation` (+ `content_answer_option_translation.why_incorrect`) | Always (editorial workflow) | "Tasdiqlangan izoh" |
| Universal AI explanation | `ai_universal_explanation` | No, unless promoted | "AI izohi — tekshirilmagan" |
| Option-specific AI explanation | `ai_option_explanation` | No, unless promoted | "AI izohi — tekshirilmagan" |
| User-specific AI chat answer | `ai_user_message` | Never | "AI izohi — tekshirilmagan" |

Promotion: an editor may copy AI text into the editorial workflow; it then becomes a new **revision** of the educational explanation (author = editor, reviewer ≠ author). The AI row keeps `promoted_to_revision_id` for traceability.

### `ai_universal_explanation` — same answer for every user
| Column | Type | Notes |
|---|---|---|
| id | uuid PK | |
| cache_key | char(64) UNIQUE | SHA-256 of `u1|{question_revision_id}|{lang}|{kb_version}|{prompt_version}` |
| question_revision_id, lang, kb_version, prompt_version | | key parts, stored as columns too |
| model_id | text | informational, not part of the key |
| payload | jsonb | structured response |
| cited_clause_ids | uuid[] | must ⊆ retrieved chunks |
| review_status | text CHECK in (`unreviewed`,`rejected`,`promoted`) | |
| promoted_to_revision_id | FK NULL | |

### `ai_option_explanation` — "why is my chosen option wrong", shared by all users who chose that option
Same columns plus `selected_option_id`; `cache_key = SHA-256("o1|{question_revision_id}|{selected_option_id}|{lang}|{kb_version}|{prompt_version}")`. Contains no user data, so it is safe to share.

### `ai_user_message` — personalised/free-text follow-ups (never shared across users)
id, user_id, question_revision_id NULL, selected_option_id NULL, lang, kb_version, prompt_version, `user_cache_key = SHA-256("p1|{user_id}|{question_revision_id}|{selected_option_id}|{lang}|{kb_version}|{prompt_version}|{normalized_message_sha256}")`, payload, created_at. Retention 30 days; deleted with the account.

### `ai_request`
id, user_id, kind, question_revision_id NULL, cache_hit bool, provider, model_id, input_tokens, output_tokens, cost_micro_usd, latency_ms, status, created_at. **No raw free-text user prompts stored beyond 30 days.**

### `ai_quota_usage`
PK (user_id, date); used int. Redis is the fast path; this table is the durable ledger.

### `ai_flag`
id, target_type CHECK in (`educational`,`ai_universal`,`ai_option`,`ai_user`), target_id, user_id, reason, comment, status.

## 6. Gamification (Phase 7), Billing (Phase 8), Organizations (Phase 9)

- `gam_xp_ledger` (append-only: user_id, amount, reason, ref_id), `gam_level`, `gam_achievement`, `gam_user_achievement`, `gam_daily_challenge`, `gam_leaderboard_snapshot` (period, region_code, rank rows — computed server-side only).
- `billing_plan` (code, period, price_uzs, features jsonb), `billing_entitlement` (user_id or organization_id, plan_id, source CHECK in (`google_play`,`app_store`,`b2b_invoice`,`promo`), valid_from, valid_until, status), `billing_store_transaction` (store, original_transaction_id UNIQUE, purchase_token_hash, raw_payload_encrypted, verified_at), `billing_webhook_event` (idempotent by provider event id), `billing_promo_code`, `billing_referral`.
- `org_organization` (name, inn/tax id, status), `org_membership` (user_id, organization_id, role), `org_student_group`, `org_group_member`, `org_seat_allocation`, `org_report_export`.

### Arena: rated duels (implemented, `apps/arena`, `DUELS.md`)
- `arena_player` (user_id PK, nickname UNIQUE, rating, peak_rating, games, wins, draws, losses; CHECK games = wins + draws + losses).
- `arena_duel` (id, status CHECK in (`waiting`,`open`,`active`,`finished`,`expired`), live, created_at, seen_at, expires_at, finished_at, rated, unrated_reason).
- `arena_duel_question` (duel_id, position, revision_id; both UNIQUE per duel).
- `arena_duel_participant` (duel_id, seat 1/2, user_id NULL after erasure, pack_id, starts_at, deadline_at, finished_at, answered, correct, time_ms, resigned, suspicious, result, rating_before, rating_after; at most one unfinished row per user).
- `arena_duel_answer` (participant_id, position, option_id, is_correct, elapsed_ms, answered_at; UNIQUE per position).

Scores are computed from `arena_duel_answer`; client scores are never accepted. Friend challenges are not built yet.

### `learning_user_calibration` (P1)
user_id PK, forgetting_multiplier, fitted_on_reviews, fitted_at, config_version.

## 7. Cross-cutting

- `audit_event` (append-only; actor_id, actor_role, action, target_type, target_id, ip_hash, user_agent_hash, metadata jsonb, created_at). DB role used by the app has INSERT-only privilege on this table.
- `analytics_event` (anonymous_id, user_id NULL, name, props jsonb with allow-listed keys, app_version, occurred_at) — not partitioned in MVP; retention 13 months enforced by a nightly batched delete.
- `notifications_reminder`, `notifications_campaign`.

## 8. Device schemas (Drift / SQLite)

**content.db (read-only, replaced atomically per pack):** `meta(pack_version, schema_version, kb_version, channel, contains_synthetic, signing_key_id, expires_at)`; previous pack kept until the new one verifies. **Revision history on device:** a pack contains current revisions plus any older revisions still referenced by the user's local attempts (the server includes them via a per-user `revisions` endpoint when needed), so local history renders correctly., `categories`, `topics`, `questions`(id, public_code, topic_id, revision_id, difficulty, source_kind), `question_texts`(revision_id, lang, stem, explanation), `options`, `option_texts`, `media`(id, path, sha256), `question_media`, `rule_clauses`, `question_rules`, `tickets`, `ticket_items`, `signs`, `sign_texts`, `exam_configs`, `learning_config`. FTS5 virtual table for sign/question search. **As built (schema 3, Phase 5b):** `sources`, `rule_refs.document_title` and `search(kind, ref, title, body)`; see `CONTENT_PACKS.md`. **Schema 4:** `questions.review`.

**user.db (read/write):** `sessions`, `attempts`, `srs_cards`, `topic_mastery`, `plan`, `plan_tasks`, `readiness_snapshots`, `ai_cache`(cache_key, kind, payload, review_status, fetched_at), `outbox`(client_event_id UUIDv7 PK, event_type, payload, payload_sha256, created_at, sent_at, retry_count); `attempts` store `revision_id` and `selected_option_id`, `settings`, `kv`.

Tokens are stored in **flutter_secure_storage** (Android Keystore / iOS Keychain), never in SQLite.

## 9. Indexing and retention summary

| Table | Key indexes | Retention |
|---|---|---|
| learning_attempt | UNIQUE(client_event_id), (user_id, answered_at DESC), (question_id) | life of account; deleted on account deletion |
| sync_ingested_event | PK(client_event_id) | 90 days after ingest (attempt rows keep their own unique key) |
| knowledge_chunk | HNSW(embedding), GIN(tsv) | per kb_version |
| ai_request | (user_id, created_at) | 13 months, then aggregated |
| accounts_telegram_login_request | PK(id) | 24 h after expiry |
| audit_event | (target_type, target_id), (actor_id, created_at) | 3 years (to confirm with legal) |
| analytics_event | (name, occurred_at) | 13 months |
