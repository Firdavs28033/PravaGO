import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../exam/presentation/exam_providers.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../practice/presentation/practice_providers.dart';
import '../domain/learning_stats.dart';

final learningStatsProvider = FutureProvider<LearningStats>((ref) async {
  final topics = await ref.watch(topicsProvider.future);
  final exams = await ref.watch(examHistoryProvider.future);
  ref.watch(topicProgressProvider); // recompute after new answers
  final attempts = await ref.watch(attemptsRepositoryProvider).all();
  final snapshot = await ref.watch(learningSnapshotProvider.future);
  return LearningStats.compute(
    attempts: attempts,
    exams: exams,
    topics: [for (final t in topics) TopicRef(t.id, t.name, t.questionCount)],
    now: ref.watch(nowProvider)(),
    readiness: snapshot?.readiness,
  );
});
