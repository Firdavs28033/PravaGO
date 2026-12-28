# Statistics and readiness definitions

Status: Phase 3 (2026-12-15). Implemented in `mobile/lib/features/stats/domain/learning_stats.dart` (pure function, unit-tested against a hand-computed fixture in `mobile/test/unit/learning_stats_test.dart`).

All numbers are computed on the device from the local `attempts` and `exam_sessions` tables, per selected licence category. "In scope" means the attempt's topic belongs to the selected category (A1 includes its own topic plus the shared theory topics). Attempts from practice **and** from exam simulations count.

| Metric | Definition |
|---|---|
| Answered (`Jami savol`) | Every answer given in scope, repeats included. |
| Correct / Wrong | Answers that were / were not correct. Unanswered exam questions are not attempts and are not counted here (they count as "not correct" only in the exam result). |
| Accuracy (`Aniqlik`) | Correct ÷ Answered; shown as "—" with no answers. |
| Distinct answered | Questions answered at least once. |
| Topic mastery (`Mavzular`) | For each topic: questions whose **latest** answer was correct ÷ questions in the topic (from the pack). "Hali javob yoʻq" when no question was answered. |
| Overall progress (Home, `Umumiy progress`) | Questions of the category whose **latest** answer was correct ÷ all its questions in the pack. Plain progress, not the readiness estimate. |
| Weekly activity (`Dinamika`) | Answers per **local calendar day** for the last 7 days, oldest first, ending today; labels follow the real weekdays. Each bar shows its number; a day without answers shows none. |
| Daily accuracy | Correct ÷ answers for each of those days; empty bar on days without answers. |
| Exam history | Finished simulations of the selected category, newest first: result, date, time used, time-out flag, score. Each record stores the exam config code and version (`theory_b@1`) and the pack version. |

## Readiness (learning estimate)

Readiness is a **learning estimate, never a guarantee** (decision D-DS-3). Every place that shows it also shows the label "Taxminiy oʻquv bahosi — imtihondan oʻtish kafolati emas" (uz-Cyrl and ru equivalents); a widget test checks this in all three languages.

Since Phase 4 readiness comes from the learning engine (`SMART_LEARNING_ENGINE.md` §3.8, implementation notes §7):

- Not shown (ring "—", "Hali baholanmagan") until at least **100 answers** in the category and **1 simulation**; the card says which of the two is missing.
- `readiness = clamp(weighted mean topic mastery × sim_factor × coverage_factor)` with a confidence range shown as "Ishonch oraligʻi: a–b %".
- An exam stopped at the mistake limit enters `sim_factor` as `floor(correct × question_count / (correct + incorrect))`, which is always below the pass mark. Its raw count would show how early it stopped, not what the learner knows.
- The Phase 3 placeholder formula (20 distinct questions, practice/simulation blend) was removed.

## Exam result

Defined by the category's approved, versioned `ExamConfig` from the signed content pack (`LEGAL_REFERENCES.md`): pass iff `correct ≥ min_correct`; unanswered questions count as not correct; the timer is wall-clock based (`deadline = start + time_limit`), so backgrounding the app cannot pause it, and a time-out ends the exam at exactly the deadline. The exam also ends, as a fail, at wrong answer number `max_incorrect + 1` (B: 3rd, A1: 5th); questions not answered by then are shown as unanswered. A category without an approved config cannot start a simulation.
