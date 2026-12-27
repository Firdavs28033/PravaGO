import 'dart:math';

import 'package:flutter/foundation.dart';

import 'content.dart';

/// Picks [count] questions for a short topic test: new questions first (in
/// the editors' order), then the ones last answered wrong, then the ones
/// answered longest ago. Repeating a short test therefore walks through the
/// whole topic.
List<String> pickForTopicTest(
  List<String> ids,
  Map<String, LatestAnswer> latest,
  int count,
) {
  final order = {for (final (i, id) in ids.indexed) id: i};
  int group(String id) => switch (latest[id]) {
    null => 0,
    (correct: false, at: _) => 1,
    _ => 2,
  };
  final sorted = [...ids]
    ..sort((a, b) {
      final byGroup = group(a).compareTo(group(b));
      if (byGroup != 0) return byGroup;
      final (la, lb) = (latest[a], latest[b]);
      if (la != null && lb != null) {
        final byTime = la.at.compareTo(lb.at);
        if (byTime != 0) return byTime;
      }
      return order[a]!.compareTo(order[b]!);
    });
  return sorted.take(count).toList();
}

/// One marathon run: every question of the category once, in an order that
/// is fixed for the run and different between runs.
@immutable
class MarathonState {
  const MarathonState._({
    required this.runId,
    required this.total,
    required this.correct,
    required this.remaining,
  });

  factory MarathonState.compute({
    required String? runId,
    required List<String> questionIds,
    required Map<String, bool> results,
  }) {
    final ids = [...questionIds]..sort();
    if (runId != null) ids.shuffle(Random(_seed(runId)));
    return MarathonState._(
      runId: runId,
      total: ids.length,
      // Questions removed from the bank since no longer count.
      correct: ids.where((id) => results[id] ?? false).length,
      remaining: [
        for (final id in ids)
          if (!results.containsKey(id)) id,
      ],
    );
  }

  /// Questions per leg: a short enough stretch to finish in one sitting and
  /// to hold in memory on a 2 GB phone, whatever the size of the bank.
  static const legSize = 50;

  /// Null until the first run is started.
  final String? runId;
  final int total;
  final int correct;
  final List<String> remaining;

  int get answered => total - remaining.length;
  bool get started => runId != null && answered > 0;
  bool get finished => total > 0 && remaining.isEmpty;
  List<String> get nextLeg => remaining.take(legSize).toList();

  /// Stable across app launches (unlike `String.hashCode`).
  static int _seed(String runId) =>
      runId.codeUnits.fold(17, (h, c) => (h * 31 + c) & 0x3fffffff);
}
