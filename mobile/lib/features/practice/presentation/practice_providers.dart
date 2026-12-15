import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/content/content_providers.dart';
import '../../exam/presentation/exam_providers.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../stats/presentation/stats_providers.dart';
import '../data/attempts_repository.dart';
import '../domain/content.dart';

final attemptsRepositoryProvider = Provider<AttemptsRepository>(
  (ref) => DriftAttemptsRepository(ref.watch(databaseProvider)),
);

LicenceCategory _category(Ref ref) =>
    ref.watch(settingsControllerProvider.select((s) => s.category)) ??
    LicenceCategory.b;

final topicsProvider = FutureProvider<List<TopicInfo>>((ref) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  return repo == null ? const [] : repo.topics(_category(ref));
});

final ticketsProvider = FutureProvider<List<TicketInfo>>((ref) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  return repo == null ? const [] : repo.tickets(_category(ref));
});

final signsProvider = FutureProvider<List<SignEntry>>((ref) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  return repo == null ? const [] : repo.signs();
});

final topicProgressProvider = FutureProvider<Map<String, TopicProgress>>(
  (ref) => ref.watch(attemptsRepositoryProvider).topicProgress(),
);

final bestTicketScoresProvider = FutureProvider<Map<String, int>>(
  (ref) => ref.watch(attemptsRepositoryProvider).bestTicketScores(),
);

/// Questions to review: latest answer wrong and still in the current pack.
final mistakesProvider = FutureProvider<List<PracticeQuestion>>((ref) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  if (repo == null) return const [];
  final ids = await ref.watch(attemptsRepositoryProvider).mistakeQuestionIds();
  return repo.questionsByQuestionId(ids);
});

/// Identifies a practice session's question source.
typedef PracticeSource = ({PracticeMode mode, String id});

final practiceQuestionsProvider = FutureProvider.autoDispose
    .family<List<PracticeQuestion>, PracticeSource>((ref, source) async {
      final repo = await ref.watch(contentRepositoryProvider.future);
      if (repo == null) return const [];
      return switch (source.mode) {
        PracticeMode.topic => repo.topicQuestions(source.id),
        PracticeMode.ticket => repo.ticketQuestions(source.id),
        PracticeMode.mistakes => ref.read(mistakesProvider.future),
        // Exams are drawn by the exam feature, never through this provider.
        PracticeMode.exam => const <PracticeQuestion>[],
        // Chosen by the learning engine (docs/SMART_LEARNING_ENGINE.md).
        PracticeMode.review ||
        PracticeMode.smart ||
        PracticeMode.quick ||
        PracticeMode.repeated ||
        PracticeMode.placement => repo.questionsByQuestionId(
          // watch (not read): keeps the snapshot alive while it loads. A
          // running quiz keeps its own question list, so a later refresh
          // does not change the session.
          (await ref.watch(learningSnapshotProvider.future))
                  ?.questionIdsFor(source.mode, source.id) ??
              const [],
        ),
      };
    });

/// Refreshes progress views after answers were recorded.
void invalidateProgress(WidgetRef ref) {
  ref
    ..invalidate(topicProgressProvider)
    ..invalidate(learningStatsProvider)
    ..invalidate(examHistoryProvider)
    ..invalidate(bestTicketScoresProvider)
    ..invalidate(mistakesProvider)
    ..invalidate(learningSnapshotProvider);
}
