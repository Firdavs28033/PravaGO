# PravaGO — Threat Model

Status: **Draft — Phase 0.** Method: STRIDE per data-flow element, scored Likelihood × Impact (1–3 each). Re-reviewed at the end of every phase.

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
| T1 | S | OTP brute force / SIM-swap style account takeover | 2 | 3 | 5 attempts/challenge, per-phone/IP limits, short TTL, device binding, notify on new device login | 5 |
| T2 | S | Stolen refresh token reused | 2 | 3 | Rotation + reuse detection revokes family; Keystore/Keychain storage | 5 |
| T3 | T | Modified content pack (wrong answers, malicious media) | 1 | 3 | Ed25519 signature + SHA-256, HTTPS, public key pinned in app | 2/5 |
| T4 | T | Client fakes XP / scores for leaderboards | 3 | 2 | Server-computed XP from validated attempts, plausibility checks (response_ms floors), Play Integrity/App Attest | 7/10 |
| T5 | T | Fake purchase receipts / replay | 2 | 3 | Server-side store verification, unique original_transaction_id, webhook signature checks | 8 |
| T6 | R | Editor denies publishing incorrect content | 2 | 2 | Audit log, revision history with author/reviewer | 2 |
| T7 | I | IDOR: reading other users' progress or school reports | 2 | 3 | Object-level permission checks, UUIDs, automated authz matrix tests | 5/9 |
| T8 | I | PII leaks in logs, Sentry, analytics | 2 | 2 | Redaction processors, Sentry `send_default_pii=False`, allow-listed analytics props | 1+ |
| T9 | I | Scraping of licensed question bank via API or APK | 3 | 2 | Content delivered as signed pack (cannot fully prevent offline extraction — accepted residual risk); per-user rate limits; watermarking pack per channel; licence terms with partner must acknowledge offline distribution | 2/5 |
| T10 | D | OTP SMS pumping (toll fraud) | 3 | 2 | Phone prefix allow-list (+998 at launch), per-IP/day caps, spend alerts, CAPTCHA fallback | 5 |
| T11 | D | AI cost exhaustion | 3 | 2 | Quotas, caching, pre-generated reviewed explanations, global budget kill-switch, per-minute limits | 6 |
| T12 | E | Prompt injection makes AI produce fake rules or harmful content | 2 | 2 | Grounding check (citations ⊆ retrieved), schema validation, no tools/actions for the model, low-confidence fallback, user flagging | 6 |
| T13 | E | Staff account compromise → mass content tampering | 1 | 3 | 2FA, least privilege, four-eyes publish, audit alerts, IP allow-list for admin (optional) | 2/10 |
| T14 | E | Vulnerable dependency / CI supply chain | 2 | 3 | Lockfiles with hashes, scanners, SHA-pinned actions, minimal token permissions | 1 |
| T15 | I | Secrets committed to Git | 2 | 3 | gitleaks pre-commit + CI, `.env` ignored, rotation runbook | 1 |
| T16 | I | Personal data stored outside allowed jurisdiction | 2 | 3 | Hosting decision D-06, data-flow inventory, legal review | 5 |
| T17 | T | Incorrect legal content after rules change (outdated questions) | 2 | 3 | `effective_from/until`, kb_version, editorial re-review job when a rule document is superseded | 2/6 |

## 4. Accepted residual risks (to be acknowledged by PO)
- **R1:** Offline content can be extracted from a rooted device. Mitigation is legal (licence + ToS) and watermarking, not technical prevention.
- **R2:** AI explanations can still be wrong even when grounded. Mitigation: labelling, reviewed cache, flagging.

## 5. Review cadence
Updated at the end of each phase and whenever a new external integration, data type or role is added.
