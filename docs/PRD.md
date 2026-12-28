# PravaGO — Product Requirements Document (PRD)

| Field | Value |
|---|---|
| Status | **Phase 0 — architecture approved by PO 2026-12-11 with corrections (v0.2)** |
| Version | 0.3.0 (competitive upgrade) |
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

## 4. Scope and release stages

PO decision D-07 (2026-12-11): **free closed beta first, Premium before the commercial release.** The same three stages are used in `ROADMAP.md` and `MONETIZATION.md`.

| Stage | Audience | Requires phases | Price | Release gate |
|---|---|---|---|---|
| **Internal alpha** | Team only | 1–4 | — | none (synthetic content allowed, dev/staging flavours only) |
| **Closed beta (= MVP)** | Invited testers, free | 1–5 + 5b | Free, no ads | **Gate G1** (`SECURITY.md §15`) — minimum security & privacy, licensed/original content only |
| **Commercial release** | Public on Google Play / App Store | 1–8 and 10 | Free + Premium; no ads (not planned, D-M3) | **Gate G2** (`SECURITY.md §15`) |
| Post-launch | Driving schools | 9 (deferred, D-10) | B2B | G2 + B2B-specific review |

### 4.1 MVP = closed beta (Phases 1–5 + 5b)

**2026-12-27 PO decision:** the AI instructor (item 11, FR-AI-*) is added in a later phase and is not part of the MVP. The MVP explains answers with editorially reviewed offline text.

| # | Feature | Phase | Notes |
|---|---|---|---|
| 1 | Onboarding + short knowledge assessment | 2/4 | 10–15 question placement quiz, licence category (B / A1 at start), language choice, goal date. |
| 2 | **Limited guest access** (D-13) + Telegram sign-in for everything else | 2/5 | A guest tries 3 topics and 3 tickets offline; guest progress is stored locally and moved to the account on sign-in. |
| 3 | Topic-based tests | 2 | |
| 4 | Tickets ("Biletlar") | 2 | Ticket sets built from original/licensed content; never labelled "official" (D-DS-4). |
| 5 | Examination simulator | 3 | Per-category, versioned `ExamConfig` (B and A1 verified — see `LEGAL_REFERENCES.md`). |
| 6 | Offline question database | 2 | Drift/SQLite, signed content packs. |
| 7 | Incorrect-answer review | 2 | |
| 8 | Personalized learning roadmap (14-day plan) | 4 | Explainable rules engine. |
| 9 | Spaced repetition | 4 | SM-2-style scheduler (see ARCHITECTURE §6). |
| 10 | Adaptive question selection | 4 | |
| 11 | ~~AI question explanations~~ — after the MVP | 6 | RAG over verified knowledge base, cached, quota-limited. |
| 12 | Traffic signs encyclopedia | 2 | Original vector artwork only. |
| 14 | Progress analytics (basic) | 3 | |
| 15 | Exam-readiness **learning estimate** | 3/4 | Never worded as a guarantee (D-DS-3). |
| 21 | Push notifications (study reminders) | 5 | FCM; opt-in. |
| 23 | Content management (Django Admin) | 2/5 | D-10. |
| 24 | Question import and validation | 2 | |
| 25 | Application analytics (privacy-preserving) | 3/5 | Self-hosted; no ad trackers. |

### 4.2 Required before commercial release (Phases 7, 8, 10)

| # | Feature | Phase |
|---|---|---|
| 13 | **Interactive traffic scenarios / intersections** — must ship before commercial launch (D-DS-6) | 7 |
| 16–18 | Daily challenges, XP/levels/achievements, regional leaderboards | 7 |
| 19 | Premium **non-renewing passes** 14 / 30 / 60 days (14 900 / 29 900 / 44 900 UZS — Model B hypothesis, O-09) | 8 |
| 20 | Referral system | 8 |
| — | Security, performance, accessibility hardening; store release | 10 |

### 4.2a Deferred (after commercial release)
| # | Feature | Phase |
|---|---|---|
| 22 | Driving school dashboard (B2B) — deferred by D-10 | 9 |
| — | Advertising — not in MVP (D-M3); not planned for the first commercial version | — |

Until a feature is implemented it is **hidden or shown as disabled "Tez kunda" (coming soon)** — never presented as available (D-DS-6).

### 4.2b Product modules (competitive upgrade, 2026-12-11)
Full classification with complexity, ops cost and dependencies: `FEATURE_MATRIX.md`; measurable advantages: `COMPETITIVE_ADVANTAGES.md`.

| Module | P0 (closed beta) | P1 (commercial launch) | P2 (post-launch) |
|---|---|---|---|
| 1. AI Mentor | Reviewed offline explanations of every option (AI itself moved after the MVP, 2026-12-27) | Cited AI explanations, follow-ups, budgets/caching, personalised explanations, similar practice questions from the reviewed bank | Voice (STT/TTS) |
| 2. Smart Learning Engine (`SMART_LEARNING_ENGINE.md`) | SRS + daily review queue, mastery, adaptive selection, repeated mistakes, explainable recommendations, 14-day plan, readiness estimate | Forgetting-curve calibration, difficulty progression, mistake classification, 30-day plan | — |
| 3. Journey | Daily objectives (inside plan) | Original road-style map, routes, checkpoints, final mock exam — **no locks** | — |
| 4. Traffic Lab (`INTERACTIVE_SIMULATOR.md`) | — | Intersections, lights, signs, controller gestures, driving order, replay; instructor-reviewed | — |
| 5. Drive (practical) | — | — | ✅ O-11: lightweight 2.5D drills with Flame first; full 3D a separate post-launch module |
| 6. Arena | — | **Rated 1v1 duels with a rating table (built 2026-12-28, PO request, `DUELS.md`)**, XP, achievements, regional leaderboards, async friend challenges | Rooms, tournaments |
| 7. Practice modes | Topic tests, tickets, simulator, marathon, mistakes, saved, 5-minute | Difficult, confusing/trap, similar comparison, flashcards, exam replay, daily challenges | — |
| 8. Knowledge Center | Signs, verified legislation, search, manual rule-update check | Markings, gestures, speeds, distances, dimensions, cheat sheets, automated update monitoring | Fines, first aid (medical review), original video lessons |
| 9. Intelligence | Basic stats free, readiness | Advanced analytics (Premium) | — |
| 10. Telegram Mini App | — | ✅ O-10 **P1-lite**: lightweight quizzes, daily challenges, referral links, Android app promotion (after closed beta; must not delay the Android MVP) | Full account/progress sync, advanced features; payments after policy review |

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
- **FR-ONB-3** (signed-in learners, D-13) Optional placement quiz (≤ 15 questions) seeds topic mastery.
- **FR-ONB-4** User may set a target exam date; the 14-day plan adapts to it.
- **FR-AUTH-1** Registration by phone number + SMS OTP, replaced by the Telegram login on 2026-12-17 (`TELEGRAM_LOGIN.md`). The full app needs an account (D-13, FR-OFF-2). Email/password is not offered in MVP.
- **FR-AUTH-2** Guest data is merged into the new account on first sign-in, idempotently.
- **FR-AUTH-3** User can delete their account and all personal data from inside the app (store requirement).

### 5.2 Learning content
- **FR-Q-1** Each question is shown in the chosen script/language; if a translation is missing, the question is hidden in that language (never machine-translated on the fly without review).
- **FR-Q-2** Questions show image/video assets when present; assets are cached offline.
- **FR-Q-3** After answering, the user sees the **editorially reviewed** explanation and the traffic-rule reference. AI-generated text is visually separated and labelled (FR-AI-7).
- **FR-Q-4** Every question displays its content source label in a details sheet (e.g., "Synthetic — development only" in non-production builds).

### 5.3 Practice and exams
- **FR-T-1** Topic tests with configurable length (10/20/all).
- **FR-T-2** Ticket mode: fixed question sets as defined by the content team.
- **FR-T-3** Exam simulator: parameters come from a **per-licence-category, versioned** `ExamConfig` (bundled in the content pack, updatable without an app release). Verified values (`LEGAL_REFERENCES.md`, L2 items 24–31):
  - **B:** 20 questions, 1500 s, pass ≥ 18 correct, max 2 incorrect.
  - **A1:** 20 questions, 1500 s, pass ≥ 16 correct, max 4 incorrect.
  - Unanswered questions at time-out count as not correct. Free answer order (item 28) and optional answer confirmation (item 29) are supported.
  - The exam ends automatically as failed at mistake number `max_incorrect + 1` (B: 3rd, A1: 5th; PO request 2026-12-27).
  - A category without its own approved config cannot start a simulation; parameters are never copied from another category.
- **FR-T-3a** Each simulator session records the `ExamConfig` code + version it used, so history stays interpretable after the rules change.
- **FR-T-4** Wrong answers go to a "Mistakes" collection and into the spaced-repetition queue.
- **FR-T-5** All test modes work fully offline, **including on first launch without any network**, using the bundled starter pack (FR-OFF-1).

### 5.3a Minimal offline learning before registration (P0)
- **FR-OFF-1** The APK bundles an approved, signed **starter content pack** (original/licensed text content for every topic, ≥ 1 B and ≥ 1 A1 practice set, signs encyclopedia text and vector signs, exam configs). Size budget: ≤ 8 MB compressed. Heavy media download later on Wi-Fi or on demand.
- **FR-OFF-2** (changed 2026-12-28, D-13) **Without an account** a guest can, offline: choose language and category; take the first 3 topics and the first 3 tickets of the category with their reviewed explanations; see their own statistics and the readiness estimate; change settings. Everything else opens after signing in from Profil.
- **FR-OFF-2a** **Signed in**, the whole app works without network: all topic tests and tickets, marathon, exam simulator, mistakes, saved questions, daily review, 14-day plan, signs and search. Only the sign-in itself needs network. An expired session never interrupts a running test.
- **FR-OFF-2b** The rule lives in one place (`GuestAccess`); a new screen is locked for guests until it is listed there. Dev builds have no guest limits unless built with `--dart-define=PRAVAGO_GUEST_LIMITS=true`, because signing in needs a public server that does not exist yet.
- **FR-OFF-3** Requires network: AI Mentor (cached answers stay readable offline), account/sync, Arena, purchases, full media packs, content updates.
- **FR-OFF-4** A newer pack replaces the starter pack when online; the starter pack follows the same signature, version and expiry rules (ARCHITECTURE §4.3.1). If the bundled pack is expired and the device has never been online, learning continues with the "may be outdated" banner.

### 5.4 Adaptive learning
- **FR-AL-1** Topic mastery 0–100 per topic, computed from correctness, recency, difficulty and response time.
- **FR-AL-2** The daily plan lists concrete tasks (e.g., "Review 12 cards", "Topic test: Intersections, 10 questions") with a reason shown to the user ("because you made 4 mistakes here this week").
- **FR-AL-3** Readiness estimate 0–100 with the label "Learning estimate — not a guarantee of exam success" in all languages.

### 5.5 AI instructor (after the MVP, PO decision 2026-12-27)
- **FR-AI-1** "Explain this" on any question returns: why the correct answer is correct, why each other option is wrong, the rule reference(s), and a simple-language summary.
- **FR-AI-2** Answers are grounded only in the approved knowledge base; if retrieval confidence is low, the AI states it cannot answer reliably and shows the verified static explanation instead.
- **FR-AI-3** Responses are cached by (question, language, knowledge-base version, prompt version).
- **FR-AI-4** Per-plan daily limits; the remaining quota is visible.
- **FR-AI-5** Users can flag an explanation; flagged items enter an editorial review queue.
- **FR-AI-6** No AI provider key ever ships in the app; all calls go through the backend.
- **FR-AI-7** Reviewed educational explanations and unreviewed AI output are stored separately and labelled differently in the UI ("Tasdiqlangan izoh" vs "AI izohi — tekshirilmagan").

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
| NFR-OFF-1 | All learning features except AI, sync, Arena/leaderboards and purchases work offline from first launch (FR-OFF-1…4). |
| NFR-A11Y-1 | WCAG 2.2 AA contrast; touch targets ≥ 48 dp; supports system font scale up to 200 %; screen-reader labels. |
| NFR-I18N-1 | 100 % of UI strings localized in uz-Latn, uz-Cyrl, ru before release; CI fails on missing keys. |
| NFR-SEC-1 | Meets OWASP MASVS-L1 (mobile) and OWASP API Top 10 controls in `docs/SECURITY.md`. |
| NFR-PRIV-1 | Compliance with the Law of the Republic of Uzbekistan "On Personal Data" incl. localization; production personal data hosted in Uzbekistan (D-06, legal verification pending). |
| NFR-REL-1 | Backend availability ≥ 99.5 % monthly; RPO ≤ 24 h, RTO ≤ 4 h. |

Reference low-end device: Android 8.1+ (API 27), 2 GB RAM, quad-core ARM Cortex-A53, 720p screen. Minimum OS approved: Android 8.1 / iOS 15, subject to dependency compatibility (D-09).

## 7. Content principles (summary — see `CONTENT_POLICY.md`)
- No copying of competitor content. No invented "official" exam questions.
- Production content = **original, independently authored questions + licensed partner content** (D-02). Synthetic fixtures only in development; production and beta builds refuse synthetic packs.
- Official legislation (`LEGAL_REFERENCES.md`) is cited and explained, but it is not a licence to copy any third-party or official examination question bank.

## 8. Product Owner decisions (recorded 2026-12-11)

| ID | Decision |
|---|---|
| D-01 | ✅ Modular monolith, offline-first architecture, feature-first Flutter structure approved. |
| D-02 | ✅ Original, independently authored questions + licensed partner content. Synthetic fixtures only in development. |
| D-03 | ✅ Verified official exam parameters: B 20/1500 s/≥18; A1 20/1500 s/≥16 — configurable and versioned (`LEGAL_REFERENCES.md`). |
| D-04 | ✅ Preserve the approved design reference. |
| D-05 | ✅ Offline guest access first; SMS OTP in the authentication phase (Phase 5). |
| D-06 | ✅ Plan production personal-data hosting in Uzbekistan, subject to legal verification. The law was amended in March 2026 (`LEGAL_REFERENCES.md`): this data may be allowed on servers abroad; counsel to confirm. |
| D-07 | ✅ Free closed beta; Premium before the commercial release. |
| D-08 | ✅ Provider-independent AI gateway; one provider initially, configurable quotas and budget limits. |
| D-09 | ✅ Android 8.1 (API 27) and iOS 15, subject to dependency compatibility. |
| D-10 | ✅ Django Admin for content management; driving school dashboard deferred. |
| D-11 | ✅ PravaGO stays the working brand. |
| D-12 | ✅ Proposed Premium prices 29 900 / 59 900 / 89 900 UZS for 1 / 3 / 6 months (final before Phase 8). |
| D-13 | ✅ 2026-12-28: the full app needs signing in through Profil; a guest keeps a part of it (replaces the full guest access of D-05). The PO chose "a part stays open": a few topics and tickets. The numbers (3 and 3) and open statistics are our default. |
| D-M3 | ✅ No advertising in MVP. |
| D-M4, D-M5 | ⏸ Deferred until beta metrics are available. |

### 8.0 Final product decisions (PO, 2026-12-11)
| ID | Decision |
|---|---|
| O-09 | ✅ Model B as the initial pricing hypothesis: 14 / 30 / 60 days = 14 900 / 29 900 / 44 900 UZS, non-renewing passes, subject to store policy and unit economics. |
| O-10 | ✅ Telegram Mini App = P1-lite (quizzes, daily challenges, referral links, app promotion); full sync P2; must not delay the Android MVP. |
| O-11 | ✅ Start with lightweight 2.5D practical exercises (Flame); full 3D is a separate post-launch module. |
| O-12 | ✅ P0/P1/P2 classification accepted as the development baseline; prioritise a working Android app. |
| Lean | ✅ Capital-efficient, AI-assisted development; initial cash budget target **$200** (planning target). No purchases or paid APIs without PO approval — `BUDGET.md`. |

### 8.1 Still open (with responsible phase)

| ID | Area | Question | Owner | Needed by |
|---|---|---|---|---|
| O-01 | Infrastructure / vendors | SMS OTP vendor; LLM vendor and monthly AI budget (both cost money → PO approval, `BUDGET.md`) | PO | Phase 5 (SMS), Phase 6 (LLM) |
| O-02 | Content | Exam configs for categories other than B and A1 (only B and A1 selectable until approved) | PO | Phase 3 |
| O-03 | Content | Karakalpak language | PO | Before commercial release |
| O-04 | Content | Re-examination mode (50 q / 45 min / ≥ 46) | PO | Post-MVP |
| O-05 | **Content licensing** | Content partner(s) and licence terms; authoring team; approval of the **starter pack** content | PO | Phase 2 (starter pack before closed beta) |
| O-06a | **Legal** | Personal-data localization, privacy policy, beta terms; permission to republish legislation text | PO + counsel | Gate G1 (before closed beta) |
| O-06b | **Store payments** | Google Play payouts / merchant profile for the PO's entity in Uzbekistan; Apple later; non-renewing pass compatibility | PO | Phase 8 (verify by Phase 5) |
| O-06c | **Infrastructure** | Hosting for closed beta (minimal VPS, UZ hosting per D-06) | PO | Phase 5 |
| O-07 | Platform | Android application ID (proposal `uz.pravago.app`) | PO | **Phase 1 start** |
| O-08 | Platform | Real low-end Android test device (Phase 1); iOS build environment (later) | PO | Phase 1 / before iOS release |
| O-13 | Budget | Google Play developer account: use the PO's existing account if available; otherwise a one-time fee needs approval | PO | Before first Play upload (Phase 5) |
