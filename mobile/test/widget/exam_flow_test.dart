import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/exam/data/exam_history_repository.dart';
import 'package:pravago/features/exam/domain/exam_session.dart';
import 'package:pravago/features/exam/presentation/exam_providers.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';
import 'package:pravago/features/stats/presentation/stats_providers.dart';
import 'package:pravago/l10n/gen/app_localizations.dart';

import '../helpers/pump_app.dart';

/// Offline exam simulator flows (the API client fails every request).
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> openExam(WidgetTester tester, {bool confirm = false}) async {
    await tester.scrollUntilVisible(find.text('Imtihon simulyatori'), 200);
    await tester.tap(find.text('Imtihon simulyatori'));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(find.textContaining('kamida 18 ta'), findsOneWidget);
    expect(
      find.text('3 ta xatodan keyin imtihon avtomatik tugaydi'),
      findsOneWidget,
    );
    if (confirm) {
      await tester.tap(find.byType(Switch));
      await tester.pump();
    }
    final start = find.text('Imtihonni boshlash');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(OutlinedButton, 'Yakunlash'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Yakunlash'));
    await tester.pump();
    await settle(tester);
  }

  testWidgets('B exam: 20 questions, no feedback, saved with its config', (
    tester,
  ) async {
    setScreen(tester);
    final attempts = MemoryAttemptsRepository();
    final exams = MemoryExamHistoryRepository();
    await pumpApp(
      tester,
      location: Routes.learn,
      attempts: attempts,
      exams: exams,
    );
    await openExam(tester);
    expect(find.text('25:00'), findsOneWidget);

    final correctIds = await correctOptionIds(tester);
    for (var i = 0; i < 20; i++) {
      final options = find.byType(AnswerOption);
      // Two mistakes are still a pass in category B.
      await tapAnswer(tester, correctIds, correct: i != 4 && i != 11);
      final states = tester
          .widgetList<AnswerOption>(options)
          .map((o) => o.state)
          .toSet();
      // No right/wrong feedback during the simulation.
      expect(states, {AnswerState.neutral});
      expect(
        tester.widgetList<AnswerOption>(options).where((o) => o.highlighted),
        hasLength(1),
      );
      if (i < 19) {
        await tester.tap(find.text('Keyingi javobsiz savol'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }
    }
    await finish(tester);

    final record = exams.records.single;
    const correct = 18;
    expect(attempts.attempts.where((a) => a.isCorrect), hasLength(correct));
    expect(attempts.attempts, hasLength(20));
    expect(
      attempts.attempts.every(
        (a) => a.mode == PracticeMode.exam && a.sourceId == 'theory_b@1',
      ),
      isTrue,
    );
    expect(record.configCode, 'theory_b');
    expect(record.licenseCategory, 'B');
    expect((record.correct, record.unanswered), (correct, 0));
    expect(record.passed, isTrue);
    expect(record.endReason, ExamEndReason.submitted);

    // The two mistakes are listed and open their review.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('exam-wrong-12')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Xato savollar'), findsOneWidget);
    expect(find.byKey(const ValueKey('exam-wrong-5')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey &&
            '${(w.key! as ValueKey).value}'.startsWith('exam-wrong-'),
      ),
      findsNWidgets(2),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('exam-wrong-12')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exam-wrong-12')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<AnswerOption>(find.byType(AnswerOption))
          .map((o) => o.state),
      containsAll([AnswerState.correct, AnswerState.wrong]),
    );
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('$correct / 20 toʻgʻri · kerak: 18'), findsOneWidget);
    expect(find.text('Imtihondan oʻtdingiz'), findsOneWidget);
  });

  testWidgets('B exam fails automatically at the third mistake', (
    tester,
  ) async {
    setScreen(tester);
    final attempts = MemoryAttemptsRepository();
    final exams = MemoryExamHistoryRepository();
    await pumpApp(
      tester,
      location: Routes.learn,
      attempts: attempts,
      exams: exams,
    );
    await openExam(tester);
    final correctIds = await correctOptionIds(tester);
    for (final correct in [true, false, false, false]) {
      expect(find.text('Imtihondan oʻta olmadingiz'), findsNothing);
      await tapAnswer(tester, correctIds, correct: correct);
      final next = find.text('Keyingi javobsiz savol');
      if (next.evaluate().isNotEmpty) {
        await tester.tap(next);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }
    }
    await settle(tester);
    expect(find.text('Imtihondan oʻta olmadingiz'), findsOneWidget);
    expect(find.text('3 ta xato: imtihon toʻxtatildi'), findsOneWidget);
    expect(find.byType(AnswerOption), findsNothing);

    final r = exams.records.single;
    expect(r.endReason, ExamEndReason.mistakeLimit);
    expect((r.correct, r.incorrect, r.unanswered), (1, 3, 16));
    expect(r.passed, isFalse);
    expect(attempts.attempts, hasLength(4)); // unasked ones are not recorded
  });

  testWidgets('time-out ends the exam; unanswered are not correct', (
    tester,
  ) async {
    setScreen(tester);
    var now = testNow;
    final exams = MemoryExamHistoryRepository();
    await pumpApp(tester, location: Routes.learn, exams: exams, now: () => now);
    await openExam(tester);
    await tester.tap(find.byType(AnswerOption).first);
    await tester.pump();
    // Background for longer than the limit, then the next tick.
    now = now.add(const Duration(minutes: 40));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(find.text('Vaqt tugadi'), findsWidgets);
    final r = exams.records.single;
    expect(r.endReason, ExamEndReason.timeUp);
    expect(r.elapsed, const Duration(seconds: 1500));
    expect(r.unanswered, 19);
    expect(r.passed, isFalse);
  });

  testWidgets('confirm mode needs an explicit confirmation', (tester) async {
    setScreen(tester);
    final attempts = MemoryAttemptsRepository();
    final exams = MemoryExamHistoryRepository();
    await pumpApp(
      tester,
      location: Routes.learn,
      attempts: attempts,
      exams: exams,
    );
    await openExam(tester, confirm: true);
    final confirm = find.widgetWithText(FilledButton, 'Javobni tasdiqlash');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.tap(find.byType(AnswerOption).first);
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    await tester.tap(confirm);
    await tester.pump();
    await finish(tester);
    expect(exams.records.single.unanswered, 19);
    expect(attempts.attempts, hasLength(1));
  });

  testWidgets('a category without an approved config cannot start', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(
      tester,
      location: Routes.exam,
      extraOverrides: [examConfigProvider.overrideWith((ref) async => null)],
    );
    await settle(tester);
    expect(
      find.text('Bu toifa uchun imtihon parametrlari tasdiqlanmagan'),
      findsOneWidget,
    );
    expect(find.text('Imtihonni boshlash'), findsNothing);

    // Even a direct link to the simulator refuses to run.
    containerOf(tester).read(routerProvider).go(Routes.examRun(confirm: false));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(
      find.text('Bu toifa uchun imtihon parametrlari tasdiqlanmagan'),
      findsOneWidget,
    );
    expect(find.byType(AnswerOption), findsNothing);
  });

  for (final language in AppLanguage.values) {
    testWidgets('readiness is labelled a learning estimate '
        '(${language.code})', (tester) async {
      setScreen(tester);
      final l = lookupAppLocalizations(language.locale);
      await pumpApp(
        tester,
        settings: AppSettings(
          onboardingDone: true,
          category: LicenceCategory.b,
          language: language,
        ),
        location: Routes.home,
      );
      await settle(tester);
      expect(find.text(l.readinessEstimateLabel), findsOneWidget);
      containerOf(tester).read(routerProvider).go(Routes.stats);
      await tester.pumpAndSettle();
      await settle(tester);
      expect(find.text(l.readinessEstimateLabel), findsOneWidget);
      expect(containerOf(tester).read(learningStatsProvider).value, isNotNull);
    });
  }
}
