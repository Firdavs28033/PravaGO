# Changelog

All notable changes to this project are documented here. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versioning: [SemVer](https://semver.org/).

## [Unreleased]

### Changed — signing in opens the full app (2026-12-28)
- Applies to the new keywords and duel sections too, bot duels included.
- PO decision: a guest keeps the first 3 topics and the first 3 tickets of the category (plus own statistics and settings); every other section opens after signing in from Profil. Locked items show a lock and lead to a short explanation with a button to Profil. Guest results are kept and move to the account.
- Signed in, everything keeps working offline; a session that ends never interrupts a running test. New guests skip the starting test after onboarding.
- On in staging and production builds, off in dev builds until a public server exists (`--dart-define=PRAVAGO_GUEST_LIMITS=true` turns it on).

### Added — rated duels (2026-12-28)
- Two learners answer the same 10 questions in 5 minutes; the server matches them by rating, scores the duel and moves both Elo ratings. Live duels show both scores; without a live opponent a learner plays at once and the opponent can follow within 48 hours. Rating table, history and answer review (`docs/DUELS.md`).
- Backend app `arena`, `/api/v1/arena/*`, commands `settle_duels` (cron) and `duel_dev_opponent` (development only). Duels are part of the personal-data export and of account erasure.
- App: "Duel" in Profil. Answers vibrate and shake as in practice. Needs a Telegram account and a connection; everything else stays offline.
- Other players see a generated nickname, never the Telegram name or number.
- Bot opponents in three levels, always labelled as bots: played on the phone without a connection, never rated (`docs/DUELS.md` §2.1).

### Added — keywords section (2026-12-28)
- Oʻqish → Kalit soʻzlar: 53 memory cards with a short key, meaning, memory hook and rule clause, filtered by 7 topics, in three languages, offline; a memorising mode where forgotten cards come back (`docs/KEYWORDS.md`).
- The cards are compared with the rules text but not checked by an instructor, so staging and production hide the section.

### Added — road signs with search (2026-12-28)
- Yoʻl belgilari: search by name or number, the number on every tile and on the sign's page, a heading for additional plates, and a page that explains why there are no signs yet.
- 254 of the 297 signs of YHQ Annex 1 as our own drawings with texts in three languages, ready to import. 43 are left out because their official picture is not confirmed. **None is checked by an instructor yet**, so they go into dev packs only (`docs/ROAD_SIGNS.md`).
- Server: `Sign.reviewed` (migration `content.0008`). Packs for staging, beta and production take reviewed signs only; a changed sign must be reviewed again.

### Added — numbers on the statistics charts (2026-12-28)
- Statistika → Dinamika: every bar shows its value (answers per day, accuracy in %). A day without answers stays empty.

### Fixed — large system text on small phones (2026-12-28)
- No cut or overflowing content at 320 × 568 dp with 200 % text: splash, tickets, statistics tabs and ring, study plan, placement test, empty states, exam buttons and result. Tested in three languages (`test/widget/large_text_test.dart`). The normal text size looks as before.

### Changed
- Flutter 3.50.3 → 3.50.4 (Dart 3.14.4).

### Added — topic progress on Home and wrong questions in the exam result (2026-12-28)
- Home: a "Mavzular" card under "Bugungi vazifa" with an overall progress ring and the percentage of every topic; tapping a topic starts its test. The readiness card is unchanged (`docs/STATISTICS.md`).
- Exam result: a "Xato savollar" list; each entry opens the answer review.

### Removed
- Home: the outdated "Ilova ishlab chiqilmoqda" notice.

### Added — practice effects and clear progress (2026-12-28)
- Practice: a light vibration after a correct answer (Profil → Sozlamalar → "Tebranish", on by default) and a short sideways shake of the chosen option after a wrong one. No shake with reduced motion; neither happens in the exam, so it reveals nothing.
- Profil → "Progressni tozalash": after a confirmation erases answers, exam results, study plans and the marathon run. Saved questions and settings stay. Signed in, the account and the other devices are cleared through sync; a guest's reset stays on the device and never touches an account.
- Sync: new setting key `progress.reset` (`docs/API_SPECIFICATION.md` §2.3). **Update the server before the app:** an older server rejects it and keeps the history.

### Added — animated explanations (2026-12-28)
- After an answer the question's picture is replaced by an animated scene that starts by itself: pause, seek, replay, direction chips, and a switch back to the original picture. In the exam it is only in the answer review. Questions without an animation, the design, scoring and saved attempts are unchanged. Works offline (`docs/QUESTION_ANIMATIONS.md`).
- `build_content_pack --animations`: scenes are matched by permanent question code and left out when the question or its right answer has changed. Dev channel only.
- Content pack schema 5 (`animations`, `animation_sprites`). Schema 4 packs still open; an app built before this change refuses schema 5 packs.

### Fixed — dev APK over a USB cable (2026-12-28)
- `mobile.yml`: a dev APK built for `127.0.0.1` (phone reaches the computer through `adb reverse`) no longer lists that host twice in the network security config, which Android refuses.

### Added — private preview of real questions (2026-12-28)
- `build_content_pack --preview`: a dev-channel pack of real questions that agree with the traffic rules but have no instructor review. Staging, beta and production refuse such packs (builder, DB constraint, Python and Dart verifiers).
- App: a note on every content screen and a "Tekshiruv" row in the question source sheet say whether an instructor checked the question; pictures without a description are announced to screen readers.
- Content pack schema 4 (`questions.review`, manifest `contains_unreviewed`); dev pack v4 (`root-dev-3`, `cpk-dev-4`). An app build made before this change cannot open the new packs, and the other way round.

### Changed — the exam ends at the mistake limit (2026-12-28)
- The exam simulator stops with a fail at the first mistake that makes a pass impossible: the 3rd in category B, the 5th in A1 (`max_incorrect + 1` of the category's `ExamConfig`). Both confirm modes; skipped questions are not mistakes while the exam runs. The rule is shown before the start, the reason on the result screen and in the history.
- New `end_reason` value `mistakeLimit` in stored and synced exam sessions. **Update the server before the app:** an older server rejects these sessions.
- Readiness formula input: a stopped exam counts with its accuracy so far projected to a full exam, not with its raw number of correct answers (`docs/STATISTICS.md`). The engine and its vectors are unchanged.

### Docs — partner question bank compared with the Traffic Rules (2026-12-28)
- Result of the desk check recorded: 1,205 confirmed, 54 conflict, 126 unconfirmed of 1,385. Not an instructor's check; the items stay unreviewed drafts.
- `docs/PROGRESS.md`: PR #9 marked as merged (`69f9cbe`).

### Added — partner question bank import (2026-12-28)
- `convert_question_bank` turns the licensed Complexprogrammer.uz bank into an import file: Uzbek apostrophes corrected, Uzbek Cyrillic transliterated, the partner's Russian kept only where the Uzbek was not edited, images checked to be WebP at most 960 px wide. The bank itself is not in this repository (`docs/QUESTION_BANK_IMPORT.md`).
- `import_content --drafts` accepts unfinished items as drafts; `rules_check` on every revision, shown and filterable in the CMS.
- App: WebP question pictures (whole picture, decoded at display size); SVG scenes are unchanged.
- Permission record in `docs/CONTENT_POLICY.md` §3.1.

### Changed — partner question bank import
- Submitting a revision for review now also refuses missing alt text, text lint errors, an invalid licence and a conflict with the traffic rules.
- Two questions with the same words but different pictures are no longer treated as duplicates.
- Imports of real content are owned by the `content-importer` account, not `synthetic-importer`.

### Added — Phase 5b MVP completion without AI (2026-12-27)
- Mobile: marathon (all questions once, 50 per leg, resumable), saved questions (bookmark, list, practice, sync), offline search over questions and signs in Uzbek Latin, Uzbek Cyrillic and Russian, topic tests of 10/20/all questions, explanations of the other wrong options, question source and rule sheet.
- Content updates without an app release: `GET /content/packs/latest`, `/content/packs/revocations`, `/content/packs/{channel}/{version}/file`; the app verifies, stages and activates packs at the next start; manual check in Profil; command `register_content_pack`.
- Content pack schema 3 (`sources`, rule document titles, FTS5 `search`); dev pack v3 (`root-dev-2`, `cpk-dev-3`).
- Drafts of the privacy policy and closed-beta terms in uz and ru (`docs/legal/`), not reviewed by a lawyer.

### Changed — Phase 5b
- PO decision: the AI instructor moves out of the MVP (ROADMAP, PRD, FEATURE_MATRIX, SECURITY §15).
- Synthetic fixtures have stable ids, so a fresh dev server knows the bundled pack's questions.
- LEGAL_REFERENCES: the personal-data law changed in March 2026; hosting abroad may be possible (to be confirmed by counsel).

### Fixed — findings from the first phone run (2026-12-18, PO approved items 1–5)
- Exam screen: short "Imtihon" app-bar title; bottom button labels wrap to two lines instead of being cut; the close button after the exam is labelled "Yopish" (it no longer says "finish exam").
- Exam intro: "Imtihonni boshlash" is pinned above the navigation bar, always fully visible.
- Topic tests and tickets: closing (X or system back) after answering at least one question asks for confirmation; answers stay saved.
- Home: light status-bar icons over the purple header.
- New strings in uz, uz-Cyrl, ru; exam goldens updated; widget test for the quiz leave confirmation.
- CI: test APKs are signed with a shared debug keystore from the `ANDROID_DEBUG_KEYSTORE_B64` secret, so new builds update the installed app.

### Changed — Phase 5 sign-in: Telegram instead of SMS (2026-12-17, PO decision)
- Backend: `POST /auth/telegram/start` and `/auth/telegram/complete` ("Log In With Telegram", OpenID Connect authorization code + PKCE; ID token verified against Telegram's JWKS; single-use 10-minute `state`; app binding verifier), `POST /me/deletion/telegram` + `POST /me/deletion {state, code, binding_verifier}` for deletion re-authentication. Accounts keyed by `telegram_sub`; phone taken from Telegram's verified claim. Providers `telegram` / `disabled` / `fake` (fake refused in production).
- Removed: SMS OTP endpoints (`/auth/otp/*`, `/me/deletion/otp`), `OtpChallenge`, SMS providers, `OTP_PEPPER`, `SMS_PROVIDER`.
- Mobile: one-button "Telegram orqali kirish" screen, Telegram confirmation for account deletion, `flutter_web_auth_2` with the `<applicationId>://telegram-login` redirect; profile shows "Telegram hisobi" when no number is shared. Strings in uz, uz-Cyrl, ru.
- Docs: new `docs/TELEGRAM_LOGIN.md` (flow and @BotFather setup); API, security, threat model, schema, deployment and budget updated.

### Added — Phase 5 backend, authentication and synchronization (2026-12-16)
- Backend `accounts`: custom user model (guest, phone account, staff), devices, OTP sign-in (6 digits, 5 min, 5 attempts, HMAC-hashed, uniform responses, +998 only), EdDSA access JWT (15 min, `kid` rotation), opaque refresh tokens rotated on every use with family revocation on reuse, guest → account merge, logout, account deletion with OTP re-auth + 7-day grace + purge command, JSON data export, FCM token registration.
- Backend sync: `POST /sync/events` (≤ 500 events, one transaction, accepted/duplicate/conflict/rejected per event, 409 on a reused id with another payload, `Idempotency-Key` replay), `GET /sync/state` (per-user cursor), `GET /progress/summary`; correctness and exam pass computed server-side.
- Backend platform: append-only audit log, RFC 9457 problem details, Redis rate limits, log redaction of phones/codes/tokens, OpenAPI 3.1 schema committed with a drift test, reminder planner (`send_study_reminders`, sender disabled until Firebase exists), `jwt_keygen`, `make_sync_vectors`.
- Mobile: sign-in screen (phone → SMS code), Profil → Hisob section (sync status, sync now, sign out, delete account), secure token store, automatic token refresh, outbox sync on start/resume/sign-in, plan settings synced last-writer-wins.
- Tests: authz matrix, token reuse, OTP limits, two-device and concurrent sync (backend 243); sync service, migration, account widget flows and goldens (Flutter 494). `infra/load/k6_sync.js` and a local load-test report.

### Changed — Phase 5
- App DB schema 4: `sync_state` on attempts and exam sessions, new `pending_settings` table (existing history becomes pending upload).
- Profil header: guests see a "Kirish" button and an updated hint; signed-in users see their number. Profile goldens updated (uz, uz-Cyrl, ru, dark).
- `docs/PROGRESS.md`: Phase 4 marked merged (PR #5, `adb61e8`).

### Added — Phase 4 adaptive learning and study plans (2026-12-15)
- Learning engine (`LearningConfig` v1) in Python (`backend/apps/learning/engine.py`, reference) and Dart (`mobile/lib/features/learning/domain/learning_engine.dart`): SM-2 SRS + daily review queue, topic mastery, repeated-mistake detection, adaptive selection, starting-test selection, readiness estimate with confidence band, 14-day plan with reason codes. 250 shared golden vectors; both engines match exactly.
- Mobile: Oʻquv rejasi screen, home "Bugungi vazifa" card, learning-hub entries (daily review, smart practice, 5-minute practice, confusing questions, starting test), starting test after onboarding, Profil entry; practice modes `review`, `smart`, `quick`, `repeated`, `placement`.
- Learner simulation test for the weak-topic acceptance criterion; widget tests for plan reasons in 3 languages, starting test, home task, smart/quick practice.

### Changed — Phase 4
- Readiness now comes from the engine (SMART_LEARNING_ENGINE §3.8): hidden until ≥ 100 answers and ≥ 1 simulation, shown with a range; the Phase 3 placeholder formula is removed (`STATISTICS.md`).
- Onboarding: category → starting test offer (skippable) → home.
- Chip theme: selected chip = primary fill + white label (DESIGN_SYSTEM §5). Goldens for home, learn, profile and stats updated; plan and starting-test goldens added.

### Added — Phase 3 exam simulator and progress analytics (2026-12-15)
- Backend: versioned per-category `ExamConfig` (one active per category, read-only once approved); B and A1 v1 seeded from VM 408/2018 Annex 21; content pack schema 2 with an `exam_configs` table; dev pack rebuilt as version 2 (`cpk-dev-2`).
- Mobile: exam intro, simulator (free answer order, optional confirm mode, no feedback during the exam, wall-clock timer that survives backgrounding, time-out ends at the deadline), result screen with per-question outcome/time and answer review, exam history (`exam_sessions`, app DB schema 3).
- Statistika rebuilt with tabs Umumiy / Mavzular / Dinamika; Home readiness card shows the learning estimate and its "not a guarantee" label. Definitions: `docs/STATISTICS.md`.
- Tests: backend 117; Flutter 192 (exam session, statistics fixture, repository, migration, offline exam flows, 7 new goldens).

### Changed — Phase 3
- Home "Imtihon" and Learn "Imtihon simulyatori" tiles enabled; home, learn and stats goldens updated.
- `AnswerOption` gained a neutral `highlighted` state for exam answers; attempt timestamps use an injectable clock (`nowProvider`).

### Added — Phase 2 content engine (2026-12-15)
- `backend/apps/content`: categories, topics, licences, sources, rule documents/clauses, media, questions with immutable revisions (model `save()` + PostgreSQL triggers), translations, options, tickets, signs, signing keys, content packs, revocations.
- Django Admin CMS with editorial workflow (draft → in review → approved → published → superseded), reviewer ≠ author, corrections via new revisions.
- JSON importer `pravago-content-import/1`, all-or-nothing, enforcing every CONTENT_POLICY §5 rule (plus path-traversal and ticket-reference checks).
- Ed25519 two-tier signing (root → key certificate → manifest), pack builder (rollback, key validity, synthetic-in-beta/production refusal), reference verifier, revocation lists, deterministic shared test vectors.
- `content/fixtures/synthetic/`: deterministic generator and `[SYNTHETIC]` set (220 questions, 11 topics, uz Latin/Cyrillic/ru, 46 original SVGs).
- `mobile`: Dart PackVerifier, ContentPackService (install, re-verify every launch, rollback floor in secure storage, expiry banner), Drift content DB, attempts table, topic tests, tickets, mistakes review, signs encyclopedia, result screen; signed dev pack bundled in the dev flavour only.
- Tests: backend 112, Flutter 155 (incl. offline flows and 11 new goldens). CI asserts the prod APK has no bundled content pack.

### Changed
- Home "Testlar"/"Biletlar" and Learn tiles for implemented features are enabled (no longer "Tez kunda"); goldens for home and learn updated.
- `AnswerOption` widget moved from the dev gallery to `core/widgets` and reused by the quiz.

### Added — Phase 1 foundation (2026-12-11)
- `mobile/`: Flutter 3.50.3 app `uz.pravago.app` with dev/staging/prod flavours (Android), Riverpod, GoRouter, Drift settings store, Dio with HTTPS enforcement outside dev, secure storage wrapper.
- Design system in code (`tokens.dart`, `app_theme.dart`): approved palette, Inter, light/dark/system themes, 48 dp targets, reduced-motion mode.
- Screens: splash, language, onboarding (3 slides), licence category (B, A1), Home, Oʻqish, Statistika, Profil/Settings; honest empty states; unimplemented features marked "Tez kunda".
- Original CustomPainter illustrations (car, intersection, learning road) and generated app icon (`mobile/tool/generate_icons.py`).
- ARB localisation: uz (Latin), uz-Cyrl, ru; runtime switching.
- Dev-only component gallery with `[SYNTHETIC]` fixtures; not registered in staging/prod.
- Tests: unit, widget, accessibility (tap targets, labels, 320×568 at 1.3× text in all 3 languages), 22 golden screenshots.
- `backend/`: Django 5.2 LTS + DRF, settings split, health `live`/`ready`, structlog, request IDs, non-root Dockerfile, pytest on real PostgreSQL/Redis.
- `infra/docker-compose.yml` (pgvector, Redis, API) for local use only.
- CI: `mobile.yml` (format, analyze, tests, debug APK artifact), `backend.yml`, `security.yml` (gitleaks, OSV, pip-audit); actions pinned by commit SHA.
- `DEPENDENCIES.md`.

### Fixed
- `ENVIRONMENT.md` stated Flutter "3.38.x"; the installed and pinned version is 3.50.3.

### Changed — Phase 0 closure (2026-12-11)
- Recorded O-09 (Model B non-renewing passes), O-10 (Telegram P1-lite), O-11 (2.5D Flame first), O-12 (P0/P1/P2 baseline), lean $200 budget target.
- Added `BUDGET.md` (ledger: $0 spent; proposed allocation needing approval).
- Fixed priority counts in COMPETITIVE_ADVANTAGES (P0 12 / P1 10 / P2 2); removed auto-renewing subscription wording; Arena anti-cheat wording; advantages marked as hypotheses.
- Bundled signed starter pack and minimal offline functionality before registration (FR-OFF-1…4).
- Open decisions listed with responsible phase; Android-first low-cost strategy; final Phase 0 summary and Phase 1 checklist.

### Added — Phase 0 competitive upgrade (2026-12-11)
- `COMPETITOR_ANALYSIS.md` (AvtoPilot, Yodla; 8 PO screenshots analysed; evidence levels S/L/U; screenshots not committed).
- `FEATURE_MATRIX.md` (P0/P1/P2, complexity, ops cost, dependencies, competitor evidence).
- `COMPETITIVE_ADVANTAGES.md` (24 measurable advantages with benefit, solution, complexity, cost, monetization, priority, acceptance criteria).
- `SMART_LEARNING_ENGINE.md`, `INTERACTIVE_SIMULATOR.md` (Traffic Lab + Drive 3D engine evaluation), `PRODUCT_DIFFERENTIATION.md`.
- PRD module table and open items O-09…O-12; pricing Model A vs experimental Model B; transparency rules; new modules in architecture, schema, roadmap, threat model, test plan.

### Changed — Phase 0 architecture review corrections (2026-12-11)
- Recorded PO decisions D-01…D-12, D-M3, D-DS-1…7; open items O-01…O-09.
- Added `docs/LEGAL_REFERENCES.md` (VM 172/2022 Traffic Rules, VM 408/2018 Annex 21, VM 125/2026), verified on lex.uz; B and A1 exam configs.
- Removed monthly partitioning of `learning_attempt` (and analytics) from MVP.
- Global `client_event_id` uniqueness + transactional idempotent sync ingest (`sync_ingested_event`).
- Separate AI cache keys (universal / option-specific / user-specific) and separate storage of reviewed vs unreviewed explanations.
- Signed content-pack manifest (pack/schema version, sha256, signing key id, signature, minimum app version, expiry, revocation); two-tier key rotation and rollback protection.
- Attempts bound to immutable question revisions (composite FK, PROTECT).
- Dev-only HTTP exceptions documented without weakening release HTTPS.
- Release stages reconciled across PRD, ROADMAP, MONETIZATION (alpha → free closed beta → commercial); release gates G1/G2 moved before any external release.
- Design decisions applied: readiness as labelled estimate, "Biletlar", disabled "Tez kunda" state, original vehicle art.

### Added — Phase 0 (2026-12-11)
- Product and engineering documentation: PRD, architecture, database schema, API specification, security requirements, threat model, design system, monetization, roadmap with acceptance criteria, test plan, content policy, deployment, environment inspection, progress tracker.
- Approved UI/UX reference image saved at `docs/design/pravago-ui-reference-v1.png` with screen inventory.
- `CLAUDE.md` with working rules for AI engineers.
- Uzbek summary for the Product Owner (`docs/PHASE0_XULOSA.md`).

### Changed
- `README.md` rewritten for the project.
- `.gitignore` replaced: the previous file was copied from the Flutter framework repository; the new one covers the Flutter app, Django backend and secret files.
