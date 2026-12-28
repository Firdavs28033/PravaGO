# Progress

Last updated: 2026-12-28 (signing in opens the full app).

| Phase | Name | Status |
|---|---|---|
| 0 | Product requirements and architecture | ✅ Merged (PR #1, `bda65eb`) |
| 1 | Project foundation and design system | ✅ Merged (PR #2, `f623041`) |
| 2 | Question database and offline test engine | ✅ Merged (PR #3, `0ce4e3b`) |
| 3 | Examination simulator and progress analytics | ✅ Merged (PR #4, `9fcbecd`) |
| 4 | Adaptive learning and personalized study plans | ✅ Merged (PR #5, `adb61e8`) |
| 5 | Backend, authentication and synchronization | ✅ Merged (PR #6, `bf7dd38`); staging items blocked (no VPS approved) |
| 5b | MVP completion without AI | ✅ Merged (PR #8, `86a0d3b`) |
| 5b+ | Partner question bank import | ✅ Import tooling merged (PR #9, `69f9cbe`). The questions are unreviewed drafts, compared with the Traffic Rules text (PR #10, `385abd6`) but not checked by an instructor, and are not in the repository. The PO chose the 1,205 matching questions for the beta; the private preview pack tooling is merged (PR #11, `519ce9b`) |
| 5b++ | Animated explanations for 103 questions | ✅ Merged (PR #12, `66a5a4b`); the signed pack with the animations is private and has not been tried on a phone yet. See `QUESTION_ANIMATIONS.md` |
| 5b++ | Exam ends at the mistake limit (B: 3rd, A1: 5th) | ✅ Merged (PR #13, `f805629`); not tried on a phone yet |
| 7 (part) | Rated duels, requested early by the PO | ✅ Merged (PR #17), with bot opponents. Tested locally, including the app code against a running server; not tried on a phone. Real players need a public server |
| 5b++ | Keywords section ("Kalit soʻzlar") | ✅ Merged (PR #14, `f7295dd`). No instructor check, so hidden in staging and production; not run on a phone yet (`KEYWORDS.md`) |
| 5c | App improvements from the PO's 2026-12-27 brief (4 stages) | ✅ All four stages merged (PR #15 `3ca16e4`, PR #16 `45e5042`, PR #18 `489aa4e`, PR #19 `2ebee9e`); not checked on a real phone yet |
| 5d | Signing in opens the full app; limited guest access | ✅ Merged (PR #20); off in dev builds, not tried on a phone |
| 6 | AI instructor and verified knowledge base | ⏸ Deferred until after the MVP (PO decision 2026-12-27); work kept in unmerged PR #7 |
| 7 | Interactive traffic scenarios and gamification | ⏸ Not started |
| 8 | Premium billing and monetization | ⏸ Not started |
| 9 | Driving school administration | ⏸ Deferred (D-10) |
| 10 | Security, performance and release preparation | ⏸ Not started |

## Phase 5d detail — signing in for the full app (PO decision 2026-12-28)

A guest keeps the first 3 topics and first 3 tickets, own statistics and settings; the rest opens after signing in from Profil (`PRD.md` D-13, FR-OFF-2). On in staging and production builds, off in dev builds until a public server exists.

Test results (local, 2026-12-28): Flutter analyze 0 issues. First full run (golden, unit and widget tests): 5 failures, all expected from the new rule: 4 Profil goldens with the guest text, and a test that opened a now locked screen in a production build. The goldens were regenerated (Home, Oʻqish and Profil show locks), the test now uses an open screen, 7 guest goldens and 3 large-text tests were added, and every golden test and both changed widget files passed when re-run. No backend change. After merging main (keywords, duels; both locked for guests, bot duels included): 680 unit and widget tests passed; 77 of 82 goldens passed and the other 5 (4 Profil goldens with the locked duel tile, the bot level sheet with its shorter text) were regenerated and passed.

Known limitations: not tried on a phone; a real Telegram login on a phone has never been run, and it needs the public server. Until both work, a staging or production build locks almost everything. The rule is enforced in the app only (`SECURITY.md` §8). The App Store and Google Play rules on mandatory sign-in must be checked before submission.

## Phase 5c detail — app improvements (plan approved by the PO on 2026-12-28)

| Stage | Content | Status |
|---|---|---|
| 1 | Vibration and its setting, shake on a wrong answer, clear progress (device and server) | ✅ Merged (PR #15, `3ca16e4`) |
| 2 | Home: overall ring and topic percentages, stale "in development" card removed; exam result: list of wrong questions | ✅ Merged (PR #16, `45e5042`) |
| 3 | Numbers on the statistics bars, 200 % text test on a small screen, Flutter 3.50.4 | ✅ Merged (PR #18, `489aa4e`) |
| 4 | Traffic signs: search and the signs of Annex 1 with our own drawings (the real question pack has no signs yet) | ✅ Merged (PR #19, `2ebee9e`): 254 of 297 signs, none reviewed by an instructor |

Stage 1 test results (local, 2026-12-28): backend 340 passed, ruff clean, no missing migrations; Flutter analyze 0 issues, 605 tests passed (full run: 600 of 604; the other 4 were the Profil goldens showing the new rows, regenerated; 1 golden test added after it).

Stage 2 test results (local, 2026-12-28): Flutter analyze 0 issues. Full run: 599 of 606 passed; the other 7 were 6 goldens of the changed screens and a test that expected no percentage on Home. The goldens were regenerated, the test now expects 0 % before any answer, 2 golden tests were added, and all of these passed when re-run. No backend change.

Stage 3 test results (local, Flutter 3.50.4, 2026-12-28): Flutter analyze 0 issues; 670 of 670 tests passed after the statistics golden was regenerated for the new numbers. 60 of these tests are new: every main screen, a practice question, the exam and its result at 320 × 568 dp with 200 % text in three languages. They found overflows on the splash, tickets, statistics, plan, placement, empty-state and exam-result screens; all are fixed. No backend change.

Stage 3 limitations: with 200 % text, titles, the bottom bar, the exam timer and the exam buttons grow less than body text (`PgTextScale`), because full size does not fit 320 dp; long screen titles are still shortened with "…". Not checked on a real phone.

Stage 4 test results (local, 2026-12-28): backend 346 passed, ruff clean, no missing migrations; Flutter analyze 0 issues, 679 of 679 tests passed after the signs golden was regenerated for the search field and the numbers. One new test opens each of the 254 drawings with the app's own SVG reader.

Stage 4 limitations: 43 signs have no picture; texts, Russian translation and drawings are not checked by an instructor; the real question pack does not contain the signs until a new pack is built and signed; not checked on a real phone (`docs/ROAD_SIGNS.md`).

Stage 1 limitations: vibration not felt on a real phone yet; clearing an account is tested against the real server code and, on the app side, a fake server, not with a signed-in phone; a signed-in device that is offline clears the server at its next sync.

## Phase 0 detail

| Item | Status |
|---|---|
| Environment inspection | ✅ Done (`ENVIRONMENT.md`) |
| PRD, MVP vs future scope | ✅ Drafted |
| Architecture, DB schema, API spec | ✅ Drafted |
| Security requirements, threat model | ✅ Drafted |
| Design system from approved reference | ✅ Drafted; 7 open design questions (`DESIGN_SYSTEM.md §10`) |
| Monetization, content policy, deployment, test plan, roadmap | ✅ Drafted |
| PO decisions | ✅ D-01…D-12, D-M3, D-DS-1…7 recorded; D-M4/M5 deferred; O-01…O-09 open (`PRD.md §8.1`) |
| Architecture corrections 1–10 | ✅ Applied (2026-12-11) |
| Legal sources verified on lex.uz | ✅ `LEGAL_REFERENCES.md` |
| Competitive upgrade (analysis, feature matrix, 24 advantages, new module docs) | ✅ Accepted as planning baseline (O-12) |
| Final product decisions O-09…O-12, lean budget, 8 final corrections | ✅ Applied 2026-12-11 |
| Budget | $0 spent of $200 target (`BUDGET.md`) |

## Phase 1 detail (2026-12-11)

| Item | Status |
|---|---|
| Flutter 3.50.3 app `uz.pravago.app`, flavours dev/staging/prod | ✅ |
| Riverpod, GoRouter, Drift (settings), Dio (HTTPS-only outside dev), secure storage | ✅ (Dio and secure storage wired, not yet used: no API calls in Phase 1) |
| Design tokens + light/dark/system themes, Inter, original illustrations and icon | ✅ |
| Splash, language, onboarding, category, Home, Oʻqish, Statistika, Profil | ✅ (learning features shown as "Tez kunda") |
| uz Latin / uz Cyrillic / ru with runtime switching | ✅ |
| Dev component gallery with `[SYNTHETIC]` data (dev flavour only) | ✅ |
| Tests: unit, widget, accessibility, 22 goldens | ✅ 90 passed locally |
| Django + DRF, PostgreSQL, Redis, health live/ready, structlog, Docker Compose | ✅ 13 backend tests passed locally |
| CI: format, analyze, tests, ruff, pytest, gitleaks, OSV, pip-audit, debug APK artifact | ✅ workflows added; results in the PR |

## Phase 2 detail (2026-12-15)

| Acceptance criterion (ROADMAP) | Status | Evidence |
|---|---|---|
| Importer rejects every CONTENT_POLICY §5 case, a test per rule | ✅ | `backend/apps/content/tests/test_importer.py` (46 tests) |
| Production-channel pack with synthetic content fails | ✅ | `test_packs.py::test_production_pack_with_synthetic_content_is_refused` + DB check constraint + CI check that the prod APK has no bundled pack |
| Tampered (1 byte), rollback, expired, revoked key, wrong channel | ✅ | Python `test_packs.py`; Dart `content_pack_service_test.dart`; shared vectors `mobile/test/fixtures/pack_vectors.json` (20 cases, both verifiers agree) |
| Attempts reference immutable revisions; editing a published question creates a new revision | ✅ | `test_workflow.py` (ORM + PostgreSQL triggers); `practice_session_test.dart` |
| All test modes work in airplane mode | ✅ (widget-level) | `test/widget/practice_flow_test.dart`: API client fails every request; topic test, mistakes, tickets, signs pass. Not yet run on a physical device |
| Question transition ≤ 100 ms p95 on reference device | ⏳ Pending | Needs a profile trace on the Galaxy S25 Ultra / low-end emulator; questions are preloaded so the transition does no I/O |

Other Phase 2 work: Django Admin CMS (draft-only editing, submit/approve/publish/new-revision actions, reviewer ≠ author), Ed25519 two-tier signing, management commands (`content_keys`, `import_content`, `build_content_pack`, `build_revocation_list`, `make_pack_vectors`), synthetic fixture generator (220 questions, 11 topics, 3 scripts, 46 SVG images, 24 synthetic signs, 10 B + 1 A1 tickets), Dart verifier + pack service + Drift content DB, attempts table (UUIDv7), screens: topics, tickets, mistakes, signs, sign detail, quiz with feedback and result.

Test results (local, 2026-12-15): backend 112 passed, ruff clean, pip-audit clean; Flutter analyze 0 issues, 155 tests passed (33 goldens).

## Phase 3 detail (2026-12-15)

| Acceptance criterion (ROADMAP) | Status | Evidence |
|---|---|---|
| Simulator honours every ExamConfig parameter; B 18/20 pass, 17/20 fail; A1 16/20 pass, 15/20 fail; time-out at 1500 s; timer correct across backgrounding | ✅ | `mobile/test/unit/exam_session_test.dart` (parameterized, fake clock; backgrounding = clock advanced with no ticks); `test/widget/exam_flow_test.dart` (offline B exam, time-out, confirm mode); config values from the pack: `content_repository_test.dart`; backend `test_exam_config.py` |
| A category without an approved config cannot start a simulation | ✅ | `exam_flow_test.dart` (intro shows the reason and no start button; a direct link to `/exam` refuses too); there is no default config in code |
| Statistics match a hand-computed fixture exactly | ✅ | `test/unit/learning_stats_test.dart`; definitions in `docs/STATISTICS.md` |
| Readiness always shows the "learning estimate" label in all languages | ✅ | `exam_flow_test.dart` checks Home and Statistika in uz, uz-Cyrl, ru |

Other Phase 3 work: `ExamConfig` model (versioned, one active per category, admin read-only once approved), B and A1 v1 seeded from `LEGAL_REFERENCES.md`; content pack schema 2 ships `exam_configs`; dev pack rebuilt as version 2 (key `cpk-dev-2`). Mobile: exam intro (rules from the config, legal source, optional confirm mode), simulator (free order, question navigator, no feedback until the end, wall-clock timer, finish dialog), result (pass/fail, counts, per-question outcome and time, answer review), exam history (Drift `exam_sessions`, DB schema 3), Statistika tabs Umumiy / Mavzular / Dinamika, Home readiness card with the estimate label.

Test results (local, 2026-12-15): backend 117 passed, ruff clean; Flutter analyze 0 issues, 192 tests passed (40 goldens, 7 new).

Known limitations: timer behaviour across real Android backgrounding and the ≤ 100 ms transition trace still need a physical-device run; readiness formula is the simple Phase 3 version (replaced in Phase 4); the exam draw is spread evenly across topics because no sourced official blueprint exists yet (the config supports one); synthetic content only.

## Phase 4 detail (2026-12-15)

| Acceptance criterion (ROADMAP / SMART_LEARNING_ENGINE §6) | Status | Evidence |
|---|---|---|
| Dart and Python engines agree on 100 % of golden vectors (≥ 200) | ✅ | 250 vectors (`mobile/test/fixtures/learning_vectors.json`, generated by `python manage.py make_learning_vectors`); `test/unit/learning_vectors_test.dart` 250/250 exact; `apps/learning/tests/test_vectors.py` checks the file is current |
| Every plan task has a reason in all 3 languages | ✅ | `test/widget/learning_flow_test.dart` (uz, uz-Cyrl, ru: every task card shows a filled reason) |
| Weakest topics get ≥ 40 % of practice in days 1–5 | ✅ | `apps/learning/tests/test_simulation.py`: 120 simulated learners (40 profiles × 15/30/45 min), minimum share 50 %, mean 91 % (baseline 27 %) |
| No topic is ever locked | ✅ | No lock state exists in code; topics list and all learning entries are always tappable (`practice_flow_test.dart`) |
| Readiness hidden below data thresholds; label always present | ✅ | Engine vectors (`need_answers` / `need_exam` / `ok`); `exam_flow_test.dart` checks the label in 3 languages |
| P1 calibration | ⏭ P1 hardening | Not started (needs beta data) |

Built: Python reference engine `backend/apps/learning/engine.py` and Dart port `mobile/lib/features/learning/domain/learning_engine.dart` (SM-2 SRS with integer ease, daily review queue, topic mastery with 14-day half-life and shrinkage, repeated-mistake detection, adaptive selection with seeded jitter, starting test selection, readiness with confidence band, 14-day plan with reason codes); `LearningConfig` v1. App: Oʻquv rejasi screen (setup: minutes per day and optional exam date; today's tasks with reasons and completion; upcoming days; re-plan), home "Bugungi vazifa" card, learning-hub entries (Kunlik takrorlash, Aqlli mashq, 5 daqiqalik mashq, Chalkash savollar, Boshlangʻich test), starting test after category choice (design reference), Profil → Oʻquv rejasi, Statistika readiness from the engine with confidence range. Plan settings live in the key-value table; tasks are regenerated daily from the attempt log, so no new DB schema.

Test results (local, 2026-12-15): backend 140 passed (23 new), ruff clean, no missing migrations; Flutter analyze 0 issues, 464 tests passed (250 vectors, 9 snapshot unit tests, 8 learning-flow widget tests, 4 new goldens; 11 goldens updated).

Known limitations: P1 items deferred (see ROADMAP); readiness weights are a first hypothesis to calibrate with beta data; "fast answer" uses a fixed 15 s threshold because per-question median times need server data (Phase 5); the plan is per device (sync in Phase 5); no physical-device run yet; synthetic content only.

## Phase 5 detail (2026-12-16, sign-in changed to Telegram on 2026-12-17)

**2026-12-17 change (PO decision):** no SMS provider. Sign-in is the free "Log In With Telegram" (OpenID Connect + PKCE, verified phone from Telegram); SMS OTP code, models and settings were removed. Flow, threat notes and the PO's one-time @BotFather setup: `docs/TELEGRAM_LOGIN.md`.

| Acceptance criterion (ROADMAP) | Status | Evidence |
|---|---|---|
| Authz matrix covers every endpoint × role; 0 failures | ✅ | `backend/apps/core/tests/test_authz_matrix.py`: 18 endpoint/method pairs × 5 roles (anonymous, guest, learner, learner pending deletion, staff session); a test fails if a new endpoint is missing from the matrix or relies on default permission/authentication classes |
| Token reuse detection; login limits enforced | ✅ | `apps/accounts/tests/test_auth.py`: reuse of a rotated refresh token revokes the family (other devices unaffected), expired/tampered/`alg=none`/HS256/foreign-key JWTs rejected; Telegram login: single-use and expiring `state`, binding verifier required, nonce/issuer/audience/expiry/algorithm checks on the ID token (local RSA/EC keys), PKCE S256 in the authorization URL, per-IP limits on start and complete |
| Two devices sync without loss or duplication; replay is a no-op; same id + other payload → 409 | ✅ | `apps/learning/tests/test_sync.py` (API level), `test_sync_concurrency.py` (two real concurrent batches on PostgreSQL), app side `mobile/test/unit/sync_service_test.dart` (two devices with their own databases) |
| Release gate G1 items owned by Phases 1–5 | 🟡 Partly | Done: login limits, JWT expiry, refresh rotation + reuse detection, authz matrix, rate limits on login/sync, log redaction tests, in-app account deletion (Telegram re-auth, 7-day grace, purge job) and JSON export, append-only audit log, `check --deploy` settings guards (fake login provider refused). Open: privacy policy/terms, D-06 hosting, encrypted backups + restore test, ZAP on staging — all need staging/vendors |
| p95 ≤ 300 ms at 200 RPS on staging (k6) | ⏳ Blocked | No staging server (VPS not approved, `BUDGET.md`). Indicative local run: p95 15 ms (pull), 31 ms (push), 13 ms (summary) at 200 RPS, 0 errors — `docs/reports/PHASE5_LOAD_TEST.md` |
| OWASP ZAP baseline: no High findings | ⏳ Blocked | Needs staging; Docker is not available in the cloud container either |

Built — backend: `accounts` (custom user: guest / Telegram account / staff; devices; Telegram OIDC login with server-side PKCE and app binding; EdDSA access JWT with `kid`; opaque rotating refresh tokens; guest → account merge; logout; deletion with Telegram re-auth, grace period and `purge_deleted_accounts`; JSON export; FCM token registration), `learning` sync (`sync_ingested_event` idempotency in one transaction, per-user gap-free cursor, server-side correctness, exam pass recomputed from the server config, LWW settings, pull, progress summary, `Idempotency-Key` replay cache, constant-query batch ingest), `audit` (append-only trigger), `notifications` (reminder planner + `send_study_reminders`; sender disabled), RFC 9457 errors, Redis rate limits, structlog redaction, OpenAPI 3.1 committed (`backend/openapi/schema.yaml`, drift test). Mobile: "Telegram orqali kirish" sign-in screen (flutter_web_auth_2, redirect `<applicationId>://telegram-login`), Profil → Hisob (sync status, sync now, sign out, delete account), secure token storage, single-flight refresh, outbox sync (DB schema 4) on start, resume and sign-in, canonical JSON hashes shared with Python (`sync_vectors.json`).

Test results (local, 2026-12-17, after the Telegram change): backend 259 passed, ruff clean, no missing migrations, OpenAPI valid and current; Flutter analyze 0 issues, 498 tests passed (449 + 49 goldens; sign-in goldens updated, `sign_in_unavailable_light` added, the SMS code-step golden removed). Earlier run (2026-12-16): backend 243 passed, ruff clean, no missing migrations, pip-audit clean, OpenAPI valid; Flutter analyze 0 issues, 494 tests passed (account flow widget tests in uz/ru, sync unit tests, v3→v4 migration, 5 new goldens, 4 profile goldens updated); gitleaks clean on the branch commits (one reviewed false positive added to `.gitleaksignore`).

Phone run (2026-12-18, Galaxy S25 Ultra over ADB, LAN server on the PO's PC, guest mode): no crashes or ANRs, cold start 1.0–1.2 s. Five UI findings fixed in this PR with the PO's approval (clipped exam texts, hidden start button, quiz close without confirmation, wrong close label after the exam, dark status-bar icons on the home header). Two design additions (values on statistics charts, "100 answers needed" hint on the home readiness card) wait for the PO's design approval. After the fixes: Flutter analyze 0 issues, 499 tests passed (exam goldens updated, one new widget test).

Known limitations: real-device Telegram login and sync not exercised yet (the PO tested as a guest); performance and memory still to be measured on a release build and a low-end phone; the Telegram bot is not created yet (staging/production answer `503 telegram_unavailable` until the PO's @BotFather setup); no real-device login with the real bot yet; redirect uses a custom scheme (App Links later); push reminders are planned server-side but not delivered (needs the PO's Firebase project); no staging deployment, k6-on-staging or ZAP run; sync works only against a server whose content database matches the pack's ids (the bundled dev pack was built from a database that no longer exists, so a fresh local server refuses those answers as `unknown_revision` — they stay on the device); after sign-out the local history stays on the device and is not re-uploaded; staff/admin API, 2FA and Play Integrity are later phases.

## What exists in code
- `mobile/` Flutter app with offline topic tests, tickets, mistakes review, signs, exam simulator (B, A1), adaptive learning (study plan, daily review, smart and 5-minute practice, starting test) and statistics from a signed content pack (synthetic content in dev only; staging/prod have no trusted root key yet and show "no content").
- `backend/` Django with health endpoints, the content app (CMS, importer, pack builder), the learning engine reference, accounts (Telegram login + JWT), sync, audit and notifications apps; OpenAPI at `backend/openapi/schema.yaml`. No public content-pack download API yet.
- `infra/docker-compose.yml` local stack; `.github/workflows/` CI.

## Open blockers
- Staging/production content root keys do not exist yet (offline key ceremony, ARCHITECTURE §4.3.2); until then those builds accept no pack.
- Real (non-synthetic) content and its licence (O-05) — needed before any beta.
- Application ID `uz.pravago.app` approved (O-07); availability on Google Play to be checked before public release. Physical device: Galaxy S25 Ultra; low-end testing on an emulator first (O-08).
- Original/partner content and starter-pack approval (O-05) — critical path for the closed beta.
- Legal (O-06a), store payouts (O-06b), beta infrastructure and vendors (O-06c, O-01), Play account (O-13) — see `PRD.md §8.1`.
- Phase 5 staging items (VPS + domain, Firebase project) need PO decisions (`BUDGET.md`); the Telegram bot needs the PO's one-time @BotFather setup (`TELEGRAM_LOGIN.md` §3).
- Android SDK cannot be installed in the cloud container (`dl.google.com` blocked); APKs are built in GitHub Actions.

## Phase 5b detail (2026-12-27)

**PO decision (2026-12-27):** the AI instructor is added in a later phase; finish the MVP first. A check of the code against the P0 list showed that several Phase 2 features marked P0 had never been built. This phase builds them.

| Acceptance criterion (ROADMAP) | Status | Evidence |
|---|---|---|
| Marathon: every question once, resumable, restartable | ✅ | `mobile/test/unit/practice_modes_test.dart`, `test/widget/practice_modes_flow_test.dart` |
| Saved questions offline and synced, removals included | ✅ | Same files (two devices); server: `apps/learning/tests/test_sync.py` |
| Search gives the same questions in 3 scripts, offline | ✅ | `test/unit/search_test.dart`; shared vectors `search_vectors.json` (Python and Dart); `apps/content/tests/test_search.py` |
| Content updates: only genuine newer packs are used | ✅ | `test/unit/content_updater_test.dart` (tampered, foreign key, changed on disk, longer than announced, over the limits, offline, revoked, replayed revocation list); `apps/content/tests/test_pack_api.py`. Also run once by hand: the app code downloaded and opened dev pack v3 from a local Django server |
| Topic test of 10 / 20 / all; every wrong option explained; source sheet | ✅ | `practice_modes_flow_test.dart`, `practice_flow_test.dart` |
| Privacy policy and beta terms published | 🟡 Drafts only | `docs/legal/` (uz, ru): placeholders and legal review open |
| Gate G1 | ⛔ Blocked | Needs real content, a server and domain, legal review, backups + restore test, ZAP, the root-key ceremony |

Test results (local, 2026-12-27): backend 282 passed, ruff clean, no missing migrations, OpenAPI valid; Flutter analyze 0 issues, 553 tests passed (498 unit and widget + 55 goldens). gitleaks: 1 finding in the branch commits, the public key certificate of the dev pack, reviewed and added to `.gitleaksignore`.

Goldens: 6 new; learn and quiz changed (search icon, bookmark, new links under the explanation); exam and statistics changed only because the synthetic questions got stable ids, so other questions are drawn.

Known limitations:
- Nothing in this phase was run on a phone yet; search speed on a low-end device is not measured. The Telegram login and sync phone test is still open from Phase 5.
- Content is still synthetic. Staging and production embed no root key, so those builds show "no content".
- Reading the rules text inside the app (P0) is not built: it needs the text and permission to republish it (O-06a). The monthly rule-update check is a manual editorial task.
- Search matches word beginnings; it does not correct typing errors.
- Push reminders wait for the Firebase project; product analytics and crash reports are not built.
- The app DB of learners is unchanged (schema 4). Dev installs that synced answers for pack v2 keep them locally, but a server re-imported with the new stable ids does not know those old revisions.

## Partner question bank import (2026-12-28)

| Item | Status | Evidence |
|---|---|---|
| Permission recorded with date and limits | ✅ | `CONTENT_POLICY.md` §3.1 |
| Bank converted and imported as drafts | ✅ Local PostgreSQL only: 1,385 questions, 139 tickets, 864 images, 0 rejected | `QUESTION_BANK_IMPORT.md` |
| Nothing from the bank in Git | ✅ | public repository; content in the project's private files |
| Unfinished items cannot be published | ✅ | `backend/apps/content/tests/test_question_bank.py` |
| WebP pictures in practice and exam | ✅ widget tests; not yet seen on a phone with real questions | `mobile/test/widget/question_image_test.dart` |
| Comparison with the Traffic Rules text | ✅ Desk check with AI help, one pass; not an instructor check: 1,205 confirmed, 54 conflict, 126 unconfirmed of 1,385. PO decisions on the 180 listed items pending | `QUESTION_BANK_IMPORT.md` |
| Alt text for 864 images, Uzbek Cyrillic and Russian review, topics confirmed | ⏳ Not done | |
| Instructor review and approval | ⏳ Not done; required before any item is published | `CONTENT_POLICY.md` §4 |

## Rated duels (2026-12-28)

| Item | Status | Evidence |
|---|---|---|
| Matchmaking by rating; no shared seat under simultaneous searches | ✅ | `backend/apps/arena/tests/test_duels.py` (real PostgreSQL, 6 threads) |
| Server decides questions, clock, score and rating | ✅ | same file: wrong position, changed answer, foreign option, client score, late answer, strangers |
| Elo rating, preliminary phase, floor | ✅ | `test_rating.py` |
| Play without a live opponent (48 h), expiry, no discarding of bad runs | ✅ | `test_duels.py` |
| Account erasure and export include duels | ✅ | `test_duels.py` |
| App: search, countdown, play, reconnect, resign, result, review, table; 200 % text in 3 languages | ✅ | `mobile/test/widget/duel_flow_test.dart`, 7 new goldens |
| Bot opponents, offline and unrated (PO request) | ✅ | `mobile/test/unit/bot_duel_test.dart`, `duel_flow_test.dart`, 3 new goldens |
| App code against the real server | ✅ One full live duel against `duel_dev_opponent`, run by hand on a local machine | not part of CI |
| On a phone; two phones at once; load test of polling | ⏳ Not done | |

Test results (local, 2026-12-28, after merging `main` with PRs #15, #16, #18 and #19): backend 388 passed, ruff clean, no missing migrations, OpenAPI current; Flutter 3.50.4 analyze 0 issues, 700 tests passed. With the bot opponents (app only, backend unchanged): analyze 0 issues, 716 passed (645 unit and widget, 71 golden). After merging `main` with PR #14: analyze 0 issues, 741 passed.

Known limitations: needs a public server, Telegram sign-in and other learners before rated duels are useful outside testing; bot duels work without them. The right answers are in the offline pack, so a modified app can cheat (`DUELS.md` §6). No friend invitations, no push message when a waiting duel is finished.

## Keywords section (2026-12-28)

| Item | Status | Evidence |
|---|---|---|
| 53 cards in 3 languages, each with its rule clause | ✅ | `mobile/test/unit/keywords_test.dart` |
| Topic filter, memorising mode, progress kept on the device, offline | ✅ | `mobile/test/widget/keywords_flow_test.dart` |
| Hidden in production until an instructor approves the cards | ✅ | same file |
| Instructor check; human review of the Uzbek Cyrillic and Russian texts | ⏳ Not done | `KEYWORDS.md` |
| Phone run | ⏳ Not done | |

Test results (local, 2026-12-28): Flutter 3.50.4, analyze 0 issues, 704 of 704 tests passed after merging `main` with PRs #13, #15, #16, #18 and #19 (25 new, 4 of them goldens; 6 open the section and run the memorising mode with 200 % text on a 320 dp phone in three languages). The backend is unchanged and its tests were not run. Security: the section reads one bundled file, sends nothing over the network and stores only card ids.
