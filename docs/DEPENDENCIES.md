# Dependencies

Direct dependencies are pinned to exact versions. Lock files (`mobile/pubspec.lock`, `backend/requirements/*.txt`) are committed. Every addition needs a reason here; unused packages are not added.

## Toolchains

| Tool | Version | Where pinned |
|---|---|---|
| Flutter / Dart | 3.50.3 / 3.14.3 (stable) | `mobile/pubspec.yaml` (`environment`), CI `FLUTTER_VERSION` |
| Java (Android build) | Temurin 17 | `.github/workflows/mobile.yml` |
| Android Gradle Plugin / Kotlin | 9.3.1 / 2.4.20 | `mobile/android/settings.gradle.kts` (Flutter template defaults) |
| Python | 3.13 | `backend/Dockerfile`, CI |
| PostgreSQL / Redis | 16 (pgvector image) / 7 | `infra/docker-compose.yml`, CI services |

## Mobile (`mobile/pubspec.yaml`)

| Package | Version | Why |
|---|---|---|
| material_ui | 1.13.0 | Material widgets (moved out of the Flutter SDK in 3.47+) |
| flutter_localizations (SDK) | — | Localisation delegates |
| intl | 0.20.3 | ARB message formatting (gen-l10n) |
| flutter_riverpod | 3.5.0 | State management / DI |
| go_router | 18.2.0 | Declarative routing, 4-tab `StatefulShellRoute` |
| drift / drift_flutter | 2.36.0 / 0.3.1 | Local SQLite: settings, attempts, read-only content pack |
| path_provider | 2.1.6 | DB file location |
| dio | 5.11.1 | REST client (used from Phase 2) |
| flutter_secure_storage | 11.2.0 | Session tokens in Android Keystore (used from Phase 5) |
| flutter_svg | 2.6.0 | Renders SVG question images and signs from the content pack |
| cryptography | 2.9.0 | Ed25519 signature verification of content packs (pure Dart) |
| crypto | 3.0.8 | SHA-256 of content packs |
| uuid | 4.7.0 | UUIDv7 ids for attempts and sessions |
| flutter_web_auth_2 | 6.1.0 | Opens Telegram's login page (Custom Tabs / ASWebAuthenticationSession) and catches the redirect back to the app (Phase 5) |
| dev: flutter_lints | 6.0.0 | Lints |
| dev: drift_dev, build_runner | 2.36.0, 2.17.1 | Drift code generation |

Deliberately **not** added in Phase 1: Freezed (no complex models yet), cupertino_icons, google_fonts (Inter is bundled; no runtime font downloads), package_info_plus (version is a constant checked against pubspec by a test), Lottie/Rive (CustomPainter is enough for now).

Assets: Inter v4 TTF (400/500/600/700) from Google Fonts, SIL OFL 1.1 (`mobile/assets/fonts/OFL.txt`, registered in the in-app licence page).

## Backend (`backend/requirements/`)

| Package | Version | Why |
|---|---|---|
| Django | 5.2.20 (LTS) | Web framework; LTS chosen over 6.x for support length |
| djangorestframework | 3.18.3 | REST API |
| psycopg + psycopg-binary | 3.3.10 | PostgreSQL driver |
| redis | 8.2.0 | Cache backend and readiness check |
| django-environ | 0.14.0 | 12-factor settings from env |
| structlog | 26.1.0 | Structured JSON logs |
| gunicorn | 27.0.1 | WSGI server in the container |
| cryptography | 51.0.1 | Ed25519 signing of content packs and key certificates |
| cffi, pycparser | 2.1.1, 3.12 | Transitive (cryptography), pinned |
| asgiref, sqlparse, packaging | — | Transitive, pinned |
| dev: pytest, pytest-django | 9.2.0, 4.14.0 | Tests |
| dev: ruff | 0.17.7 | Lint + format |
| PyJWT | 2.15.1 | Access tokens (EdDSA via `cryptography`); algorithm pinned on decode (Phase 5) |
| drf-spectacular | 0.30.0 | OpenAPI 3.1 schema, committed at `backend/openapi/schema.yaml` (Phase 5) |
| PyYAML, jsonschema, jsonschema-specifications, referencing, rpds-py, attrs, inflection, uritemplate, typing_extensions | pinned | Transitive (drf-spectacular) |
| pgvector | 0.5.1 | Vector field and HNSW index for the knowledge base (Phase 6) |
| anthropic | 2.25.0 | Official SDK behind the provider interface; not called while `AI_PROVIDER=disabled` (Phase 6) |
| pydantic, pydantic_core, httpx2, httpcore2, h11, anyio, sniffio, idna, jiter, truststore, annotated-types, typing-inspection, docstring_parser, opentelemetry-api | pinned | Transitive (anthropic) |

Deferred until needed: Celery (jobs are management commands run by cron/systemd timers: `purge_deleted_accounts`, `purge_ai_data`, `send_study_reminders`), firebase-admin/google-auth (when the PO creates the Firebase project).

Tooling (not a dependency, not committed): k6 v1.4.2 from GitHub releases for load tests (`infra/load/k6_sync.js`).

## CI actions (pinned by commit SHA)

| Action | Tag | SHA |
|---|---|---|
| actions/checkout | v7.0.1 | 3d3c42e5aac5ba805825da76410c181273ba90b1 |
| actions/setup-java | v6.3.0 | d1374f8ac74474200d16ef8ecee22c7ae7a51880 |
| actions/setup-python | v7.1.0 | 6d4fd22b20465ccc0f7354476588e8df7c9ca0e0 |
| actions/upload-artifact | v7.0.2 | cf430e030ddbb5b0abf93d22962f4752f3646cd9 |
| subosito/flutter-action | v2.23.0 | 1a449444c387b1966244ae4d4f8c696479add0b2 |
| gitleaks/gitleaks-action | v2.3.9 | ff98106e4c7b2bc287b24eaf42907196329070c7 |
| google/osv-scanner-action | v2.7.1 | 32d3cd482bdadfb38b186c0ad1b031902d55d932 |
