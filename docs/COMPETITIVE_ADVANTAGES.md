# PravaGO — Measurable Competitive Advantages

Status: **Phase 0, v0.2** (2026-12-11).

> **All advantages below are measurable hypotheses, not established facts.** "Better than competitors" may only be claimed (internally or in marketing) after the listed acceptance criteria are met in real user testing (closed beta), and competitor comparisons stay limited to what is evidenced (S/L). Based on `COMPETITOR_ANALYSIS.md` (8 PO screenshots = level S; listings = L; otherwise U). We do not copy competitor UI, images, wording or content; every item below is our own solution inside the approved PravaGO design.

**Legend.** Complexity: S ≤ 3 d · M 1–2 wk · L 3–5 wk · XL > 5 wk. Ops cost: 0 / $ / $$ / $$$ (see FEATURE_MATRIX). Priority: P0 closed beta · P1 commercial launch · P2 post-launch. All acceptance criteria are measured in closed beta unless stated otherwise; numeric targets are proposals for PO approval.

Summary: **24 advantages** — P0: 12 (A1, A2, A4, A5, A14, A15, A19–A24) · P1: 10 (A3, A6–A10, A12, A16, A17 lite, A18) · P2: 2 (A11, A13). A14's advanced insights and A12's real-time mode are P1/P2 extensions of the same items.

| # | Advantage | Area | Pri | Competitor baseline (evidence) |
|---|---|---|---|---|
| A1 | Focused 4-tab navigation and calm home | UI/UX | P0 | YD 5 tabs + ~14 home entry points (S); AP Premium as a tab (S) |
| A2 | Explainable readiness estimate with confidence band | AI monitoring | P0 | AP "2.1 oyda tayyor" (S); YD "AI Monitoring 4 %" (S) — no explanation shown |
| A3 | Readiness breakdown: what to fix next | AI monitoring | P1 | none seen (U) |
| A4 | Transparent smart repetition (SRS + forgetting curve) | Repetition | P0 | AP "AI Takrorlash", Premium-locked (S) |
| A5 | Free daily review queue | Repetition / monetization | P0 | AP repetition Premium-only (S) |
| A6 | Similar-question contrast cards with reviewed "why different" | Similar questions | P1 | AP highlights differences in yellow (S); explanation of why answers differ: U |
| A7 | Personal trap-question detector | Trap questions | P1 | YD "Qopqonli savollar" (S, appears generic list) |
| A8 | Open Journey map — recommends, never locks | Learning map | P1 | YD map with locked nodes (S) |
| A9 | Traffic-controller gestures: interactive drill, not just viewing | 3D gestures | P1 | AP "Ishoralarni 3D da oʻrgan", Premium (S) |
| A10 | Instructor-reviewed Traffic Lab with replay and citations | Interactive | P1 | AP 3D scenarios (L); review process U |
| A11 | Drive 2.5D drills (Flame) before full 3D | Avtodrom | P2 (O-11: 2.5D first) | YD "Avtodrom 3D" entry (S), content U |
| A12 | Fairer Arena: async challenges first, server-validated scores (reduces, does not eliminate, cheating) | Battle/Duel | P1 | AP Battle 5 players (S); YD Duel (S); anti-cheat U |
| A13 | Micro video lessons tied to mistakes | Video | P2 | YD 45 video lessons (S) |
| A14 | Free basic statistics + actionable insights | Statistics | P0 | AP statistics fully Premium-locked (S); YD free but counters inconsistent in screenshot (S) |
| A15 | Full offline learning by default, signed packs | Offline | P0 | YD "Oflayn rejim" setting (S); AP U |
| A16 | Honest, simple pricing without timers or guarantees | Premium | P1 | AP deadline price messaging (S); YD 50 % + countdown + "100 % kafolat" (S) |
| A17 | Telegram Mini App — lite (quizzes, daily challenge, referral, app promotion) | Telegram | P1-lite (O-10); full sync P2 | AP runs a Mini App (S); sync quality U |
| A18 | Referral rewarded with Premium days, fraud-resistant | Referral | P1 | YD "30 000 soʻmgacha" (S) |
| A19 | Cited AI Mentor explaining every option | AI | P0 | AP "AI tahlil va tushuntirishlar" (S); citations U |
| A20 | Verified, versioned content with rule-update monitoring | Accuracy | P0 | YD "regular updates" (L); process U |
| A21 | Low-end Android performance budget | Performance | P0 | AP iOS 17+ (L); Android performance U |
| A22 | Accessibility (WCAG AA, 200 % text, screen readers) | Accessibility | P0 | U |
| A23 | Privacy-first guest mode | Privacy | P0 | U |
| A24 | Instant question search across 3 scripts (offline) | UI/UX | P0 | YD question search (S); offline/multi-script U |

---

### A1. Focused 4-tab navigation and calm home (P0)
- **Description:** Approved tabs Bosh sahifa · Oʻqish · Statistika · Profil. Home shows only readiness, today's plan, the 4 reference tiles and one contextual card (`PRODUCT_DIFFERENTIATION.md §3`).
- **User benefit:** Knows what to do next in one glance; less choice overload.
- **Technical solution:** GoRouter `StatefulShellRoute` with 4 branches; home card slots driven by the plan engine; feature flags hide unready features.
- **Complexity:** M · **Ops cost:** 0 · **Monetization:** indirect (retention).
- **Acceptance:** home has ≤ 7 interactive entry points; median time from app open to first answered question ≤ 10 s (beta analytics); SUS ≥ 80 in a 15-person usability test.

### A2. Explainable readiness estimate (P0)
- **Description:** Score 0–100 + confidence band + "based on" list (mastery per topic, recent simulator margin, coverage). Labelled "Taxminiy oʻquv bahosi — kafolat emas".
- **User benefit:** Trustworthy signal of progress instead of a magic number.
- **Technical solution:** `SMART_LEARNING_ENGINE.md §3.8`, deterministic on device; hidden until data thresholds met.
- **Complexity:** M · **Ops cost:** 0 · **Monetization:** basic free; detailed breakdown Premium (A3).
- **Acceptance:** label present in 100 % of renders (widget test); calibration check in beta: users with estimate ≥ 80 pass the in-app B simulator in ≥ 80 % of next attempts (otherwise weights retuned).

### A3. Readiness breakdown: what to fix next (P1)
- **Description:** Tapping readiness shows the 3 topics that would raise it most, with one-tap practice.
- **User benefit:** Turns a number into an action.
- **Technical solution:** marginal-gain computation per topic (weight × (100 − mastery) × confidence).
- **Complexity:** S · **Ops cost:** 0 · **Monetization:** Premium (top 1 free).
- **Acceptance:** ≥ 30 % of readiness-screen visits lead to a started practice; recommendation reasons render in 3 languages.

### A4. Transparent smart repetition (P0)
- **Description:** SRS with per-user forgetting curve (P1 calibration); each card shows why it is due ("3 kun oldin xato qildingiz").
- **User benefit:** Remembers more with less time.
- **Technical solution:** SM-2 variant + recall-probability model (`SMART_LEARNING_ENGINE.md §3.1–3.2`).
- **Complexity:** M · **Ops cost:** 0 · **Monetization:** core free; advanced tuning Premium.
- **Acceptance:** 7-day recall on reviewed cards ≥ 85 % (measured by review correctness); golden vectors Dart = Python 100 %.

### A5. Free daily review queue (P0)
- **Description:** A capped daily review (e.g. 15 min) available to free users.
- **User benefit:** The single most effective learning habit is not paywalled.
- **Technical solution:** queue builder with daily cap from `LearningConfig`; Premium removes the cap.
- **Complexity:** S · **Ops cost:** 0 · **Monetization:** upsell for unlimited reviews, not for access.
- **Acceptance:** ≥ 40 % of weekly-active free users complete ≥ 3 review sessions/week.

### A6. Similar-question contrast cards (P1)
- **Description:** Two similar questions side by side; differing words highlighted **and** a reviewed note explaining why the correct answers differ, with rule citations.
- **User benefit:** Stops the classic "I memorised the wrong twin" mistake.
- **Technical solution:** editor-linked `content_similar_pair` (seeded by trigram/embedding similarity, confirmed by an editor); word-level diff (Myers) computed offline in the pack; contrast note goes through the editorial workflow.
- **Complexity:** M · **Ops cost:** $ (editor time) · **Monetization:** 3 pairs/day free, unlimited Premium.
- **Acceptance:** ≥ 80 % of pairs have a reviewed contrast note before launch; error rate on paired questions drops ≥ 30 % after viewing the card (A/B within beta).

### A7. Personal trap-question detector (P1)
- **Description:** "Qopqon" list built from **your** behaviour: questions you got wrong after answering fast, or where you repeatedly choose the same distractor; plus globally hard questions.
- **User benefit:** Targets the questions that actually trick you.
- **Technical solution:** repeated-mistake + response-time rules (§3.5); distractor misconception tags (P1).
- **Complexity:** M · **Ops cost:** 0 · **Monetization:** Premium full list; top 5 free.
- **Acceptance:** precision check: ≥ 60 % of flagged questions are answered wrong again on first retry without review (shows they are real traps); after review, accuracy on them ≥ 70 %.

### A8. Open Journey map (P1)
- **Description:** Original road-style map in the PravaGO style; milestones per topic, checkpoints, final mock exam; **no locks**, "recommended next" glow instead.
- **User benefit:** Motivation of a journey without being blocked from what you need today.
- **Technical solution:** view over plan + mastery; SVG/vector path rendered with `CustomPainter`, virtualised for low-end devices.
- **Complexity:** M · **Ops cost:** 0 · **Monetization:** free; personalised routes Premium.
- **Acceptance:** 0 locked topics (UI test); map renders ≤ 16 ms/frame on reference device; ≥ 50 % of beta users open the map weekly.

### A9. Controller-gesture drills (P1)
- **Description:** Animated traffic-controller (regulirovshchik) positions from all four approach directions, followed by "which movement is allowed for you?" drills.
- **User benefit:** Learns to apply the gesture, not just recognise it.
- **Technical solution:** pre-rendered original 3D-style character sprite sheets (8 angles) in Traffic Lab engine; scenario JSON; instructor review.
- **Complexity:** M · **Ops cost:** $ (art + review) · **Monetization:** basic set free, full drills Premium.
- **Acceptance:** all gesture rules from VM 172/2022 covered with citations; drill accuracy improves ≥ 25 pp from first to third session; ≥ 55 fps on reference device.

### A10. Instructor-reviewed Traffic Lab (P1)
- **Description:** Interactive intersections, lights, signs, driving order; replay with explanation (`INTERACTIVE_SIMULATOR.md`).
- **User benefit:** Understands priority situations that text questions explain poorly.
- **Technical solution:** data-driven scenario engine in Flutter; review workflow; re-review on rule changes.
- **Complexity:** L · **Ops cost:** $ · **Monetization:** preview free, full Premium.
- **Acceptance:** ≥ 40 reviewed scenarios at launch; each with reviewer id and citation; user accuracy on intersection questions +15 pp after 5 scenarios.

### A11. Drive 2.5D drills (P2)
- **Description:** Top-down parking, garage entry, vehicle-dimension drills before investing in full 3D.
- **User benefit:** Useful practical preparation sooner and lighter on low-end phones.
- **Technical solution:** Flame-based 2D physics-lite; 3D engine decided by spike (`INTERACTIVE_SIMULATOR.md §5`).
- **Complexity:** L (2.5D) / XL (3D) · **Ops cost:** $$ · **Monetization:** Premium module.
- **Acceptance:** APK size increase ≤ 5 MB for 2.5D; ≥ 55 fps; practical-exam procedure cited from VM 408/2018 Annex 21 §2 before release.

### A12. Fairer Arena (P1 async, P2 real-time)
- **Description:** Friend challenges on the same question set, weekly leagues later; privacy control over who can challenge you.
- **User benefit:** Social motivation with less cheating. Server-side validation **reduces** cheating; it cannot eliminate it (e.g. answer sharing, a second device).
- **Technical solution:** server picks questions, stores the set, validates answers and timing; plausibility checks (min response time), Play Integrity/App Attest; real-time battles later via Django Channels (no new service).
- **Complexity:** M (async) / L (real-time) · **Ops cost:** $ / $$ · **Monetization:** free core; cosmetic/extra rooms Premium (P2).
- **Acceptance:** 0 client-authoritative scores (security test); suspicious-result rate < 1 % after anti-cheat; challenge acceptance ≥ 30 %.

### A13. Micro video lessons tied to mistakes (P2)
- **Description:** 60–120 s original videos attached to topics and misconception types; suggested right after a related mistake.
- **User benefit:** Short help exactly when needed, not a 45-lesson course.
- **Technical solution:** HLS via CDN, offline download per lesson, subtitles in 3 languages.
- **Complexity:** M (player) + content production · **Ops cost:** $$$ (production) + $ (CDN) · **Monetization:** Premium.
- **Acceptance:** completion ≥ 60 %; accuracy on the related topic +10 pp within 7 days for viewers vs non-viewers.

### A14. Free basic statistics + insights (P0/P1)
- **Description:** Totals, accuracy trend, topic mastery, exam history free; Premium adds weak-topic analysis and mistake patterns. Counters always consistent (single source of truth).
- **User benefit:** Sees progress without paying; insights worth paying for.
- **Technical solution:** derived from `learning_attempt` with materialised daily aggregates; property-based tests for consistency.
- **Complexity:** M · **Ops cost:** 0 · **Monetization:** advanced analytics Premium.
- **Acceptance:** basic stats reachable by free users (UI test); totals equal sum of components in 100 % of property tests.

### A15. Full offline learning by default (P0)
- **Description:** Everything except AI, sync, Arena and purchases works offline from first launch; no setting needed.
- **User benefit:** Works on the bus, in regions with poor coverage, saves mobile data.
- **Technical solution:** signed content packs, Drift, outbox sync (ARCHITECTURE §4.3).
- **Complexity:** L (already in plan) · **Ops cost:** $ (CDN) · **Monetization:** media packs for Premium.
- **Acceptance:** all P0 learning flows pass airplane-mode integration tests; first-run download ≤ 25 MB for text content.

### A16. Honest pricing (P1)
- **Description:** Short non-renewing passes (Model B proposal) with real prices, no countdowns, no guarantees, clear free tier.
- **User benefit:** Trust; no surprise charges.
- **Technical solution:** server-configured plans, store non-renewing products, transparency checklist (MONETIZATION §7).
- **Complexity:** M · **Ops cost:** store fees · **Monetization:** core revenue.
- **Acceptance:** 0 checklist violations in release review; refund requests < 2 % of purchases; price-intent survey in beta.

### A17. Telegram Mini App — lite (P1-lite, O-10)
- **Description:** P1-lite: lightweight quizzes, daily challenge, referral links and promotion of the Android app. P2: full account/progress sync and advanced features. Must not delay the Android MVP.
- **User benefit:** Learn from where people already spend time; continue seamlessly in the app.
- **Technical solution:** Telegram `initData` HMAC validation server-side → PravaGO session; account linking via OTP; lightweight web client reusing the API (Flutter Web or small web bundle — decided by size test).
- **Complexity:** L · **Ops cost:** $ · **Monetization:** funnel to app Premium; in-Mini-App payments only after policy review.
- **Acceptance (P1-lite):** initData validation tests (tampered, expired) pass; bundle first load ≤ 2 s on 4G; ≥ 10 % of Mini App users click through to the Android app. (P2: ≥ 15 % link an account.)

### A18. Fraud-resistant referral (P1)
- **Description:** Both sides get Premium days after the invitee completes onboarding + 20 answered questions.
- **User benefit:** Real value without cash schemes.
- **Technical solution:** server-side referral ledger, device + phone uniqueness, monthly caps, audit log.
- **Complexity:** M · **Ops cost:** 0 · **Monetization:** acquisition at low cost.
- **Acceptance:** fraudulent-referral rate < 3 % (manual audit sample); ≥ 10 % of new users from referrals in beta.

### A19. Cited AI Mentor for every option (P0)
- **Description:** Explains why the right option is right and **each** wrong option is wrong, with VM 172/2022 clause citations; follow-ups; admits uncertainty.
- **User benefit:** Understanding instead of memorising.
- **Technical solution:** RAG + reviewed explanations + separate AI tables + caching (ARCHITECTURE §7).
- **Complexity:** L · **Ops cost:** $$ · **Monetization:** limited free, more under fair use for Premium.
- **Acceptance:** eval set ≥ 100 items: ≥ 95 % instructor-judged correct, 0 fabricated citations; cache hit ≥ 80 %; p95 latency ≤ 4 s for uncached answers.

### A20. Verified content + rule-update monitoring (P0)
- **Description:** Every question cites a clause and version; lex.uz amendments trigger re-review.
- **User benefit:** Learns current rules, not outdated ones.
- **Technical solution:** knowledge versions, revision workflow, monthly (P0 manual) then automated (P1) change detection.
- **Complexity:** M · **Ops cost:** $ (editor time) · **Monetization:** trust → conversion.
- **Acceptance:** 100 % of published questions have a citation; affected questions re-reviewed ≤ 14 days after an amendment.

### A21. Low-end performance budget (P0)
- **Description:** Engineered for 2 GB Android devices.
- **User benefit:** Smooth on cheap phones that most competitors may not optimise for.
- **Technical solution:** per-ABI builds, reduced-effects mode, image budgets, profiling in CI on a device farm/emulator.
- **Complexity:** M (continuous) · **Ops cost:** $ (test device) · **Monetization:** reach.
- **Acceptance:** cold start ≤ 3 s, question transition ≤ 100 ms p95, no frame > 32 ms in scripted flows on the reference device; APK ≤ 30 MB.

### A22. Accessibility (P0)
- **Description:** WCAG 2.2 AA colours (D-DS-2), 200 % text, TalkBack/VoiceOver labels, no colour-only feedback.
- **User benefit:** Usable by older learners and people with low vision.
- **Technical solution:** semantics tests, golden tests at 1.3×/2.0× text scale, contrast tokens.
- **Complexity:** M · **Ops cost:** 0 · **Monetization:** wider audience.
- **Acceptance:** automated contrast checks pass for all tokens; manual screen-reader pass of 10 core flows; no clipped text at 1.3×.

### A23. Privacy-first guest mode (P0)
- **Description:** A trial (3 topics, 3 tickets) without an account or phone number; the rest after signing in (PO decision 2026-12-28); no ad ID; data deletion in-app.
- **User benefit:** Start instantly; trust.
- **Technical solution:** device-bound guest identity, data minimisation, deletion flow (SECURITY §6).
- **Complexity:** S–M · **Ops cost:** 0 · **Monetization:** lower friction → more users.
- **Acceptance:** first question answered without any personal data; store data-safety form declares no tracking; deletion completes end-to-end in tests.

### A24. Instant offline search in 3 scripts (P0)
- **Description:** Search questions, signs and rules by words or sign number, typing in Latin or Cyrillic and finding both.
- **User benefit:** Finds the exact question they saw elsewhere in seconds.
- **Technical solution:** SQLite FTS5 index in the content pack with Latin↔Cyrillic transliteration normalisation.
- **Complexity:** M · **Ops cost:** 0 · **Monetization:** free.
- **Acceptance:** search p95 ≤ 100 ms on reference device; transliteration test set ≥ 200 queries with ≥ 95 % expected hits.
