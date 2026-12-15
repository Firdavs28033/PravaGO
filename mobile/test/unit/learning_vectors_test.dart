import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/features/learning/domain/learning_engine.dart';

/// Replays every shared golden vector produced by the Python reference
/// engine (backend/apps/learning/vectors.py) and requires identical output.
void main() {
  final data = jsonDecode(
    File('test/fixtures/learning_vectors.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final cases = (data['cases']! as List).cast<Map<String, Object?>>();
  const cfg = LearningConfig.v1;

  test('Dart LearningConfig v1 equals the Python config', () {
    expect(_deepEq(cfg.toJson(), data['config']), isTrue);
  });

  test('at least 200 vectors', () => expect(cases.length, greaterThan(200)));

  for (final c in cases) {
    test('vector ${c['name']}', () {
      final actual = _run(c['kind']! as String, c['input']! as Map, cfg);
      final roundTrip = jsonDecode(jsonEncode(actual));
      expect(
        _deepEq(roundTrip, c['expected']),
        isTrue,
        reason:
            'expected ${jsonEncode(c['expected'])}\n'
            'actual   ${jsonEncode(actual)}',
      );
    });
  }
}

Object? _run(String kind, Map<dynamic, dynamic> inp, LearningConfig cfg) {
  if (kind == 'rng') {
    final seed = fnv1a32(inp['seed'] as String);
    final r = Mulberry32(seed);
    return {
      'seed': seed,
      'values': [for (var i = 0; i < 8; i++) r.next()],
    };
  }
  final p = inp['profile'] as Map;
  final qs = [
    for (final q in p['questions'] as List)
      LQuestion(
        q['id'] as String,
        q['topic'] as String,
        q['difficulty'] as int,
      ),
  ];
  final ts = [
    for (final t in p['topics'] as List)
      LTopic(t['id'] as String, (t['weight'] as num).toDouble()),
  ];
  final ats = [
    for (final a in p['attempts'] as List)
      LAttempt(
        a[0] as String,
        a[1] as String,
        a[2] == 1,
        a[3] as String,
        a[4] as int,
        a[5] as int,
      ),
  ];
  final exs = [
    for (final e in p['exams'] as List)
      LExam(
        e['day'] as int,
        e['correct'] as int,
        e['min_correct'] as int,
        e['question_count'] as int,
      ),
  ];
  final today = inp['today'] as int;
  switch (kind) {
    case 'srs':
      final cards = srsCards(ats, cfg);
      final keys = cards.keys.toList()..sort();
      return [for (final k in keys) cards[k]!.toJson()];
    case 'queue':
      return reviewQueue(
        srsCards(ats, cfg),
        qs,
        ts,
        today,
        inp['daily_minutes'] as int,
        cfg,
      );
    case 'mastery':
      final m = topicMastery(ats, qs, ts, today, cfg);
      return [for (final t in ts) m[t.id]!.toJson()];
    case 'repeated':
      return [for (final x in repeatedMistakes(ats, today, cfg)) x.toJson()];
    case 'select':
      return [
        for (final x in selectQuestions(
          qs,
          ts,
          ats,
          today,
          inp['count'] as int,
          inp['seed'] as String,
          cfg,
          topic: inp['topic'] as String?,
        ))
          x.toJson(),
      ];
    case 'placement':
      return placement(qs, ts, inp['count'] as int, inp['seed'] as String);
    case 'readiness':
      return readiness(ats, exs, qs, ts, today, cfg).toJson();
    case 'plan':
      final before = [
        for (final a in ats)
          if (a.day < today) a,
      ];
      return [
        for (final d in studyPlan(
          qs,
          ts,
          before,
          inp['start_day'] as int,
          today,
          inp['exam_day'] as int?,
          inp['daily_minutes'] as int,
          inp['mock_minutes'] as int,
          cfg,
        ))
          d.toJson(),
      ];
  }
  throw ArgumentError(kind);
}

/// Exact structural equality of decoded JSON (numbers compared with ==).
bool _deepEq(Object? a, Object? b) {
  if (a is Map && b is Map) {
    return a.length == b.length &&
        a.keys.every((k) => b.containsKey(k) && _deepEq(a[k], b[k]));
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEq(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}
