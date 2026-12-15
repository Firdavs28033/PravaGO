import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/content/content_providers.dart';
import '../../exam/presentation/exam_providers.dart';
import '../../practice/presentation/practice_providers.dart';
import '../data/plan_repository.dart';
import '../domain/learning_snapshot.dart';

final planRepositoryProvider = Provider<PlanRepository>(
  (ref) => DriftPlanRepository(ref.watch(databaseProvider)),
);

/// Plan settings for the selected category (null = no plan yet).
final planSettingsProvider = FutureProvider<PlanSettings?>(
  (ref) => ref.watch(planRepositoryProvider).load(selectedCategory(ref)),
);

/// Engine state for the selected category; null when no content is loaded.
final learningSnapshotProvider = FutureProvider<LearningSnapshot?>((ref) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  if (repo == null) return null;
  final category = selectedCategory(ref);
  final content = await repo.learningContent(category);
  ref.watch(topicProgressProvider); // recompute after new answers
  final attempts = await ref.watch(attemptsRepositoryProvider).all();
  final exams = await ref.watch(examHistoryProvider.future);
  final plan = await ref.watch(planSettingsProvider.future);
  final config = await ref.watch(examConfigProvider.future);
  return LearningSnapshot.build(
    content: content,
    attempts: attempts,
    examsNewestFirst: exams,
    planSettings: plan,
    now: ref.watch(nowProvider)(),
    mockMinutes: config == null ? 25 : (config.timeLimit.inSeconds + 59) ~/ 60,
  );
});
