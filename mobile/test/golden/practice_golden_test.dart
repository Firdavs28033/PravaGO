@Tags(['golden'])
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/learning/data/plan_repository.dart';
import 'package:pravago/features/learning/domain/learning_engine.dart';
import 'package:pravago/features/learning/presentation/learning_providers.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/practice/presentation/practice_providers.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

/// Phase 2 learning screens, rendered from the signed [SYNTHETIC] dev pack
/// (dev flavour, hence the DEV banner and the "test content" note).
///   flutter test --update-goldens --tags golden
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      // SQLite and SVG decoding run real async work.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> open(
    WidgetTester tester,
    String route, {
    ThemeModeSetting theme = ThemeModeSetting.light,
    AppLanguage language = AppLanguage.uzLatin,
    PlanRepository? plans,
    DateTime Function()? now,
  }) async {
    setScreen(tester);
    await pumpApp(
      tester,
      plans: plans,
      now: now,
      settings: AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        themeMode: theme,
        language: language,
      ),
      config: AppConfig.dev(),
      location: Routes.learn,
    );
    unawaited(containerOf(tester).read(routerProvider).push(route));
    await settle(tester);
  }

  Future<void> snap(WidgetTester tester, String name) => expectLater(
    find.byType(PravaGoAppFinder.type),
    matchesGoldenFile('goldens/$name.png'),
  );

  /// Opens a topic test and moves to a question that has an image.
  Future<void> openQuizWithImage(
    WidgetTester tester,
    ThemeModeSetting t,
  ) async {
    await open(tester, Routes.topics, theme: t);
    await tester.tap(find.text('Chorrahalar'));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('topic-length-0')));
    await settle(tester);
    // Questions 3, 6, 9... carry a scene image; answer the first two.
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byType(AnswerOption).first);
      await tester.pump();
      await tester.runAsync(() async {});
      await tester.tap(find.text('Keyingi savol'));
      await settle(tester);
    }
  }

  testWidgets('topics light', (tester) async {
    await open(tester, Routes.topics);
    await snap(tester, 'topics_light');
  });

  testWidgets('tickets light', (tester) async {
    await open(tester, Routes.tickets);
    await snap(tester, 'tickets_light');
  });

  testWidgets('signs light', (tester) async {
    await open(tester, Routes.signs);
    await snap(tester, 'signs_light');
  });

  testWidgets('sign detail light', (tester) async {
    await open(tester, Routes.sign('SYN-3.2'));
    await snap(tester, 'sign_detail_light');
  });

  testWidgets('mistakes empty light', (tester) async {
    await open(tester, Routes.mistakes);
    await snap(tester, 'mistakes_empty_light');
  });

  for (final theme in [ThemeModeSetting.light, ThemeModeSetting.dark]) {
    testWidgets('quiz question ${theme.name}', (tester) async {
      await openQuizWithImage(tester, theme);
      await snap(tester, 'quiz_question_${theme.name}');
    });

    testWidgets('quiz answered ${theme.name}', (tester) async {
      await openQuizWithImage(tester, theme);
      await tester.tap(find.byType(AnswerOption).at(1));
      await tester.pump();
      await tester.runAsync(() async {});
      await settle(tester);
      await snap(tester, 'quiz_answered_${theme.name}');
    });
  }

  testWidgets('quiz result light', (tester) async {
    await open(tester, Routes.tickets);
    await tester.tap(find.text('[SYNTHETIC] Bilet 1'));
    await settle(tester);
    for (var i = 0; i < 20; i++) {
      await tester.tap(find.byType(AnswerOption).at(i % 2));
      await tester.pump();
      await tester.runAsync(() async {});
      final next = find.text(i == 19 ? 'Natijani koʻrish' : 'Keyingi savol');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
    await settle(tester);
    await snap(tester, 'quiz_result_light');
  });

  testWidgets('quiz question ru', (tester) async {
    await open(tester, Routes.topics, language: AppLanguage.russian);
    await tester.tap(find.text('Перекрёстки'));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('topic-length-0')));
    await settle(tester);
    await snap(tester, 'quiz_question_ru');
  });

  /// Opens the B exam intro, starts the simulation and answers [answer]
  /// questions, moving on to the next unanswered one. Answers [wrongAt] are
  /// wrong; the third mistake would end the exam.
  Future<void> startExam(
    WidgetTester tester, {
    ThemeModeSetting theme = ThemeModeSetting.light,
    int answer = 0,
    Set<int> wrongAt = const {4, 11},
  }) async {
    await open(tester, Routes.exam, theme: theme);
    final start = find.text('Imtihonni boshlash');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await settle(tester);
    final correctIds = await correctOptionIds(tester);
    for (var i = 0; i < answer; i++) {
      await tapAnswer(tester, correctIds, correct: !wrongAt.contains(i));
      if (i < answer - 1 || answer < 4) {
        await tester.tap(find.text('Keyingi javobsiz savol'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }
    }
    await settle(tester);
  }

  Future<void> finishExam(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(OutlinedButton, 'Yakunlash'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Yakunlash'));
    await tester.pump();
    await settle(tester);
  }

  testWidgets('exam intro light', (tester) async {
    await open(tester, Routes.exam);
    await snap(tester, 'exam_intro_light');
  });

  for (final theme in [ThemeModeSetting.light, ThemeModeSetting.dark]) {
    testWidgets('exam question ${theme.name}', (tester) async {
      await startExam(tester, theme: theme, answer: 3);
      // Back to question 3 to show a selected (neutral) answer.
      await tester.tap(find.bySemanticsLabel(RegExp('^3-savol')));
      await settle(tester);
      await snap(tester, 'exam_question_${theme.name}');
    });
  }

  testWidgets('exam result light', (tester) async {
    await startExam(tester, answer: 20);
    await finishExam(tester);
    await snap(tester, 'exam_result_light');
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('exam-wrong-12')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await snap(tester, 'exam_result_wrong_light');
  });

  testWidgets('exam stopped by mistakes light', (tester) async {
    await startExam(tester, answer: 8, wrongAt: {2, 5, 7});
    await snap(tester, 'exam_result_mistakes_light');
  });

  for (final theme in [ThemeModeSetting.light, ThemeModeSetting.dark]) {
    testWidgets('home topics ${theme.name}', (tester) async {
      setScreen(tester);
      final attempts = MemoryAttemptsRepository();
      await pumpApp(
        tester,
        attempts: attempts,
        settings: AppSettings(
          onboardingDone: true,
          category: LicenceCategory.b,
          themeMode: theme,
        ),
        config: AppConfig.dev(),
        location: Routes.home,
      );
      await settle(tester);
      final container = containerOf(tester);
      final topics = container.read(topicsProvider).value!;
      for (final (t, topic) in topics.indexed) {
        for (var i = 0; i < topic.questionCount * (9 - t) ~/ 10; i++) {
          await attempts.record(
            AttemptRecord(
              clientEventId: 'a$t-$i',
              sessionId: 's',
              mode: PracticeMode.topic,
              sourceId: topic.id,
              questionId: 'q$t-$i',
              revisionId: 'r$t-$i',
              topicId: topic.id,
              selectedOptionId: 'o',
              isCorrect: true,
              packVersion: 1,
              responseMs: 1000,
              answeredAt: testNow,
            ),
          );
        }
      }
      container.invalidate(topicProgressProvider);
      await settle(tester);
      final last = find.byKey(ValueKey('home-topic-${topics[5].id}'));
      await tester.scrollUntilVisible(last, 200);
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      await snap(tester, 'home_topics_${theme.name}');
    });
  }

  for (final (i, name) in [(0, 'overview'), (1, 'topics'), (2, 'trend')]) {
    testWidgets('stats $name light', (tester) async {
      await startExam(tester, answer: 20);
      await finishExam(tester);
      containerOf(tester).read(routerProvider).go(Routes.stats);
      await settle(tester);
      await tester.tap(find.byType(Tab).at(i));
      await settle(tester);
      await snap(tester, 'stats_${name}_light');
    });
  }

  // Phase 4: study plan and starting test.
  testWidgets('plan setup light', (tester) async {
    await open(tester, Routes.plan);
    await snap(tester, 'plan_setup_light');
  });

  for (final theme in [ThemeModeSetting.light, ThemeModeSetting.dark]) {
    testWidgets('plan today ${theme.name}', (tester) async {
      // Answer a ticket first so the plan has reviews and weak topics.
      var clock = testNow;
      await open(tester, Routes.tickets, theme: theme, now: () => clock);
      await tester.tap(find.text('[SYNTHETIC] Bilet 1'));
      await settle(tester);
      for (var i = 0; i < 20; i++) {
        await tester.tap(find.byType(AnswerOption).at(i % 3 == 0 ? 0 : 1));
        await tester.pump();
        await tester.runAsync(() async {});
        final next = find.byType(FilledButton).last;
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pump(const Duration(milliseconds: 400));
      }
      // The plan starts tomorrow, so today's answers are its history.
      final plans = containerOf(tester).read(planRepositoryProvider);
      await tester.runAsync(
        () => plans.save(
          LicenceCategory.b,
          PlanSettings(startDay: epochDay(testNow) + 1, dailyMinutes: 30),
        ),
      );
      clock = testNow.add(const Duration(days: 1));
      containerOf(tester).invalidate(planSettingsProvider);
      containerOf(tester).read(routerProvider).go(Routes.plan);
      await settle(tester);
      await snap(tester, 'plan_today_${theme.name}');
    });
  }

  // MVP completion: test length, saved questions, marathon, search.
  testWidgets('topic length light', (tester) async {
    await open(tester, Routes.topics);
    await tester.tap(find.text('Chorrahalar'));
    await settle(tester);
    await snap(tester, 'topic_length_light');
  });

  testWidgets('saved light', (tester) async {
    await openQuizWithImage(tester, ThemeModeSetting.light);
    await tester.tap(find.byKey(const ValueKey('save-question')));
    await tester.pump();
    await tester.tap(find.byTooltip('Testni yopish'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz-leave-confirm')));
    await settle(tester);
    containerOf(tester).read(routerProvider).go(Routes.saved);
    await settle(tester);
    await snap(tester, 'saved_light');
  });

  testWidgets('marathon light', (tester) async {
    await open(tester, Routes.marathon);
    await tester.tap(find.byKey(const ValueKey('marathon-start')));
    await settle(tester);
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byType(AnswerOption).at(i % 2));
      await tester.pump();
      await tester.runAsync(() async {});
      await tester.tap(find.text('Keyingi savol'));
      await settle(tester);
    }
    await tester.tap(find.byTooltip('Testni yopish'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz-leave-confirm')));
    await settle(tester);
    await snap(tester, 'marathon_light');
  });

  for (final theme in [ThemeModeSetting.light, ThemeModeSetting.dark]) {
    testWidgets('search ${theme.name}', (tester) async {
      await open(tester, Routes.search, theme: theme);
      await tester.enterText(
        find.byKey(const ValueKey('search-field')),
        'йўл белги',
      );
      await settle(tester);
      await snap(tester, 'search_${theme.name}');
    });
  }

  testWidgets('question source light', (tester) async {
    await openQuizWithImage(tester, ThemeModeSetting.light);
    await tester.tap(find.byType(AnswerOption).at(1));
    await settle(tester);
    final source = find.byKey(const ValueKey('question-source'));
    await tester.ensureVisible(source);
    await tester.pumpAndSettle();
    await tester.tap(source);
    await settle(tester);
    await snap(tester, 'question_source_light');
  });

  testWidgets('placement intro light', (tester) async {
    await open(tester, Routes.placement);
    await snap(tester, 'placement_intro_light');
  });
}
