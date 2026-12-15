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
| Weekly activity (`Dinamika`) | Answers per **local calendar day** for the last 7 days, oldest first, ending today; labels follow the real weekdays. |
| Daily accuracy | Correct ÷ answers for each of those days; empty bar on days without answers. |
| Exam history | Finished simulations of the selected category, newest first: result, date, time used, time-out flag, score. Each record stores the exam config code and version (`theory_b@1`) and the pack version. |

## Readiness (learning estimate)

Readiness is a **learning estimate, never a guarantee** (decision D-DS-3). Every place that shows it also shows the label "Taxminiy oʻquv bahosi — imtihondan oʻtish kafolati emas" (uz-Cyrl and ru equivalents); a widget test checks this in all three languages.

- Not shown (ring "—", "Hali baholanmagan") until at least **20 distinct questions** are answered.
- `practice = questions whose latest answer is correct ÷ questions in the category`.
- With no simulations: `readiness = practice`.
- With simulations: `readiness = 0.5 × practice + 0.5 × mean(score of the last 3 simulations)`, where score = correct ÷ question count.
- Clamped to 0–100 %.

This formula is a Phase 3 placeholder that is deliberately simple and conservative (it counts unseen questions as not known). Phase 4 (`SMART_LEARNING_ENGINE.md`) replaces it with the mastery/SRS-based estimate; the label and the "no guarantee" wording stay.

## Exam result

Defined by the category's approved, versioned `ExamConfig` from the signed content pack (`LEGAL_REFERENCES.md`): pass iff `correct ≥ min_correct`; unanswered questions count as not correct; the timer is wall-clock based (`deadline = start + time_limit`), so backgrounding the app cannot pause it, and a time-out ends the exam at exactly the deadline. A category without an approved config cannot start a simulation.
