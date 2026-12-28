import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/content/content_updater.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/data/marathon_repository.dart';
import 'package:pravago/features/practice/data/saved_questions_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

/// Marathon, saved questions, search and source, all with no network.
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    if (f.evaluate().isEmpty) {
      // Lists build their rows lazily.
      await tester.scrollUntilVisible(
        f,
        150,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  Future<void> leaveQuiz(WidgetTester tester) async {
    await tap(tester, find.byTooltip('Testni yopish'));
    final confirm = find.byKey(const Key('quiz-leave-confirm'));
    if (confirm.evaluate().isNotEmpty) await tap(tester, confirm);
  }

  testWidgets('marathon keeps its place and can restart', (tester) async {
    setScreen(tester);
    final attempts = MemoryAttemptsRepository();
    final runs = MemoryMarathonRepository();
    await pumpApp(
      tester,
      location: Routes.learn,
      attempts: attempts,
      marathon: runs,
    );
    await settle(tester);
    await tap(tester, find.text('Marafon'));
    await tap(tester, find.byKey(const ValueKey('marathon-start')));
    expect(find.text('1 / 50'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tap(tester, find.byType(AnswerOption).first);
      await tap(tester, find.text('Keyingi savol'));
    }
    final firstRun = runs.runs[LicenceCategory.b]!;
    var recorded = await attempts.all();
    expect(recorded, hasLength(2));
    expect(recorded.map((a) => a.mode).toSet(), {PracticeMode.marathon});
    expect(recorded.map((a) => a.sourceId).toSet(), {firstRun});

    await leaveQuiz(tester);
    expect(find.text('Davom ettirish'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('marathon-start')));
    await tap(tester, find.byType(AnswerOption).first);
    recorded = await attempts.all();
    expect(recorded.map((a) => a.questionId).toSet(), hasLength(3));

    await leaveQuiz(tester);
    await tap(tester, find.byKey(const ValueKey('marathon-restart')));
    await tap(tester, find.byKey(const ValueKey('marathon-restart-confirm')));
    expect(runs.runs[LicenceCategory.b], isNot(firstRun));
    expect(find.text('Davom ettirish'), findsNothing);
    // Statistics keep the answers of the earlier run.
    expect(await attempts.all(), hasLength(3));
  });

  testWidgets('save a question, find it in the list, remove it', (
    tester,
  ) async {
    setScreen(tester);
    final saved = MemorySavedQuestionsRepository();
    await pumpApp(tester, location: Routes.learn, saved: saved);
    await settle(tester);
    await tap(tester, find.text('Mavzular boʻyicha testlar'));
    await tap(tester, find.text('Yoʻl belgilari').first);
    await tap(tester, find.byKey(const ValueKey('topic-length-10')));
    expect(find.text('1 / 10'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('save-question')));
    final id = (await saved.ids()).single;

    containerOf(tester).read(routerProvider).go(Routes.saved);
    await settle(tester);
    await tap(tester, find.byIcon(Icons.play_arrow_rounded));
    expect(find.text('1 / 1'), findsOneWidget);
    await leaveQuiz(tester);
    await tap(tester, find.byKey(const ValueKey('save-question')));
    expect(await saved.ids(), isEmpty);
    expect(id, isNotEmpty);
    expect(find.byKey(const ValueKey('save-question')), findsNothing);
  });

  testWidgets('search in Cyrillic opens the question', (tester) async {
    setScreen(tester);
    final attempts = MemoryAttemptsRepository();
    await pumpApp(tester, location: Routes.learn, attempts: attempts);
    await settle(tester);
    await tap(tester, find.byKey(const ValueKey('learn-search')));
    final field = find.byKey(const ValueKey('search-field'));
    await tester.enterText(field, 'чорраҳа');
    await settle(tester);
    expect(find.text('Chorrahalar'), findsWidgets);
    await tap(tester, find.text('Chorrahalar').first);
    await tap(tester, find.byType(AnswerOption).first);
    expect((await attempts.all()).single.mode, PracticeMode.search);
  });

  testWidgets('search says when nothing matches', (tester) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.search);
    await tester.enterText(
      find.byKey(const ValueKey('search-field')),
      'qwzzx" OR *',
    );
    await settle(tester);
    expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
  });

  testWidgets('after an answer every wrong option and the source are shown', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.learn);
    await settle(tester);
    await tap(tester, find.text('Mavzular boʻyicha testlar'));
    await tap(tester, find.text('Chorrahalar'));
    await tap(tester, find.byKey(const ValueKey('topic-length-0')));
    expect(find.byKey(const ValueKey('question-source')), findsNothing);
    expect(find.byKey(const ValueKey('other-options')), findsNothing);
    await tap(tester, find.byType(AnswerOption).first);
    expect(find.byKey(const ValueKey('other-options')), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('question-source')));
    // One line per clause, although the rules are stored in 3 languages.
    expect(find.textContaining('-band'), findsOneWidget);
  });

  testWidgets('a large update asks first', (tester) async {
    setScreen(tester);
    final updater = FakeContentUpdater([
      const ContentUpdateResult(
        ContentUpdateOutcome.needsConfirmation,
        sizeBytes: 20 * 1024 * 1024,
      ),
      const ContentUpdateResult(ContentUpdateOutcome.staged),
    ]);
    await pumpApp(tester, location: Routes.profile, updater: updater);
    await settle(tester);
    updater.calls.clear();
    await tap(tester, find.byKey(const ValueKey('content-update')));
    expect(find.textContaining('20'), findsWidgets);
    expect(updater.calls, [false]);
    await tap(tester, find.byType(FilledButton).last);
    expect(updater.calls, [false, true]);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('without content the learner can download it', (tester) async {
    setScreen(tester);
    final updater = FakeContentUpdater();
    await pumpApp(
      tester,
      config: AppConfig.prod(),
      location: Routes.topics,
      updater: updater,
    );
    await settle(tester);
    updater.calls.clear();
    await tap(tester, find.byIcon(Icons.cloud_download_rounded));
    expect(updater.calls, [false]);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
