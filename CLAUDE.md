# CLAUDE.md — instructions for AI engineers working on PravaGO

Read this file and the relevant `docs/` before starting any task.

## Project
PravaGO (working name): AI-powered driving theory education platform for Uzbekistan. Flutter mobile app (Android/iOS), Django REST backend, web administration. Languages: Uzbek Latin (default), Uzbek Cyrillic, Russian.

## Communication
- Communicate with the Product Owner (Fedya) **in Uzbek**. Code, commits and technical docs are in English.

## Process rules
1. Work **phase by phase** (see `docs/ROADMAP.md`). Never start the next phase without the PO's written approval.
2. Use feature branches + **Conventional Commits** (`feat:`, `fix:`, `docs:`, `chore:`, `test:`, `refactor:`, `ci:`).
3. **Never merge into `main` without PO approval. Never force-push.**
4. Every phase PR includes: source code, tests, docs, security review, acceptance-criteria results, known limitations, git diff summary.
5. Update `docs/PROGRESS.md` and `docs/CHANGELOG.md` in every PR.
6. Run the relevant tests and report **actual** results. Never claim tests passed without running them. Never call something complete if it uses mocks, placeholders or unfinished integrations.
7. Report security vulnerabilities, blockers and limitations explicitly.

## Design rules
- The approved UI/UX reference is `docs/design/pravago-ui-reference-v1.png`. For visual questions it overrides any other text.
- **Do not change the design concept without PO approval.** Use tokens from `docs/DESIGN_SYSTEM.md`; never hard-code colours, sizes or strings in widgets.
- Optimize for low-end Android devices (2 GB RAM); respect "Reduced effects" mode.

## Security rules
- Never commit secrets, passwords, API keys, keystores, `google-services.json`, production data.
- Never put AI provider keys in the mobile app. All AI calls go through the backend.
- Never disable a security control to make tests pass.
- Never buy services, activate paid APIs or incur any expense without the PO's explicit approval; record everything in `docs/BUDGET.md`.
- Server-side authorization for everything; the client is untrusted.

## Content rules
- No copied competitor content. No invented "official" exam questions. Legislation (`docs/LEGAL_REFERENCES.md`) may be cited, but it does not authorise copying any exam question bank.
- Exam simulator parameters come only from approved, versioned per-category configs (B and A1 now). Never reuse one category's parameters for another.
- Development uses `[SYNTHETIC]` fixtures in `content/fixtures/synthetic/` only. Production builds refuse synthetic packs.
- AI explanations must be grounded in the verified knowledge base and admit uncertainty.

## Architecture (summary — see `docs/ARCHITECTURE.md`)
- `mobile/`: Flutter, feature-first Clean Architecture (`domain` / `data` / `presentation`), Riverpod, GoRouter, Dio, Drift, Freezed, flutter_secure_storage.
- `backend/`: Django modular monolith, DRF, PostgreSQL (+pgvector), Redis, Celery, drf-spectacular, `/api/v1/`.
- `admin_web/`: Flutter Web school dashboard (Phase 9, deferred). Content CMS = customized Django Admin.
- `infra/`: Docker Compose, Dockerfiles. CI in `.github/workflows/`.

## Commands
Mobile (`mobile/`, Flutter 3.50.4):
```bash
flutter pub get && flutter analyze && flutter test
flutter test --update-goldens --tags golden     # only after an approved visual change
dart run build_runner build --delete-conflicting-outputs && flutter gen-l10n
flutter build apk --debug --flavor dev -t lib/main_dev.dart
```
Backend (`backend/`, Python 3.13; needs PostgreSQL + Redis, e.g. `docker compose -f infra/docker-compose.yml up db redis`):
```bash
pip install -r requirements/dev.txt
ruff check . && ruff format --check . && pytest
python manage.py runserver   # dev settings
```
In the Claude cloud container the Android SDK cannot be installed (dl.google.com blocked): APKs are built by `.github/workflows/mobile.yml`.

## Key documents
`docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/DATABASE_SCHEMA.md`, `docs/API_SPECIFICATION.md`, `docs/SECURITY.md`, `docs/THREAT_MODEL.md`, `docs/DESIGN_SYSTEM.md`, `docs/MONETIZATION.md`, `docs/ROADMAP.md`, `docs/TEST_PLAN.md`, `docs/CONTENT_POLICY.md`, `docs/DEPLOYMENT.md`, `docs/ENVIRONMENT.md`, `docs/LEGAL_REFERENCES.md`, `docs/COMPETITOR_ANALYSIS.md`, `docs/FEATURE_MATRIX.md`, `docs/COMPETITIVE_ADVANTAGES.md`, `docs/SMART_LEARNING_ENGINE.md`, `docs/INTERACTIVE_SIMULATOR.md`, `docs/PRODUCT_DIFFERENTIATION.md`, `docs/BUDGET.md`, `docs/STATISTICS.md`, `docs/TELEGRAM_LOGIN.md`, `docs/CONTENT_PACKS.md`, `docs/QUESTION_BANK_IMPORT.md`, `docs/QUESTION_ANIMATIONS.md`, `docs/ROAD_SIGNS.md`, `docs/DUELS.md`, `docs/KEYWORDS.md`, `docs/legal/` (drafts), `docs/PROGRESS.md`, `docs/CHANGELOG.md`.

## Competitor rule
Competitor screenshots are research only: never copy their UI, images, wording, content or code, and never commit their screenshots.
