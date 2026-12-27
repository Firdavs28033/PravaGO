# PravaGO — Threat Model

Status: **Phase 0, v0.2** (2026-12-11). Method: STRIDE per data-flow element, scored Likelihood × Impact (1–3 each). Re-reviewed at the end of every phase.

## 1. Assets
| Asset | Why it matters |
|---|---|
| A1 User accounts and phone numbers | Personal data; account takeover |
| A2 Learning history | Personal data; product value |
| A3 Licensed question content and media | Commercial/legal value; licence obligations |
| A4 Verified knowledge base | Correctness of AI and explanations |
| A5 Entitlements and payments | Revenue |
| A6 AI budget / provider keys | Direct cost |
| A7 Content-pack signing key, JWT keys | Integrity of whole system |
| A8 B2B organisation data (students, reports) | Third-party personal data |
| A9 Admin/staff accounts | Full control |

## 2. Trust boundaries
1. Mobile app ↔ Internet ↔ API (untrusted client).
2. API ↔ PostgreSQL / Redis / object storage (internal network).
3. Workers ↔ LLM provider / SMS / stores / FCM (third parties).
4. Staff browser ↔ Django Admin.
5. CDN ↔ mobile (content packs).

## 3. Threats and mitigations

| ID | STRIDE | Threat | L | I | Mitigations | Phase |
|---|---|---|---|---|---|---|
| T1 | S | Account takeover through the login flow (forged ID token, replayed or intercepted authorization code, CSRF on the redirect) | 2 | 3 | Telegram OIDC with server-side PKCE and client secret; ID token signature (RS256/ES256 only, JWKS), `iss`/`aud`/`exp`/nonce checks; single-use 10-min `state`; app binding verifier so an app that catches the custom-scheme redirect cannot finish the login; per-IP limits | 5 |
| T1a | S | Takeover of the user's Telegram account itself | 1 | 3 | Out of our control (Telegram 2FA is the user's); deletion needs a fresh Telegram re-authentication; new-device notification planned | 5 |
| T2 | S | Stolen refresh token reused | 2 | 3 | Rotation + reuse detection revokes family; Keystore/Keychain storage | 5 |
| T3 | T | Modified content pack (wrong answers, malicious media) | 1 | 3 | Root-certified Ed25519 signing keys, signature over manifest, SHA-256 of file, HTTPS | 2/5 |
| T3a | T | **Rollback/replay**: serving an older valid pack or an old revocation list (e.g., before a rule change or a fix) | 2 | 3 | Monotonic `pack_version` and `list_version` stored in secure storage; device rejects lower versions; fixes are published as higher versions | 2/5 |
| T3b | T/E | Pack-signing key compromise | 1 | 3 | Keys in KMS, short validity (6 months), root-signed revocation list, immediate rotation; root key offline with two custodians | 2/5 |
| T3c | T | Outdated content kept forever offline | 2 | 2 | `expires_at` with visible "may be outdated" banner; revocation when online | 2/5 |
| T4 | T | Client fakes XP / scores for leaderboards | 3 | 2 | Server-computed XP from validated attempts, plausibility checks (response_ms floors), Play Integrity/App Attest | 7/10 |
| T5 | T | Fake purchase receipts / replay | 2 | 3 | Server-side store verification, unique original_transaction_id, webhook signature checks | 8 |
| T6 | R | Editor denies publishing incorrect content | 2 | 2 | Audit log, revision history with author/reviewer | 2 |
| T7 | I | IDOR: reading other users' progress or school reports | 2 | 3 | Object-level permission checks, UUIDs, automated authz matrix tests | 5/9 |
| T7a | T | Replayed or forged sync events (duplicate XP, other user's `client_event_id`) | 2 | 2 | Global unique `client_event_id`, payload hash, transactional ingest, conflict → 409, correctness computed server-side | 5 |
| T7b | I | One user's AI chat leaking to another via shared cache | 1 | 2 | Separate user-scoped cache key including `user_id`; only option/universal explanations (no user data) are shared | 6 |
| T8 | I | PII leaks in logs, Sentry, analytics | 2 | 2 | Redaction processors, Sentry `send_default_pii=False`, allow-listed analytics props | 1+ |
| T9 | I | Scraping of licensed question bank via API or APK | 3 | 2 | Content delivered as signed pack (cannot fully prevent offline extraction — accepted residual risk); per-user rate limits; watermarking pack per channel; licence terms with partner must acknowledge offline distribution | 2/5 |
| T10 | D | Login endpoint flooding (stored login requests) | 2 | 1 | Per-IP limits, 10-min TTL, daily purge; no SMS, so no toll-fraud cost (SMS removed by PO decision 2026-12-17) | 5 |
| T11 | D | AI cost exhaustion | 3 | 2 | Quotas, caching, pre-generated reviewed explanations, monthly cap reserved before each call, single call per shared answer, billed failures keep the quota charge, per-minute limits | 6 |
| T12 | E | Prompt injection makes AI produce fake rules or harmful content | 2 | 2 | Grounding check (citations ⊆ retrieved; clause numbers and quantities must occur in the cited text; learner text is never evidence), schema validation, no tools/actions for the model, low-confidence fallback, user flagging | 6 |
| T13 | E | Staff account compromise → mass content tampering | 1 | 3 | 2FA, least privilege, four-eyes publish, audit alerts, IP allow-list for admin (optional) | 2/10 |
| T14 | E | Vulnerable dependency / CI supply chain | 2 | 3 | Lockfiles with hashes, scanners, SHA-pinned actions, minimal token permissions | 1 |
| T18 | S | Forged Telegram Mini App `initData` to impersonate a user | 2 | 3 | HMAC validation with bot token server-side, `auth_date` freshness, explicit account linking via a Telegram login | P2 |
| T19 | T | Arena cheating (bots, answer sharing, modified client) | 3 | 2 | Server-chosen questions, server scoring, response-time floors, integrity attestation, rate limits, report button | 7 |
| T20 | T | Referral fraud (fake accounts/devices) | 3 | 1 | Reward after real activity, device + phone uniqueness, caps, audit | 8 |
| T21 | R/legal | Misleading marketing (guarantees, fake discounts) creating consumer-protection exposure | 1 | 2 | MONETIZATION §7 checklist in release review | 8 |
| T22 | I | Scenario/video piracy | 2 | 1 | Accepted residual risk (like R1); licence watermarking | 7 |
| T15 | I | Secrets committed to Git | 2 | 3 | gitleaks pre-commit + CI, `.env` ignored, rotation runbook | 1 |
| T15a | I | Dev cleartext exception leaking into a release build | 2 | 3 | Flavour-only network config, CI cleartext check, `check --deploy` | 1 |
| T16 | I | Personal data stored outside allowed jurisdiction | 2 | 3 | Hosting decision D-06, data-flow inventory, legal review | 5 |
| T17 | T | Incorrect legal content after rules change (outdated questions) | 2 | 3 | `effective_from/until`, kb_version, editorial re-review job when a rule document is superseded | 2/6 |

## 4. Accepted residual risks (to be acknowledged by PO)
- **R1:** Offline content can be extracted from a rooted device. Mitigation is legal (licence + ToS) and watermarking, not technical prevention.
- **R2:** AI explanations can still be wrong even when grounded. Mitigation: labelling, reviewed cache, flagging.

## 5. Review cadence
Updated at the end of each phase and whenever a new external integration, data type or role is added.
