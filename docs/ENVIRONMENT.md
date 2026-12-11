# PravaGO — Development Environment Inspection (Phase 0)

Inspected on 2026-12-11. Only what was actually checked is listed.

## 1. Cloud development container (where Claude works)

| Tool | Status | Version found | Needed for |
|---|---|---|---|
| Git | ✅ | 2.43.0 | All |
| GitHub CLI (`gh`) | ✅ | 2.89.0 | PRs |
| Python | ✅ | 3.13.18 | Backend |
| pip | ✅ | 24.0 | Backend |
| Django / DRF | ❌ not installed (installable from PyPI: Django 6.1.4, DRF 3.18.3 available) | — | Backend (installed per-project in Phase 1 via lockfile) |
| PostgreSQL client/server | ✅ | 16.15 | Backend |
| pgvector extension | ❓ not checked; Docker image `pgvector/pgvector:pg16` planned | — | AI/RAG |
| Redis | ✅ | 7.0.15 | Backend |
| Docker / Compose | ✅ client 29.9.3 | — | Local stack |
| Node.js / npm | ✅ | 22.23.5 / 10.9.9 | Tooling only |
| Java (OpenJDK) | ✅ | 21.0.13 | Android Gradle builds |
| Gradle | ✅ | 8.14.3 in /opt | Android |
| **Flutter / Dart SDK** | ❌ **missing** | — | Mobile. Flutter stable **3.38.x** is downloadable from `storage.googleapis.com` (reachable). Will be installed in Phase 1. |
| **Android SDK** | ❌ missing (`ANDROID_HOME` unset) | — | Android builds/emulator. Installation route from this container must be verified in Phase 1 (`dl.google.com` may be blocked by the network allow-list). |
| Xcode / iOS toolchain | ❌ not possible (Linux) | — | iOS builds require macOS (GitHub macOS runners or a Mac). |
| Hardware | 4 vCPU, 15 GB RAM | — | — |

> Correction note: the Flutter version above was read from Google's official `releases_linux.json` on 2026-12-11 (`current_release.stable`), not assumed.

## 2. Product Owner's Windows computer (desktop-n420m1q)
Seen only at folder-name level (no commands were run there):
- `~/develop/flutter` exists → a Flutter SDK appears to be installed (version unknown).
- `~/.android` and `~/.gradle` exist → Android tooling has been used before.
- `C:\cloud\PravaGo` exists and appears empty.

**Action for PO:** run `flutter doctor -v` on the Windows machine and share the output so we can confirm Flutter, Android SDK, licences and a connected device/emulator.

## 3. Repository state at start
- `main` had one commit ("Initial commit") with `README.md` and a `.gitignore` copied from the **Flutter framework repository** (not suitable for an app monorepo). Replaced in this PR with a monorepo `.gitignore` (Flutter app + Django + secrets).

## 4. Missing items / blockers summary
| # | Item | Blocks | Owner |
|---|---|---|---|
| E1 | Flutter SDK in cloud container | Phase 1 mobile CI locally | Claude (Phase 1) |
| E2 | Android SDK + emulator | Android builds/integration tests | Claude (Phase 1) / CI |
| E3 | macOS build environment | iOS builds | PO decision (GitHub macOS runners cost / own Mac) |
| E4 | Real low-end Android test device | Performance acceptance criteria | PO |
| E5 | Original/partner question content (D-02); official rules text is available on lex.uz | Beta content, AI (Phase 6) | PO / content team |
| E6 | Accounts: Google Play Console, Apple Developer, Firebase, Sentry, SMS provider, LLM provider | Phases 5–8 | PO |
