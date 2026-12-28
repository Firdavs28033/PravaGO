import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/content/content_providers.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/exam/data/exam_history_repository.dart';
import 'package:pravago/features/exam/domain/exam_session.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/practice/presentation/practice_providers.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

/// Every main screen on the smallest common phone (320 x 568 dp) with the
/// largest system text (200 %), with real pack content and some history.
/// Each screen is scrolled to its end, so lazily built parts are laid out
/// too: any RenderFlex overflow fails the test.
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> scrollThrough(WidgetTester tester) async {
    final lists = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    if (lists.evaluate().isEmpty) return;
    final position = tester.state<ScrollableState>(lists.first).position;
    for (var i = 0; i < 60 && position.extentAfter > 0; i++) {
      position.jumpTo(
        (position.pixels + 300).clamp(0, position.maxScrollExtent),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<MemoryAttemptsRepository> open(
    WidgetTester tester,
    AppLanguage lang,
    String location, {
    DateTime Function()? now,
  }) async {
    setScreen(tester, size: const Size(320, 568), textScale: 2);
    final attempts = MemoryAttemptsRepository();
    final exams = MemoryExamHistoryRepository();
    for (final (i, reason) in ExamEndReason.values.indexed) {
      final start = testNow.subtract(Duration(days: i));
      await exams.save(
        ExamRecord(
          id: 'e$i',
          configCode: 'theory_b',
          configVersion: 1,
          licenseCategory: 'B',
          packVersion: 4,
          questionCount: 20,
          minCorrect: 18,
          correct: reason == ExamEndReason.submitted ? 19 : 10,
          incorrect: reason == ExamEndReason.submitted ? 1 : 3,
          unanswered: reason == ExamEndReason.submitted ? 0 : 7,
          passed: reason == ExamEndReason.submitted,
          endReason: reason,
          elapsed: const Duration(minutes: 12),
          startedAt: start,
          finishedAt: start.add(const Duration(minutes: 12)),
        ),
      );
    }
    await pumpApp(
      tester,
      settings: AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        language: lang,
      ),
      attempts: attempts,
      exams: exams,
      location: Routes.home,
      now: now,
    );
    await settle(tester);
    final container = containerOf(tester);
    final questions = (await tester.runAsync(() async {
      final repo = (await container.read(contentRepositoryProvider.future))!;
      return repo.questionsByQuestionId(
        await repo.categoryQuestionIds(LicenceCategory.b),
      );
    }))!;
    for (final (i, q) in questions.take(120).indexed) {
      final ok = i % 4 != 0;
      await attempts.record(
        AttemptRecord(
          clientEventId: 'a$i',
          sessionId: 's',
          mode: PracticeMode.topic,
          sourceId: q.topicId,
          questionId: q.questionId,
          revisionId: q.revisionId,
          topicId: q.topicId,
          selectedOptionId: 'o',
          isCorrect: ok,
          packVersion: 4,
          responseMs: 9000,
          answeredAt: testNow.subtract(Duration(days: i % 7)),
        ),
      );
    }
    container
      ..invalidate(topicProgressProvider)
      ..invalidate(mistakesProvider);
    container.read(routerProvider).go(location);
    await settle(tester);
    return attempts;
  }

  for (final lang in AppLanguage.values) {
    for (final route in [
      Routes.language,
      Routes.onboarding,
      Routes.category,
      Routes.home,
      Routes.learn,
      Routes.stats,
      Routes.profile,
      Routes.topics,
      Routes.tickets,
      Routes.mistakes,
      Routes.signs,
      Routes.keywords,
      Routes.marathon,
      Routes.saved,
      Routes.search,
      Routes.plan,
      Routes.placement,
      Routes.exam,
      Routes.locked,
    ]) {
      testWidgets('200% text: $route (${lang.code})', (tester) async {
        await open(tester, lang, route);
        await scrollThrough(tester);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('200% text: statistics tabs (${lang.code})', (tester) async {
      await open(tester, lang, Routes.stats);
      for (var i = 0; i < 3; i++) {
        await tester.ensureVisible(find.byType(Tab).at(i));
        await settle(tester);
        await tester.tap(find.byType(Tab).at(i));
        await settle(tester);
        await scrollThrough(tester);
        expect(tester.takeException(), isNull, reason: 'tab $i');
      }
    });

    testWidgets('200% text: memorising keywords (${lang.code})', (
      tester,
    ) async {
      await open(tester, lang, Routes.keywordDrill(null));
      final reveal = find.byKey(const ValueKey('keyword-reveal'));
      final remembered = find.byKey(const ValueKey('keyword-remembered'));
      var cards = 0;
      while (reveal.evaluate().isNotEmpty) {
        await scrollThrough(tester);
        await tester.tap(reveal);
        await tester.pump();
        await scrollThrough(tester);
        expect(tester.takeException(), isNull, reason: 'card $cards');
        await tester.tap(remembered);
        await tester.pump();
        cards++;
      }
      expect(cards, greaterThan(0));
      await settle(tester);
      await scrollThrough(tester);
      expect(tester.takeException(), isNull, reason: 'finished');
    });

    testWidgets('200% text: practice question, answer and result '
        '(${lang.code})', (tester) async {
      await open(
        tester,
        lang,
        Routes.practice('mistakes', 'all', title: 'Xatolarim', limit: 3),
      );
      await scrollThrough(tester);
      expect(find.byType(AnswerOption), findsWidgets);
      await tester.ensureVisible(find.byType(AnswerOption).first);
      await tester.pump();
      await tester.tap(find.byType(AnswerOption).first);
      await settle(tester);
      await scrollThrough(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('200% text: exam and its result (${lang.code})', (
      tester,
    ) async {
      var now = testNow;
      await open(tester, lang, Routes.examRun(confirm: true), now: () => now);
      await scrollThrough(tester);
      final option = find.byType(AnswerOption).first;
      await tester.ensureVisible(option);
      await tester.pump();
      await tester.tap(option);
      await settle(tester);
      await scrollThrough(tester);
      expect(tester.takeException(), isNull, reason: 'exam');

      now = now.add(const Duration(hours: 2));
      await tester.pump(const Duration(seconds: 2));
      await settle(tester);
      expect(find.byType(AnswerOption), findsNothing);
      await scrollThrough(tester);
      expect(tester.takeException(), isNull, reason: 'result');
    });
  }
}
