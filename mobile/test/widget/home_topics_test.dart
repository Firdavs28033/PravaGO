import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/core/widgets/readiness_ring.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/practice/presentation/practice_providers.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('home shows overall and per-topic progress; a topic opens its '
      'test', (tester) async {
    setScreen(tester);
    final attempts = MemoryAttemptsRepository();
    await pumpApp(tester, location: Routes.home, attempts: attempts);
    await settle(tester);
    final container = containerOf(tester);
    final topics = container.read(topicsProvider).value!;
    final total = topics.fold(0, (s, t) => s + t.questionCount);
    final topic = topics.first;

    // Half of the first topic answered: correct, plus one wrong answer.
    final right = topic.questionCount ~/ 2;
    for (var i = 0; i <= right; i++) {
      await attempts.record(
        AttemptRecord(
          clientEventId: 'a$i',
          sessionId: 's',
          mode: PracticeMode.topic,
          sourceId: topic.id,
          questionId: 'q$i',
          revisionId: 'r$i',
          topicId: topic.id,
          selectedOptionId: 'o$i',
          isCorrect: i < right,
          packVersion: 1,
          responseMs: 1000,
          answeredAt: testNow,
        ),
      );
    }
    container.invalidate(topicProgressProvider);
    await settle(tester);

    final ring = find.byKey(const ValueKey('home-overall-ring'));
    await tester.scrollUntilVisible(ring, 200);
    expect(tester.widget<ReadinessRing>(ring).value, right / total);
    expect(find.text('$right / $total toʻgʻri'), findsOneWidget);
    for (final t in topics) {
      expect(
        find.byKey(ValueKey('home-topic-${t.id}'), skipOffstage: false),
        findsOneWidget,
      );
    }
    final row = find.byKey(ValueKey('home-topic-${topic.id}'));
    final percent = (right / topic.questionCount * 100).round();
    expect(
      find.descendant(of: row, matching: find.text('$percent%')),
      findsOneWidget,
    );
    expect(find.text('Ilova ishlab chiqilmoqda'), findsNothing);

    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('topic-length-0')));
    await settle(tester);
    expect(find.byType(AnswerOption), findsWidgets);
  });
}
