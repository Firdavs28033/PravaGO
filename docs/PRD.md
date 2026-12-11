# PravaGO — Product Requirements Document (PRD)

| Field | Value |
|---|---|
| Status | **Draft — Phase 0, awaiting Product Owner approval** |
| Version | 0.1.0 |
| Date | 2026-12-11 |
| Owner | Product Owner (Fedya) |
| Working name | PravaGO (temporary) |

## 1. Vision and mission

PravaGO helps people in Uzbekistan **understand** traffic rules, prepare for the driving theory examination, and build safe-driving knowledge, rather than memorize answer keys.

Positioning: a premium, trustworthy, AI-assisted learning product that combines the engagement of modern education apps with the professionalism expected of driving education.

## 2. Target users and personas

| Persona | Description | Primary needs |
|---|---|---|
| **Learner (Aziza, 19, Tashkent)** | First-time licence candidate, studies on a mid-range Android phone, mobile data is limited. | Short sessions, offline mode, clear explanations in Uzbek, confidence before exam day. |
| **Re-taker (Rustam, 34, Samarkand)** | Failed the theory exam once, little free time, prefers Russian. | Find weak topics fast, exam simulation, honest readiness estimate. |
| **Low-end device user (Dilnoza, 45, regional town)** | Budget Android (2–3 GB RAM), intermittent connectivity, Uzbek Cyrillic reader. | Light app, large touch targets, readable fonts, works offline. |
| **Instructor (Bekzod, driving school)** | Teaches 3–5 groups of students. | See who is behind, assign topics, export progress reports. |
| **School administrator** | Manages a driving school's licences and instructors. | Seat management, billing, group reports. |
| **Content editor (internal)** | Maintains questions and explanations. | Import, validate, review, version and publish content safely. |

## 3. Goals and success metrics

| Goal | Metric (measured from Phase 3+ analytics) | MVP target (first 90 days after launch) — **proposed, needs PO approval** |
|---|---|---|
| Learners actually study | D7 retention | ≥ 25 % |
| Learners improve | Median topic-mastery gain after 14 days of use | ≥ +20 percentage points |
| Product is fast on low-end devices | Cold start on reference low-end device (see §8) | ≤ 3 s |
| Product is stable | Crash-free sessions (Sentry) | ≥ 99.5 % |
| Monetization works | Free → Premium conversion | ≥ 2 % (benchmark, to be validated) |
| AI is trustworthy | AI answers flagged "incorrect" by users or reviewers | ≤ 1 % of served explanations |

We do **not** use "exam pass rate" as a marketing claim. Readiness scores are always labelled as learning estimates.

## 4. Scope

### 4.1 MVP (Phases 1–6) — the first public release

| # | Feature | Phase | Notes |
|---|---|---|---|
| 1 | Onboarding + short knowledge assessment | 2/4 | 10–15 question placement quiz, language choice, goal date. |
| 2 | Guest access + optional registration | 2/5 | Guest progress stored locally, migrated to an account on sign-up. |
| 3 | Topic-based tests | 2 | |
| 4 | Examination tickets | 2 | Ticket sets defined by content team; only licensed content. |
| 5 | Configurable examination simulator | 3 | Question count, time limit, mistake threshold are **server-configurable**, not hard-coded. |
| 6 | Offline question database | 2 | Drift/SQLite, delta sync of content packs. |
| 7 | Incorrect-answer review | 2 | |
| 8 | Personalized learning roadmap (14-day plan) | 4 | Explainable rules engine. |
| 9 | Spaced repetition | 4 | SM-2-style scheduler (see ARCHITECTURE §6). |
| 10 | Adaptive question selection | 4 | |
| 11 | AI question explanations | 6 | RAG over verified knowledge base, cached, limited per plan. |
| 12 | Traffic signs encyclopedia | 2 | Original vector artwork only. |
| 14 | Progress analytics (basic) | 3 | |
| 15 | Exam-readiness estimate | 3/4 | Labelled as an estimate. |
| 21 | Push notifications (study reminders) | 5 | FCM; opt-in. |
| 23 | Content management dashboard (minimal) | 2/5 | Customized Django Admin with review workflow. |
| 24 | Question import and validation | 2 | CSV/JSON import with schema + editorial validation. |
| 25 | Application analytics (privacy-preserving) | 3/5 | Self-hosted event table first; no third-party ad trackers in MVP. |
| 19 | Premium subscription (one plan) | 8 | **MVP release may ship Phase 8 before launch — see decision D-07.** |

### 4.2 Post-MVP (Phases 7–10)

| # | Feature | Phase |
|---|---|---|
| 13 | Interactive 2D traffic scenarios | 7 |
| 16 | Daily challenges | 7 |
| 17 | XP, levels, achievements | 7 |
| 18 | Regional leaderboards | 7 |
| 19 | Full monetization (plans, trials, promo codes, ads for Free) | 8 |
| 20 | Referral system | 8 |
| 22 | Driving school dashboard (B2B) | 9 |
| — | Advanced analytics, security hardening, store release | 10 |

### 4.3 Explicitly out of scope

- Booking real examinations or integrating with government exam systems.
- Practical (on-road) driving lessons marketplace.
- User-generated questions visible to other users.
- Any claim of being an official or government-endorsed product unless a written agreement exists.

## 5. Functional requirements (MVP)

Requirement IDs are referenced by tests in `docs/TEST_PLAN.md`.

### 5.1 Onboarding and accounts
- **FR-ONB-1** First launch asks for interface language (uz-Latn, uz-Cyrl, ru); can be changed later without restart.
- **FR-ONB-2** User can start as a guest with no personal data collected.
- **FR-ONB-3** Optional placement quiz (≤ 15 questions) seeds topic mastery.
- **FR-ONB-4** User may set a target exam date; the 14-day plan adapts to it.
- **FR-AUTH-1** Registration by phone number + OTP (SMS) — **provider to be decided (D-05)**. Email/password is not offered in MVP.
- **FR-AUTH-2** Guest data is merged into the new account on first sign-in, idempotently.
- **FR-AUTH-3** User can delete their account and all personal data from inside the app (store requirement).

### 5.2 Learning content
- **FR-Q-1** Each question is shown in the chosen script/language; if a translation is missing, the question is hidden in that language (never machine-translated on the fly without review).
- **FR-Q-2** Questions show image/video assets when present; assets are cached offline.
- **FR-Q-3** After answering, the user sees the verified explanation and the traffic-rule reference.
- **FR-Q-4** Every question displays its content source label in a details sheet (e.g., "Synthetic — development only" in non-production builds).

### 5.3 Practice and exams
- **FR-T-1** Topic tests with configurable length (10/20/all).
- **FR-T-2** Ticket mode: fixed question sets as defined by the content team.
- **FR-T-3** Exam simulator: question count, time limit, allowed mistakes and penalty rules are loaded from a server-side `ExamConfig` (cached offline). **The real exam parameters must be verified by the PO from an official source before release (D-03).**
- **FR-T-4** Wrong answers go to a "Mistakes" collection and into the spaced-repetition queue.
- **FR-T-5** All test modes work fully offline once content is downloaded.

### 5.4 Adaptive learning
- **FR-AL-1** Topic mastery 0–100 per topic, computed from correctness, recency, difficulty and response time.
- **FR-AL-2** The daily plan lists concrete tasks (e.g., "Review 12 cards", "Topic test: Intersections, 10 questions") with a reason shown to the user ("because you made 4 mistakes here this week").
- **FR-AL-3** Readiness estimate 0–100 with the label "Learning estimate — not a guarantee of exam success" in all languages.

### 5.5 AI instructor
- **FR-AI-1** "Explain this" on any question returns: why the correct answer is correct, why each other option is wrong, the rule reference(s), and a simple-language summary.
- **FR-AI-2** Answers are grounded only in the approved knowledge base; if retrieval confidence is low, the AI states it cannot answer reliably and shows the verified static explanation instead.
- **FR-AI-3** Responses are cached by (question, language, knowledge-base version, prompt version).
- **FR-AI-4** Per-plan daily limits; the remaining quota is visible.
- **FR-AI-5** Users can flag an explanation; flagged items enter an editorial review queue.
- **FR-AI-6** No AI provider key ever ships in the app; all calls go through the backend.

### 5.6 Signs encyclopedia
- **FR-S-1** Browse by category, search by name/number in all three languages, offline.

### 5.7 Analytics and progress
- **FR-P-1** Dashboard: questions answered, accuracy trend, mastery per topic, exam simulation history.

### 5.8 Content management
- **FR-CMS-1** Import questions from CSV/JSON; every row validated (schema, translations, correct-option count, asset presence, licence field).
- **FR-CMS-2** Workflow: `draft → in_review → approved → published → archived`; publish requires a reviewer different from the author.
- **FR-CMS-3** Every change creates a revision; published content packs are immutable and versioned.

## 6. Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-PERF-1 | Cold start ≤ 3 s, question transition ≤ 100 ms, 60 fps target / no jank > 32 ms frames on the reference low-end device. |
| NFR-PERF-2 | Release APK (per-ABI split) ≤ 30 MB before content packs; content pack with images downloadable separately. |
| NFR-PERF-3 | P95 API latency ≤ 300 ms for non-AI endpoints at 200 RPS on the MVP infrastructure. |
| NFR-OFF-1 | All learning features except AI, sync, leaderboards and purchases work offline. |
| NFR-A11Y-1 | WCAG 2.2 AA contrast; touch targets ≥ 48 dp; supports system font scale up to 200 %; screen-reader labels. |
| NFR-I18N-1 | 100 % of UI strings localized in uz-Latn, uz-Cyrl, ru before release; CI fails on missing keys. |
| NFR-SEC-1 | Meets OWASP MASVS-L1 (mobile) and OWASP API Top 10 controls in `docs/SECURITY.md`. |
| NFR-PRIV-1 | Compliance with the Law of the Republic of Uzbekistan "On Personal Data" incl. localization requirements — **legal review required (D-06).** |
| NFR-REL-1 | Backend availability ≥ 99.5 % monthly; RPO ≤ 24 h, RTO ≤ 4 h. |

Reference low-end device: Android 8.1+ (API 27), 2 GB RAM, quad-core ARM Cortex-A53, 720p screen. **PO to confirm minimum Android/iOS versions (D-09).**

## 7. Content principles (summary — see `CONTENT_POLICY.md`)
- No copying of competitor content. No invented "official" exam questions.
- Until licensed content is supplied, the app uses **synthetic fixtures** clearly labelled `SYNTHETIC — NOT FOR PRODUCTION`. Production builds refuse to load synthetic packs.

## 8. Decisions requiring Product Owner approval

| ID | Decision | Recommendation |
|---|---|---|
| D-01 | Approve this PRD, MVP/post-MVP split and phase order. | Approve as written. |
| D-02 | **Source of licensed question content** (official bank, partner school, or in-house authored). | Partner with a driving school or authored-in-house + legal review; see CONTENT_POLICY §3. |
| D-03 | Real exam parameters (question count, time, pass threshold). | PO provides an official, citable source; simulator stays configurable. |
| D-04 | UI/UX design reference — **received and approved 2026-12-11** (`docs/design/pravago-ui-reference-v1.png`). Open design questions D-DS-1…7. | Answer the questions in `DESIGN_SYSTEM.md §10`. |
| D-05 | SMS/OTP provider (e.g., Eskiz, Play Mobile) and auth methods. | Phone + OTP, plus Sign in with Apple/Google later. |
| D-06 | Hosting region given personal-data localization law. | Personal data on servers in Uzbekistan; legal counsel to confirm. |
| D-07 | Whether paid Premium is required at first launch. | Launch free MVP first, Premium in Phase 8 before marketing push. |
| D-08 | LLM provider(s) and monthly AI budget. | Provider-agnostic gateway; start with one provider, budget cap in config. |
| D-09 | Minimum OS versions. | Android 8.1 (API 27), iOS 15. |
| D-10 | Web administration tech. | Content CMS = customized Django Admin (MVP); school dashboard = Flutter Web (Phase 9). |
| D-11 | Final product name and trademark check. | Run a trademark search before store listing. |
| D-12 | Pricing (UZS) and plan structure. | Reference shows 29 900 / 59 900 / 89 900 soʻm for 1 / 3 / 6 months; see MONETIZATION.md. |
