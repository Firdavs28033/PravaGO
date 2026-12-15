# Progress

Last updated: 2026-12-15 (Phase 4).

| Phase | Name | Status |
|---|---|---|
| 0 | Product requirements and architecture | ✅ Merged (PR #1, `bda65eb`) |
| 1 | Project foundation and design system | ✅ Merged (PR #2, `f623041`) |
| 2 | Question database and offline test engine | ✅ Merged (PR #3, `0ce4e3b`) |
| 3 | Examination simulator and progress analytics | ✅ Merged (PR #4, `9fcbecd`) |
| 4 | Adaptive learning and personalized study plans | 🟡 **Implemented on `claude/project-thread-6fqrgd` — awaiting PO review and merge approval** |
| 5 | Backend, authentication and synchronization | ⏸ Not started |
| 6 | AI instructor and verified knowledge base | ⏸ Not started |
| 7 | Interactive traffic scenarios and gamification | ⏸ Not started |
| 8 | Premium billing and monetization | ⏸ Not started |
| 9 | Driving school administration | ⏸ Deferred (D-10) |
| 10 | Security, performance and release preparation | ⏸ Not started |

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

## What exists in code
- `mobile/` Flutter app with offline topic tests, tickets, mistakes review, signs, exam simulator (B, A1), adaptive learning (study plan, daily review, smart and 5-minute practice, starting test) and statistics from a signed content pack (synthetic content in dev only; staging/prod have no trusted root key yet and show "no content").
- `backend/` Django with health endpoints, the content app (CMS, importer, pack builder) and the learning engine reference (`apps/learning`). No public content API yet (Phase 5).
- `infra/docker-compose.yml` local stack; `.github/workflows/` CI.

## Open blockers
- Staging/production content root keys do not exist yet (offline key ceremony, ARCHITECTURE §4.3.2); until then those builds accept no pack.
- Real (non-synthetic) content and its licence (O-05) — needed before any beta.
- Application ID `uz.pravago.app` approved (O-07); availability on Google Play to be checked before public release. Physical device: Galaxy S25 Ultra; low-end testing on an emulator first (O-08).
- Original/partner content and starter-pack approval (O-05) — critical path for the closed beta.
- Legal (O-06a), store payouts (O-06b), beta infrastructure and vendors (O-06c, O-01), Play account (O-13) — see `PRD.md §8.1`.
- Android SDK cannot be installed in the cloud container (`dl.google.com` blocked); APKs are built in GitHub Actions.
