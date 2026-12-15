# PravaGO Smart Learning Engine

Status: **v0.2** (2026-12-15) — P0 core implemented in Phase 4 (see §7). P1 extensions are in the P1 hardening slot. Extends `ARCHITECTURE.md §6`.

## 1. Principles
1. **Explainable.** Every recommendation carries a `reason_code` and parameters rendered as a sentence in the user's language ("Siz «Chorrahalar» mavzusida shu hafta 4 marta xato qildingiz").
2. **Deterministic and offline.** Same inputs → same outputs, on device (Dart) and server (Python), verified by shared golden vectors.
3. **Configurable.** All weights and thresholds live in a versioned `LearningConfig`.
4. **Honest.** Readiness is a learning estimate with a confidence band, never a pass guarantee.
5. **Never gate content.** The engine recommends; users can open any topic at any time.

## 2. Inputs (per user, from `learning_attempt` + content metadata)
- Correctness, response time, timestamp, question revision, selected option.
- Question difficulty (editorial 1–5, later calibrated from global error rates — P1).
- Topic, exam blueprint weight, editor tags on distractors (for mistake classification — P1).
- Recent simulator results (ExamConfig-specific).

## 3. Components

### 3.1 Spaced repetition + daily review queue (P0)
- SM-2 variant per (user, question): ease factor (min 1.3), interval, repetitions, due date, lapses.
- Quality q ∈ 0..5 from correctness and speed relative to the question's median response time (fast-correct 5, slow-correct 4, correct after earlier lapse 3, wrong 1, wrong twice in a row 0).
- **Daily review queue** = due cards sorted by (overdue days × topic weight), capped by the user's daily time budget (default 15 min ≈ 25 cards).

### 3.2 Forgetting-curve estimation (P1)
- Per card, estimated recall probability `R(t) = exp(−t / S)` where stability `S` is derived from interval history.
- P0 uses population defaults; P1 calibrates per user after ≥ 200 reviews (fit of `S` multiplier by maximum likelihood on observed recalls). Calibration runs on the server; the device receives the multiplier via sync.
- Used to (a) pick reviews whose `R` is near the target retention (default 0.85), (b) feed readiness.

### 3.3 Topic mastery (P0)
`M_t = 100 × shrink( Σ w_i·c_i / Σ w_i )`, where `c_i` ∈ {0,1}, `w_i = decay(age_i) × difficulty_weight_i`, half-life 14 days; `shrink` pulls toward 0.5 with weight `k/(k+n)` (k = 10) when there are few attempts. Confidence = `n/(n+k)`.

### 3.4 Difficulty progression (P1)
Within a topic, select questions whose estimated success probability is in a target band (default 0.6–0.8). Difficulty is calibrated with an Elo-style rating per question (global, server-side) and per user-topic ability.

### 3.5 Mistake classification and repeated-mistake detection
- **P0 repeated mistake:** same question wrong ≥ 2 times in the last 30 days, or same distractor chosen twice → flagged, added to "Confusing questions" and the review queue with priority.
- **P1 classification:** editors tag each distractor with a misconception type (e.g. `sign_confusion`, `priority_rule`, `right_hand_rule`, `speed_limit_value`, `misread_condition`, `marking_confusion`). The engine aggregates by type and recommends Knowledge Center items or Traffic Lab scenarios for the dominant type. If no tag exists, the mistake is "unclassified" — the engine never guesses.

### 3.6 Adaptive question selection (P0)
Candidate score = `α·(1 − M_topic) + β·due_review + γ·repeated_mistake + δ·coverage_gap + ε·blueprint_weight − ζ·recently_seen`; top-k with light randomization (seeded) to avoid monotony. Weights in `LearningConfig`.

### 3.7 Plans: 14-day (P0) and 30-day (P1)
- Inputs: target exam date (optional), daily time budget, current mastery, due reviews.
- Generator allocates per day: reviews → weakest topics → new topics → mini-mock (every 3–4 days) → **final mock examination** on the last day(s).
- Tasks have `kind`, `params`, `reason_code`, estimated minutes. Missed days are re-planned, not punished.
- 30-day plan = same generator, slower pacing and more spaced reviews.

### 3.8 Readiness estimate (P0, configurable)
`readiness = clamp( Σ_t weight_t·M_t × sim_factor × coverage_factor )`
- `sim_factor` from the last N simulator sessions **for the selected category's ExamConfig** (pass margin vs `min_correct`).
- Output: score 0–100 with a confidence band; hidden (shows "Not enough data") until ≥ 100 answers and ≥ 1 simulator run.
- Mandatory label in all languages: "Taxminiy oʻquv bahosi — imtihondan oʻtish kafolati emas".
- Formula weights are versioned; any change is noted in the CHANGELOG.

### 3.9 Explainable recommendations (P0)
Reason codes (initial set): `DUE_REVIEW`, `WEAK_TOPIC`, `REPEATED_MISTAKE`, `NOT_STARTED_TOPIC`, `EXAM_DATE_NEAR`, `MOCK_EXAM_DUE`, `CONFUSION_TYPE` (P1). Each has an ARB message with ICU parameters.

## 4. Journey integration (P1)
The Journey map is a **view** over the plan and mastery: milestones = topics (ordered by a recommended curriculum), checkpoints = adaptive review sessions, final node = mock exam. Locked states are not used; "recommended next" is highlighted instead.

## 5. Data and APIs
- Device: `srs_cards`, `topic_mastery`, `plan`, `plan_tasks`, `readiness_snapshots` (user.db).
- Server: `learning_srs_card`, `learning_topic_mastery`, `learning_plan(_task)`, `learning_readiness_snapshot`, `learning_config`, plus P1 `content_distractor_tag` and `learning_user_calibration` (`DATABASE_SCHEMA.md`).

## 6. Acceptance criteria
- Dart and Python engines agree on 100 % of golden vectors (≥ 200 cases).
- Every task in a generated plan has a reason rendered in all 3 languages.
- Simulated learner profiles: weakest topics receive ≥ 40 % of practice in days 1–5.
- No topic is ever locked (UI test).
- Readiness hidden below data thresholds; label always present (widget tests).
- P1 calibration improves recall prediction (log-loss) vs defaults on beta data, otherwise it stays off.

## 7. Implementation notes (Phase 4, LearningConfig v1)

Code: Python reference `backend/apps/learning/engine.py`; Dart port `mobile/lib/features/learning/domain/learning_engine.dart`; shared vectors `mobile/test/fixtures/learning_vectors.json` (regenerate with `python manage.py make_learning_vectors --out ../mobile/test/fixtures/learning_vectors.json`). Any change to the engine or config must regenerate the vectors and bump `LearningConfig.version` if outputs change.

**Determinism.** Days are local calendar day numbers (integers); ease is in integer thousandths; decay is repeated multiplication by `2^(-1/14)` (no `exp`/`pow`); float expressions use the same order in both languages; randomness is mulberry32 seeded by FNV-1a 32 of a string seed. Result: the 250 vectors match bit for bit.

**Concrete choices (v1):**
- SRS: intervals 1 → 6 → round(interval × ease); a correct answer before the due day does not reschedule; "fast" = ≤ 15 s (fixed until per-question medians come from the server in Phase 5). The card state is a fold over the append-only attempt log, so no `srs_cards` table is stored on the device.
- Review queue cap: daily minutes × 60 / 36 s (15 min ≈ 25 cards).
- Mastery: difficulty weights 0.6/0.8/1.0/1.2/1.4; k = 10; topics never answered show 0.5 (shrinkage prior) but are tagged "not started".
- Repeated mistake: wrong ≥ 2× in 30 days or the same distractor twice; cleared after 2 correct answers in a row.
- Adaptive selection weights α 1.0, β 0.8, γ 1.0, δ 0.6 (unseen questions × topic coverage gap), ε 0.3, ζ 0.7 (answered today), jitter 0.05.
- Readiness: hidden below 100 answers or 0 simulations; `sim_factor = mean(1 + (correct − min_correct)/question_count)` over the last 3 simulations, clamped 0.6–1.1; `coverage_factor = 0.6 + 0.4 × coverage`; range ± 0.25 × (1 − n/(n+200)).
- Plan: built each day from the state at the start of the day (so today's tasks are stable while the learner works); reviews take up to half the budget; confusing questions every 2nd day; a mock exam every 4th day and on the last day (`EXAM_DATE_NEAR` when an exam date is set; the plan then ends the day before the exam); topic tasks of 10 questions go to the topic with the highest `need / (1 + times assigned)`, where need = (1 − mastery) (+0.25 with repeated mistakes) or 0.45 for untouched topics, scaled by blueprint weight. Extra reason code `MAINTAIN_TOPIC` for strong topics; `NEW_QUESTION` is used only for single-question selection.
- Starting test ("Boshlangʻich test", design reference): 10 questions, one per topic, heaviest topics first, medium difficulty first.

**Not done yet (P1 hardening):** forgetting-curve calibration (§3.2), difficulty progression (§3.4), mistake classification (§3.5 P1), Journey (§4), 30-day plan, flashcards, similar-question contrast, trap detector. Server tables (§5) arrive with sync in Phase 5.
