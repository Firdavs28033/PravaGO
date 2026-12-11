# Changelog

All notable changes to this project are documented here. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versioning: [SemVer](https://semver.org/).

## [Unreleased]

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
