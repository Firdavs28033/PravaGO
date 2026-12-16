import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/learning/data/plan_repository.dart';
import 'package:pravago/features/learning/domain/learning_engine.dart';
import 'package:pravago/features/learning/presentation/learning_providers.dart';
import 'package:pravago/features/learning/presentation/plan_screen.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';
import 'package:pravago/l10n/gen/app_localizations.dart';

import '../helpers/pump_app.dart';

/// Phase 4 flows, offline (the API client fails every request).
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> answerAll(WidgetTester tester) async {
    for (var i = 0; find.byType(AnswerOption).evaluate().isNotEmpty; i++) {
      final target = find.byType(AnswerOption).at(i % 2);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pump();
      await tester.runAsync(() async {});
      final next = find.byType(FilledButton).last;
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
    }
  }

  for (final language in AppLanguage.values) {
    testWidgets('every plan task shows a reason (${language.code})', (
      tester,
    ) async {
      setScreen(tester);
      final l = lookupAppLocalizations(language.locale);
      final plans = MemoryPlanRepository();
      // Some history the day before so the plan has reviews, a repeated
      // mistake, weak and untouched topics.
      final attempts = MemoryAttemptsRepository();
      await pumpApp(
        tester,
        settings: AppSettings(
          onboardingDone: true,
          category: LicenceCategory.b,
          language: language,
        ),
        attempts: attempts,
        plans: plans,
        location: Routes.plan,
      );
      await settle(tester);
      final snap0 = containerOf(tester).read(learningSnapshotProvider).value!;
      final yesterday = testNow.subtract(const Duration(hours: 12));
      final topic = snap0.content.topics.first.info.id;
      final qs = [
        for (final q in snap0.content.questions)
          if (q.topicId == topic) q,
      ];
      var n = 0;
      AttemptRecord rec(LearningQuestion q, bool ok, DateTime at) =>
          AttemptRecord(
            clientEventId: 'e${n++}',
            sessionId: 's',
            mode: PracticeMode.topic,
            sourceId: topic,
            questionId: q.questionId,
            revisionId: 'r-${q.questionId}',
            topicId: topic,
            selectedOptionId: ok ? 'ok' : 'wrong',
            isCorrect: ok,
            packVersion: 2,
            responseMs: 4000,
            answeredAt: at,
          );
      attempts.attempts.addAll([
        rec(qs[0], false, yesterday.subtract(const Duration(days: 1))),
        rec(qs[0], false, yesterday),
        for (var j = 1; j < 6; j++) rec(qs[j], j.isEven, yesterday),
      ]);

      // Setup screen, then create the plan.
      expect(find.text(l.planSetupTitle), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('plan-minutes-30')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('plan-create')));
      await settle(tester);

      expect(find.text(l.planDayOf(1, 14)), findsOneWidget);
      final snap = containerOf(tester).read(learningSnapshotProvider).value!;
      final tasks = snap.todayPlan!.tasks;
      expect(tasks, isNotEmpty);
      expect(
        tasks.map((t) => t.reason),
        containsAll([
          ReasonCode.dueReview,
          ReasonCode.repeatedMistake,
          ReasonCode.weakTopic,
        ]),
      );
      expect(plans.plans[LicenceCategory.b]!.dailyMinutes, 30);
      for (var i = 0; i < tasks.length; i++) {
        final card = find.byKey(ValueKey('plan-task-$i'));
        await tester.scrollUntilVisible(card, 200);
        final reason = tester.widget<Text>(
          find.descendant(
            of: card,
            matching: find.byKey(const ValueKey('plan-task-reason')),
          ),
        );
        expect(reason.data, isNotEmpty);
        expect(reason.data, isNot(contains('{')));
      }
      // Weak-topic reason names the topic and the week's mistakes.
      final weak = tasks.firstWhere((t) => t.reason == ReasonCode.weakTopic);
      expect(
        find.text(
          l.reasonWeakTopic(
            snap.topicName(weak.topic!),
            weak.params['mastery']!,
            weak.params['wrong']!,
          ),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('starting test: 10 questions, then the plan screen', (
    tester,
  ) async {
    setScreen(tester);
    final attempts = MemoryAttemptsRepository();
    await pumpApp(tester, attempts: attempts, location: Routes.placement);
    expect(find.text('Boshlangʻich test'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('placement-start')));
    await settle(tester);
    expect(find.text('1 / 10'), findsOneWidget);
    await answerAll(tester);
    await settle(tester);
    expect(attempts.attempts, hasLength(10));
    expect(
      attempts.attempts.every((a) => a.mode == PracticeMode.placement),
      isTrue,
    );
    // One question from each of 10 different topics.
    expect(attempts.attempts.map((a) => a.topicId).toSet(), hasLength(10));
    await tester.tap(find.text('Tugatish'));
    await settle(tester);
    expect(find.text('Shaxsiy reja tuzamiz'), findsOneWidget);
  });

  testWidgets('home daily task opens today\'s first plan task', (tester) async {
    setScreen(tester);
    final plans = MemoryPlanRepository()
      ..plans[LicenceCategory.b] = PlanSettings(
        startDay: epochDay(testNow),
        dailyMinutes: 15,
      );
    await pumpApp(tester, plans: plans, location: Routes.home);
    await settle(tester);
    final card = find.byKey(const ValueKey('home-daily-task'));
    await tester.scrollUntilVisible(card, 200);
    final play = find.descendant(of: card, matching: find.byType(PlayButton));
    expect(play, findsOneWidget);
    await tester.tap(play);
    await settle(tester);
    // No history yet: the first task is practice in an untouched topic.
    expect(find.text('1 / 10'), findsOneWidget);
  });

  for (final (mode, count) in [('smart', 20), ('quick', 8)]) {
    testWidgets('$mode practice draws $count questions offline', (
      tester,
    ) async {
      setScreen(tester);
      await pumpApp(tester, location: Routes.learn);
      await settle(tester);
      unawaited(
        containerOf(tester)
            .read(routerProvider)
            .push(Routes.practice(mode, 'all', title: mode)),
      );
      await settle(tester);
      expect(find.text('1 / $count'), findsOneWidget);
    });
  }

  testWidgets('review and confusing questions are empty with no history', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.learn);
    await settle(tester);
    unawaited(
      containerOf(tester)
          .read(routerProvider)
          .push(Routes.practice('review', 'queue', title: 'review')),
    );
    await settle(tester);
    expect(find.byType(AnswerOption), findsNothing);
    expect(find.text('review'), findsWidgets);
  });
}
