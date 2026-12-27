import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../core/content/content_providers.dart';
import '../../exam/presentation/exam_providers.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../stats/presentation/stats_providers.dart';
import '../data/attempts_repository.dart';
import '../data/marathon_repository.dart';
import '../data/saved_questions_repository.dart';
import '../domain/content.dart';
import '../domain/question_order.dart';
import '../domain/search.dart';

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

final savedQuestionsRepositoryProvider = Provider<SavedQuestionsRepository>(
  (ref) => DriftSavedQuestionsRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(nowProvider),
  ),
);

/// Bookmarked question ids, most recently saved first.
final savedQuestionIdsProvider =
    AsyncNotifierProvider<SavedQuestionIds, List<String>>(SavedQuestionIds.new);

class SavedQuestionIds extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() =>
      ref.watch(savedQuestionsRepositoryProvider).ids();

  Future<void> toggle(String questionId) async {
    final repo = ref.read(savedQuestionsRepositoryProvider);
    final saved = (await future).contains(questionId);
    await repo.setSaved(questionId, saved: !saved);
    state = AsyncData(await repo.ids());
  }
}

/// Saved questions that are still in the current pack.
final savedQuestionsProvider = FutureProvider<List<PracticeQuestion>>((
  ref,
) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  final ids = await ref.watch(savedQuestionIdsProvider.future);
  return repo == null ? const [] : repo.questionsByQuestionId(ids);
});

final marathonRepositoryProvider = Provider<MarathonRepository>(
  (ref) => DriftMarathonRepository(ref.watch(databaseProvider)),
);

/// The current marathon run of the selected category.
final marathonProvider = FutureProvider<MarathonState?>((ref) async {
  final category = _category(ref);
  final repo = await ref.watch(contentRepositoryProvider.future);
  if (repo == null) return null;
  final runId = await ref.watch(marathonRepositoryProvider).runId(category);
  return MarathonState.compute(
    runId: runId,
    questionIds: await repo.categoryQuestionIds(category),
    results: runId == null
        ? const {}
        : await ref
              .watch(attemptsRepositoryProvider)
              .runResults(PracticeMode.marathon, runId),
  );
});

/// Starts a new run (the old run's answers stay in the history).
Future<String> startMarathon(WidgetRef ref) async {
  final category =
      ref.read(settingsControllerProvider).category ?? LicenceCategory.b;
  final runId = const Uuid().v7();
  await ref.read(marathonRepositoryProvider).start(category, runId);
  ref.invalidate(marathonProvider);
  return runId;
}

final searchProvider = FutureProvider.autoDispose.family<SearchResults, String>(
  (ref, query) async {
    final repo = await ref.watch(contentRepositoryProvider.future);
    return repo == null
        ? SearchResults.empty
        : repo.search(query, _category(ref));
  },
);

/// Identifies a practice session's question source. [limit] shortens a
/// topic test (FR-T-1); null means every question.
typedef PracticeSource = ({PracticeMode mode, String id, int? limit});

final practiceQuestionsProvider = FutureProvider.autoDispose
    .family<List<PracticeQuestion>, PracticeSource>((ref, source) async {
      final repo = await ref.watch(contentRepositoryProvider.future);
      if (repo == null) return const [];
      return switch (source.mode) {
        PracticeMode.topic when source.limit != null =>
          repo.questionsByQuestionId(
            pickForTopicTest(
              await repo.topicQuestionIds(source.id),
              await ref.read(attemptsRepositoryProvider).latestAnswers(),
              source.limit!,
            ),
          ),
        PracticeMode.topic => repo.topicQuestions(source.id),
        PracticeMode.ticket => repo.ticketQuestions(source.id),
        PracticeMode.mistakes => ref.read(mistakesProvider.future),
        // read (not watch): removing a bookmark or answering during the run
        // must not change the running session.
        PracticeMode.saved => ref.read(savedQuestionsProvider.future),
        PracticeMode.marathon => repo.questionsByQuestionId(
          (await ref.read(marathonProvider.future))?.nextLeg ?? const [],
        ),
        PracticeMode.search => repo.questionsByQuestionId([source.id]),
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
    ..invalidate(marathonProvider)
    ..invalidate(learningSnapshotProvider);
}
