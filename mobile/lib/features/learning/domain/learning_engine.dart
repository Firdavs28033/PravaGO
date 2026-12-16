import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// PravaGO Smart Learning Engine — Dart implementation (Phase 4).
///
/// Mirrors the Python reference `backend/apps/learning/engine.py` line by
/// line; both are checked against the shared golden vectors in
/// `test/fixtures/learning_vectors.json` (docs/SMART_LEARNING_ENGINE.md).
///
/// Determinism rules: days are integers (local calendar days since
/// 1970-01-01); no transcendental functions; float expressions are evaluated
/// in the same order as in Python; SRS ease is kept in integer thousandths;
/// randomness is a seeded mulberry32 generator seeded by FNV-1a.

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

/// Versioned engine parameters (LearningConfig v1).
@immutable
class LearningConfig {
  const LearningConfig._();

  static const v1 = LearningConfig._();

  int get version => 1;

  // srs
  int get startEase => 2500;
  int get minEase => 1300;
  int get fastMs => 15000;
  int get firstInterval => 1;
  int get secondInterval => 6;
  int get secondsPerCard => 36;

  // mastery
  int get masteryK => 10;
  double get decayPerDay => 0.9516951530106196; // 2^(-1/14)
  List<double> get difficultyWeights => const [0.6, 0.8, 1.0, 1.2, 1.4];
  double get weakThreshold => 0.7;

  // repeated
  int get windowDays => 30;
  int get minWrong => 2;
  int get clearStreak => 2;

  // selection
  double get alpha => 1.0;
  double get beta => 0.8;
  double get gamma => 1.0;
  double get delta => 0.6;
  double get epsilon => 0.3;
  double get zeta => 0.7;
  double get jitter => 0.05;
  int get recentDays => 1;

  // readiness
  int get minAnswers => 100;
  int get minExams => 1;
  int get examsWindow => 3;
  int get readinessK => 200;
  double get coverageFloor => 0.6;
  double get simMin => 0.6;
  double get simMax => 1.1;
  double get band => 0.25;

  // plan
  int get planDays => 14;
  int get taskQuestions => 10;
  int get secondsPerQuestion => 36;
  int get maxTopicTasks => 3;
  int get mockEvery => 4;
  int get mistakesEvery => 2;
  int get mistakesMax => 10;
  double get newTopicNeed => 0.45;
  double get repeatedBonus => 0.25;

  /// Same shape as the Python `LEARNING_CONFIG_V1` (checked by a test).
  Map<String, Object?> toJson() => {
    'version': version,
    'srs': {
      'start_ease': startEase,
      'min_ease': minEase,
      'fast_ms': fastMs,
      'first_interval': firstInterval,
      'second_interval': secondInterval,
      'seconds_per_card': secondsPerCard,
    },
    'mastery': {
      'k': masteryK,
      'decay_per_day': decayPerDay,
      'difficulty_weights': difficultyWeights,
      'weak_threshold': weakThreshold,
    },
    'repeated': {
      'window_days': windowDays,
      'min_wrong': minWrong,
      'clear_streak': clearStreak,
    },
    'selection': {
      'alpha': alpha,
      'beta': beta,
      'gamma': gamma,
      'delta': delta,
      'epsilon': epsilon,
      'zeta': zeta,
      'jitter': jitter,
      'recent_days': recentDays,
    },
    'readiness': {
      'min_answers': minAnswers,
      'min_exams': minExams,
      'exams_window': examsWindow,
      'k': readinessK,
      'coverage_floor': coverageFloor,
      'sim_min': simMin,
      'sim_max': simMax,
      'band': band,
    },
    'plan': {
      'days': planDays,
      'task_questions': taskQuestions,
      'seconds_per_question': secondsPerQuestion,
      'max_topic_tasks': maxTopicTasks,
      'mock_every': mockEvery,
      'mistakes_every': mistakesEvery,
      'mistakes_max': mistakesMax,
      'new_topic_need': newTopicNeed,
      'repeated_bonus': repeatedBonus,
    },
  };
}

/// Why something is recommended (rendered as a localized sentence).
enum ReasonCode {
  dueReview('DUE_REVIEW'),
  weakTopic('WEAK_TOPIC'),
  repeatedMistake('REPEATED_MISTAKE'),
  notStartedTopic('NOT_STARTED_TOPIC'),
  newQuestion('NEW_QUESTION'),
  maintainTopic('MAINTAIN_TOPIC'),
  examDateNear('EXAM_DATE_NEAR'),
  mockExamDue('MOCK_EXAM_DUE');

  const ReasonCode(this.code);
  final String code;
}

/// Local calendar day number (days since 1970-01-01) of [t] in local time.
int epochDay(DateTime t) {
  final l = t.toLocal();
  return DateTime.utc(l.year, l.month, l.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

/// Local midnight of an [epochDay] number.
DateTime dayToDate(int day) {
  final u = DateTime.fromMillisecondsSinceEpoch(
    day * Duration.millisecondsPerDay,
    isUtc: true,
  );
  return DateTime(u.year, u.month, u.day);
}

// ---------------------------------------------------------------------------
// Inputs
// ---------------------------------------------------------------------------

@immutable
class LQuestion {
  const LQuestion(this.id, this.topic, this.difficulty);
  final String id;
  final String topic;
  final int difficulty;
}

@immutable
class LTopic {
  const LTopic(this.id, this.weight);
  final String id;
  final double weight;
}

@immutable
class LAttempt {
  const LAttempt(
    this.q,
    this.topic,
    this.correct,
    this.option,
    this.ms,
    this.day,
  );
  final String q;
  final String topic;
  final bool correct;
  final String option;
  final int ms;
  final int day;
}

@immutable
class LExam {
  const LExam(this.day, this.correct, this.minCorrect, this.questionCount);
  final int day;
  final int correct;
  final int minCorrect;
  final int questionCount;
}

// ---------------------------------------------------------------------------
// Seeded randomness
// ---------------------------------------------------------------------------

const _m32 = 0xFFFFFFFF;

int fnv1a32(String text) {
  var h = 0x811C9DC5;
  for (final b in utf8.encode(text)) {
    h ^= b;
    h = (h * 0x01000193) & _m32;
  }
  return h;
}

int _imul(int a, int b) {
  // 32x32-bit multiply, low 32 bits (split to stay exact on every platform).
  final lo = (a & 0xFFFF) * b;
  final hi = ((a >> 16) * b) & 0xFFFF;
  return (lo + (hi << 16)) & _m32;
}

class Mulberry32 {
  Mulberry32(int seed) : _a = seed & _m32;
  int _a;

  double next() {
    _a = (_a + 0x6D2B79F5) & _m32;
    var t = _a;
    t = _imul(t ^ (t >> 15), t | 1);
    t = (t ^ ((t + _imul(t ^ (t >> 7), t | 61)) & _m32)) & _m32;
    return ((t ^ (t >> 14)) & _m32) / 4294967296.0;
  }
}

// ---------------------------------------------------------------------------
// 3.1 Spaced repetition (SM-2 variant)
// ---------------------------------------------------------------------------

class SrsCard {
  SrsCard({
    required this.q,
    required this.topic,
    required this.ease,
    required this.due,
  });

  final String q;
  String topic;
  int reps = 0;
  int interval = 0;
  int ease;
  int due;
  int lapses = 0;
  int? lastDay;
  bool? lastCorrect;

  Map<String, Object?> toJson() => {
    'q': q,
    'topic': topic,
    'reps': reps,
    'interval': interval,
    'ease': ease,
    'due': due,
    'lapses': lapses,
    'last_day': lastDay,
  };
}

/// q in 0..5: fast-correct 5, slow-correct 4, correct after a lapse 3,
/// wrong 1, wrong twice in a row 0.
int srsQuality(SrsCard card, LAttempt a, LearningConfig cfg) {
  if (a.correct) {
    if (card.lastCorrect == false) return 3;
    return a.ms <= cfg.fastMs ? 5 : 4;
  }
  return card.lastCorrect == false ? 0 : 1;
}

/// Folds the chronological attempt log into one card per question.
Map<String, SrsCard> srsCards(List<LAttempt> attempts, LearningConfig cfg) {
  final cards = <String, SrsCard>{};
  for (final a in attempts) {
    final card = cards.putIfAbsent(
      a.q,
      () => SrsCard(q: a.q, topic: a.topic, ease: cfg.startEase, due: a.day),
    )..topic = a.topic;
    if (a.correct &&
        card.lastCorrect == true &&
        card.lastDay != null &&
        a.day < card.due) {
      // Correct again before it was due: no schedule change.
      card.lastDay = a.day;
      continue;
    }
    final q = srsQuality(card, a, cfg);
    if (a.correct) {
      card.reps += 1;
      if (card.reps == 1) {
        card.interval = cfg.firstInterval;
      } else if (card.reps == 2) {
        card.interval = cfg.secondInterval;
      } else {
        card.interval = (card.interval * card.ease + 500) ~/ 1000;
      }
    } else {
      card
        ..reps = 0
        ..interval = cfg.firstInterval
        ..lapses += 1;
    }
    final miss = 5 - q;
    card
      ..ease = math.max(cfg.minEase, card.ease + 100 - miss * (80 + miss * 20))
      ..due = a.day + card.interval
      ..lastDay = a.day
      ..lastCorrect = a.correct;
  }
  return cards;
}

int reviewCap(int dailyMinutes, LearningConfig cfg) =>
    (dailyMinutes * 60) ~/ cfg.secondsPerCard;

/// Due cards (still in the pack) by overdue days × topic weight.
List<String> reviewQueue(
  Map<String, SrsCard> cards,
  List<LQuestion> questions,
  List<LTopic> topics,
  int today,
  int dailyMinutes,
  LearningConfig cfg,
) {
  final inPack = {for (final q in questions) q.id};
  final weight = {for (final t in topics) t.id: t.weight};
  final due = [
    for (final c in cards.values)
      if (inPack.contains(c.q) && c.due <= today) c,
  ];
  double prio(SrsCard c) => -((today - c.due + 1) * (weight[c.topic] ?? 1.0));
  due.sort((a, b) {
    final p = prio(a).compareTo(prio(b));
    if (p != 0) return p;
    final l = b.lapses.compareTo(a.lapses);
    if (l != 0) return l;
    return a.q.compareTo(b.q);
  });
  return [for (final c in due.take(reviewCap(dailyMinutes, cfg))) c.q];
}

// ---------------------------------------------------------------------------
// 3.3 Topic mastery
// ---------------------------------------------------------------------------

class TopicMasteryEstimate {
  TopicMasteryEstimate(this.topic);

  final String topic;
  double mastery = 0.5;
  double confidence = 0;
  int n = 0;
  double coverage = 0;
  int wrongLast7 = 0;

  Map<String, Object?> toJson() => {
    'topic': topic,
    'mastery': mastery,
    'confidence': confidence,
    'n': n,
    'coverage': coverage,
    'wrong_last7': wrongLast7,
  };
}

Map<String, TopicMasteryEstimate> topicMastery(
  List<LAttempt> attempts,
  List<LQuestion> questions,
  List<LTopic> topics,
  int today,
  LearningConfig cfg,
) {
  final k = cfg.masteryK;
  final dw = cfg.difficultyWeights;
  final difficulty = {for (final q in questions) q.id: q.difficulty};
  final size = <String, int>{};
  for (final q in questions) {
    size[q.topic] = (size[q.topic] ?? 0) + 1;
  }
  var maxAge = 0;
  for (final a in attempts) {
    if (today - a.day > maxAge) maxAge = today - a.day;
  }
  final decay = <double>[1.0];
  for (var i = 0; i < maxAge; i++) {
    decay.add(decay.last * cfg.decayPerDay);
  }
  final num = <String, double>{};
  final den = <String, double>{};
  final n = <String, int>{};
  final seen = <String, Set<String>>{};
  final wrong7 = <String, int>{};
  for (final a in attempts) {
    var age = today - a.day;
    if (age < 0) age = 0;
    final d = math.min(5, math.max(1, difficulty[a.q] ?? 3));
    final w = decay[age] * dw[d - 1];
    num[a.topic] = (num[a.topic] ?? 0.0) + (a.correct ? w : 0.0);
    den[a.topic] = (den[a.topic] ?? 0.0) + w;
    n[a.topic] = (n[a.topic] ?? 0) + 1;
    if (difficulty.containsKey(a.q)) {
      seen.putIfAbsent(a.topic, () => <String>{}).add(a.q);
    }
    if (!a.correct && age < 7) wrong7[a.topic] = (wrong7[a.topic] ?? 0) + 1;
  }
  final out = <String, TopicMasteryEstimate>{};
  for (final t in topics) {
    final cnt = n[t.id] ?? 0;
    final res = TopicMasteryEstimate(t.id)
      ..n = cnt
      ..wrongLast7 = wrong7[t.id] ?? 0;
    if (cnt > 0 && den[t.id]! > 0) {
      final raw = num[t.id]! / den[t.id]!;
      res
        ..mastery = (raw * cnt + 0.5 * k) / (cnt + k)
        ..confidence = cnt / (cnt + k);
    }
    final total = size[t.id] ?? 0;
    if (total > 0) res.coverage = (seen[t.id]?.length ?? 0) / total;
    out[t.id] = res;
  }
  return out;
}

// ---------------------------------------------------------------------------
// 3.5 Repeated mistakes
// ---------------------------------------------------------------------------

@immutable
class RepeatedMistake {
  const RepeatedMistake(this.q, this.wrong);
  final String q;
  final int wrong;

  Map<String, Object?> toJson() => {'q': q, 'wrong': wrong};
}

/// Wrong ≥ 2 times in the window, or the same distractor chosen twice
/// (ever); cleared after `clearStreak` correct answers in a row.
List<RepeatedMistake> repeatedMistakes(
  List<LAttempt> attempts,
  int today,
  LearningConfig cfg,
) {
  final wrongWindow = <String, int>{};
  final distractor = <String, int>{};
  final twice = <String>{};
  final streak = <String, int>{};
  final order = <String>[];
  for (final a in attempts) {
    if (!streak.containsKey(a.q)) order.add(a.q);
    if (a.correct) {
      streak[a.q] = (streak[a.q] ?? 0) + 1;
      continue;
    }
    streak[a.q] = 0;
    if (today - a.day < cfg.windowDays) {
      wrongWindow[a.q] = (wrongWindow[a.q] ?? 0) + 1;
    }
    final key = '${a.q}\u0000${a.option}';
    distractor[key] = (distractor[key] ?? 0) + 1;
    if (distractor[key]! >= 2) twice.add(a.q);
  }
  final out = <RepeatedMistake>[];
  for (final q in order) {
    if (streak[q]! >= cfg.clearStreak) continue;
    final w = wrongWindow[q] ?? 0;
    if (w >= cfg.minWrong || twice.contains(q)) out.add(RepeatedMistake(q, w));
  }
  out.sort((a, b) {
    final c = b.wrong.compareTo(a.wrong);
    return c != 0 ? c : a.q.compareTo(b.q);
  });
  return out;
}

// ---------------------------------------------------------------------------
// 3.6 Adaptive selection
// ---------------------------------------------------------------------------

@immutable
class SelectedQuestion {
  const SelectedQuestion(this.q, this.topic, this.score, this.reason);
  final String q;
  final String topic;
  final double score;
  final ReasonCode reason;

  Map<String, Object?> toJson() => {
    'q': q,
    'topic': topic,
    'score': score,
    'reason': reason.code,
  };
}

List<SelectedQuestion> selectQuestions(
  List<LQuestion> questions,
  List<LTopic> topics,
  List<LAttempt> attempts,
  int today,
  int count,
  String seed,
  LearningConfig cfg, {
  String? topic,
}) {
  final cards = srsCards(attempts, cfg);
  final mastery = topicMastery(attempts, questions, topics, today, cfg);
  final repeated = {
    for (final x in repeatedMistakes(attempts, today, cfg)) x.q,
  };
  var maxW = 0.0;
  for (final t in topics) {
    if (t.weight > maxW) maxW = t.weight;
  }
  final weight = {for (final t in topics) t.id: t.weight};
  final rng = Mulberry32(fnv1a32(seed));
  final sorted = [...questions]..sort((a, b) => a.id.compareTo(b.id));
  final scored = <SelectedQuestion>[];
  for (final q in sorted) {
    if (topic != null && q.topic != topic) continue;
    final mt = mastery[q.topic];
    if (mt == null) continue;
    final card = cards[q.id];
    final due = card != null && card.due <= today ? 1.0 : 0.0;
    final rep = repeated.contains(q.id) ? 1.0 : 0.0;
    final gap = card == null ? 1.0 - mt.coverage : 0.0;
    final bw = maxW > 0 ? weight[q.topic]! / maxW : 1.0;
    final recent =
        card != null &&
            card.lastDay != null &&
            today - card.lastDay! < cfg.recentDays
        ? 1.0
        : 0.0;
    final jitter = rng.next() * cfg.jitter;
    final tWeak = cfg.alpha * (1.0 - mt.mastery);
    final tDue = cfg.beta * due;
    final tRep = cfg.gamma * rep;
    final tGap = cfg.delta * gap;
    var s = tWeak + tDue;
    s = s + tRep;
    s = s + tGap;
    s = s + cfg.epsilon * bw;
    s = s - cfg.zeta * recent;
    s = s + jitter;
    var reason = ReasonCode.dueReview;
    var best = tDue;
    if (tRep > best) {
      reason = ReasonCode.repeatedMistake;
      best = tRep;
    }
    if (tWeak > best) {
      reason = ReasonCode.weakTopic;
      best = tWeak;
    }
    if (tGap > best) {
      reason = mt.n == 0 ? ReasonCode.notStartedTopic : ReasonCode.newQuestion;
      best = tGap;
    }
    scored.add(SelectedQuestion(q.id, q.topic, s, reason));
  }
  scored.sort((a, b) {
    final c = b.score.compareTo(a.score);
    return c != 0 ? c : a.q.compareTo(b.q);
  });
  return scored.take(count).toList();
}

// ---------------------------------------------------------------------------
// Placement test ("Boshlangʻich test")
// ---------------------------------------------------------------------------

/// One medium-difficulty question per topic (heaviest topics first),
/// round-robin until [count].
List<String> placement(
  List<LQuestion> questions,
  List<LTopic> topics,
  int count,
  String seed,
) {
  final rng = Mulberry32(fnv1a32(seed));
  final pools = {for (final t in topics) t.id: <(int, double, String)>[]};
  final sorted = [...questions]..sort((a, b) => a.id.compareTo(b.id));
  for (final q in sorted) {
    final r = rng.next();
    pools[q.topic]?.add(((q.difficulty - 3).abs(), r, q.id));
  }
  for (final p in pools.values) {
    p.sort((a, b) {
      var c = a.$1.compareTo(b.$1);
      if (c != 0) return c;
      c = a.$2.compareTo(b.$2);
      return c != 0 ? c : a.$3.compareTo(b.$3);
    });
  }
  final order = List.generate(topics.length, (i) => i)
    ..sort((a, b) {
      final c = topics[b].weight.compareTo(topics[a].weight);
      return c != 0 ? c : a.compareTo(b);
    });
  final out = <String>[];
  var pos = 0;
  while (out.length < count) {
    var took = false;
    for (final i in order) {
      final pool = pools[topics[i].id]!;
      if (pos < pool.length && out.length < count) {
        out.add(pool[pos].$3);
        took = true;
      }
    }
    if (!took) break;
    pos++;
  }
  return out;
}

// ---------------------------------------------------------------------------
// 3.8 Readiness estimate
// ---------------------------------------------------------------------------

enum ReadinessState { needAnswers, needExam, ok }

@immutable
class ReadinessEstimate {
  const ReadinessEstimate({
    required this.state,
    required this.answers,
    required this.exams,
    this.value,
    this.low,
    this.high,
    this.mastery,
    this.coverage,
    this.simFactor,
  });

  final ReadinessState state;
  final int answers;
  final int exams;
  final double? value;
  final double? low;
  final double? high;
  final double? mastery;
  final double? coverage;
  final double? simFactor;

  Map<String, Object?> toJson() => {
    'state': switch (state) {
      ReadinessState.needAnswers => 'need_answers',
      ReadinessState.needExam => 'need_exam',
      ReadinessState.ok => 'ok',
    },
    'answers': answers,
    'exams': exams,
    if (state == ReadinessState.ok) ...{
      'value': value,
      'low': low,
      'high': high,
      'mastery': mastery,
      'coverage': coverage,
      'sim_factor': simFactor,
    },
  };
}

ReadinessEstimate readiness(
  List<LAttempt> attempts,
  List<LExam> exams,
  List<LQuestion> questions,
  List<LTopic> topics,
  int today,
  LearningConfig cfg,
) {
  final ids = {for (final q in questions) q.id};
  final topicIds = {for (final t in topics) t.id};
  final scoped = [
    for (final a in attempts)
      if (topicIds.contains(a.topic)) a,
  ];
  final n = scoped.length;
  if (n < cfg.minAnswers) {
    return ReadinessEstimate(
      state: ReadinessState.needAnswers,
      answers: n,
      exams: exams.length,
    );
  }
  if (exams.length < cfg.minExams) {
    return ReadinessEstimate(
      state: ReadinessState.needExam,
      answers: n,
      exams: exams.length,
    );
  }
  final mastery = topicMastery(scoped, questions, topics, today, cfg);
  var num = 0.0;
  var den = 0.0;
  for (final t in topics) {
    num = num + t.weight * mastery[t.id]!.mastery;
    den = den + t.weight;
  }
  final wm = den > 0 ? num / den : 0.0;
  final seen = {
    for (final a in scoped)
      if (ids.contains(a.q)) a.q,
  };
  final coverage = ids.isNotEmpty ? seen.length / ids.length : 0.0;
  final covFactor = cfg.coverageFloor + (1.0 - cfg.coverageFloor) * coverage;
  final window = exams.sublist(math.max(0, exams.length - cfg.examsWindow));
  var total = 0.0;
  for (final e in window) {
    total = total + (1.0 + (e.correct - e.minCorrect) / e.questionCount);
  }
  var sim = total / window.length;
  sim = math.min(cfg.simMax, math.max(cfg.simMin, sim));
  var value = wm * sim * covFactor;
  value = math.min(1.0, math.max(0.0, value));
  final conf = n / (n + cfg.readinessK);
  final half = cfg.band * (1.0 - conf);
  return ReadinessEstimate(
    state: ReadinessState.ok,
    answers: n,
    exams: exams.length,
    value: value,
    low: math.max(0.0, value - half),
    high: math.min(1.0, value + half),
    mastery: wm,
    coverage: coverage,
    simFactor: sim,
  );
}

// ---------------------------------------------------------------------------
// 3.7 Study plan (14 days, P0)
// ---------------------------------------------------------------------------

enum PlanTaskKind {
  review('review'),
  mistakes('mistakes'),
  topic('topic'),
  mockExam('mock_exam');

  const PlanTaskKind(this.code);
  final String code;
}

@immutable
class PlanTask {
  const PlanTask({
    required this.kind,
    required this.count,
    required this.minutes,
    required this.reason,
    this.topic,
    this.params = const {},
  });

  final PlanTaskKind kind;
  final int count;
  final int minutes;
  final ReasonCode reason;
  final String? topic;
  final Map<String, int> params;

  Map<String, Object?> toJson() => {
    'kind': kind.code,
    'topic': topic,
    'count': count,
    'minutes': minutes,
    'reason': reason.code,
    'params': params,
  };
}

@immutable
class PlanDay {
  const PlanDay(this.day, this.index, this.tasks);

  final int day;
  final int index;
  final List<PlanTask> tasks;

  Map<String, Object?> toJson() => {
    'day': day,
    'index': index,
    'tasks': [for (final t in tasks) t.toJson()],
  };
}

int planEndDay(int startDay, int? examDay, LearningConfig cfg) {
  var end = startDay + cfg.planDays - 1;
  if (examDay != null && examDay - 1 < end) {
    end = math.max(startDay, examDay - 1);
  }
  return end;
}

/// Plan from [today] to the plan's last day, built from the learner's state
/// as of the start of [today] (callers pass attempts before today). Missed
/// days are simply re-planned: the plan is always regenerated.
List<PlanDay> studyPlan(
  List<LQuestion> questions,
  List<LTopic> topics,
  List<LAttempt> attempts,
  int startDay,
  int today,
  int? examDay,
  int dailyMinutes,
  int mockMinutes,
  LearningConfig cfg,
) {
  final spc = cfg.secondsPerCard;
  final spq = cfg.secondsPerQuestion;
  final cards = srsCards(attempts, cfg);
  final inPack = {for (final q in questions) q.id};
  final mastery = topicMastery(attempts, questions, topics, today, cfg);
  final repeated = [
    for (final x in repeatedMistakes(attempts, today, cfg))
      if (inPack.contains(x.q)) x,
  ];
  final repTopics = {
    for (final x in repeated)
      if (cards[x.q] != null) cards[x.q]!.topic,
  };
  var maxW = 0.0;
  for (final t in topics) {
    if (t.weight > maxW) maxW = t.weight;
  }
  final need = <double>[];
  for (final t in topics) {
    final mt = mastery[t.id]!;
    double base;
    if (mt.n == 0) {
      base = cfg.newTopicNeed;
    } else {
      base = 1.0 - mt.mastery;
      if (repTopics.contains(t.id)) base = base + cfg.repeatedBonus;
    }
    final bw = maxW > 0 ? t.weight / maxW : 1.0;
    need.add(base * (0.5 + 0.5 * bw));
  }
  final assigned = List.filled(topics.length, 0);
  final dueDays = [
    for (final c in cards.values)
      if (inPack.contains(c.q)) c.due,
  ]..sort();
  var reviewed = 0;
  final end = planEndDay(startDay, examDay, cfg);
  final days = <PlanDay>[];
  for (var d = math.max(today, startDay); d <= end; d++) {
    final idx = d - startDay;
    var budget = dailyMinutes * 60;
    final tasks = <PlanTask>[];
    final isFinal = d == end;
    final isMock = isFinal || (idx + 1) % cfg.mockEvery == 0;
    var dueTotal = 0;
    for (final x in dueDays) {
      if (x <= d) dueTotal++;
    }
    final cap = math.max(1, (budget ~/ 2) ~/ spc);
    final rcount = math.min(cap, dueTotal - reviewed);
    if (rcount > 0) {
      reviewed += rcount;
      budget -= rcount * spc;
      tasks.add(
        PlanTask(
          kind: PlanTaskKind.review,
          count: rcount,
          minutes: _ceil(rcount * spc, 60),
          reason: ReasonCode.dueReview,
          params: {'count': rcount},
        ),
      );
    }
    if (repeated.isNotEmpty && idx % cfg.mistakesEvery == 0) {
      final mc = math.min(repeated.length, cfg.mistakesMax);
      budget -= mc * spq;
      tasks.add(
        PlanTask(
          kind: PlanTaskKind.mistakes,
          count: mc,
          minutes: _ceil(mc * spq, 60),
          reason: ReasonCode.repeatedMistake,
          params: {'count': mc},
        ),
      );
    }
    if (isMock) {
      budget -= mockMinutes * 60;
      tasks.add(
        isFinal && examDay != null
            ? PlanTask(
                kind: PlanTaskKind.mockExam,
                count: 0,
                minutes: mockMinutes,
                reason: ReasonCode.examDateNear,
                params: {'days_left': examDay - d},
              )
            : PlanTask(
                kind: PlanTaskKind.mockExam,
                count: 0,
                minutes: mockMinutes,
                reason: ReasonCode.mockExamDue,
              ),
      );
    }
    final tq = cfg.taskQuestions;
    var topicTasks = 0;
    while (topics.isNotEmpty &&
        topicTasks < cfg.maxTopicTasks &&
        (budget >= tq * spq || (topicTasks == 0 && !isMock))) {
      var best = 0;
      var bestV = need[0] / (1 + assigned[0]);
      for (var i = 1; i < topics.length; i++) {
        final v = need[i] / (1 + assigned[i]);
        if (v > bestV) {
          best = i;
          bestV = v;
        }
      }
      assigned[best] += 1;
      topicTasks++;
      budget -= tq * spq;
      final t = topics[best];
      final mt = mastery[t.id]!;
      ReasonCode reason;
      Map<String, int> params;
      if (mt.n == 0) {
        reason = ReasonCode.notStartedTopic;
        params = const {};
      } else if (mt.mastery < cfg.weakThreshold) {
        reason = ReasonCode.weakTopic;
        params = {
          'mastery': (mt.mastery * 100 + 0.5).floor(),
          'wrong': mt.wrongLast7,
        };
      } else {
        reason = ReasonCode.maintainTopic;
        params = {'mastery': (mt.mastery * 100 + 0.5).floor()};
      }
      tasks.add(
        PlanTask(
          kind: PlanTaskKind.topic,
          count: tq,
          minutes: _ceil(tq * spq, 60),
          reason: reason,
          topic: t.id,
          params: params,
        ),
      );
    }
    days.add(PlanDay(d, idx, tasks));
  }
  return days;
}

int _ceil(int a, int b) => (a + b - 1) ~/ b;
