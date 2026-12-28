@Tags(['golden'])
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/features/arena/presentation/arena_providers.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/duel_app.dart';
import '../helpers/fake_arena.dart';
import '../helpers/pump_app.dart';

Map<String, Object?> _past(
  String id,
  String? opponent,
  int mine,
  int? theirs,
  String? outcome,
  int change,
) => {
  'id': id,
  'status': outcome == null ? 'open' : 'finished',
  'opponent': opponent == null ? null : {'nickname': opponent, 'rating': 1100},
  'correct': mine,
  'opponent_correct': theirs,
  'result': outcome == null
      ? null
      : {
          'outcome': outcome,
          'rated': true,
          'unrated_reason': '',
          'rating_before': 1100,
          'rating_after': 1100 + change,
        },
};

/// Duel screens (412 x 915 dp) with the dev pack's [SYNTHETIC] questions.
void main() {
  Future<void> shoot(
    WidgetTester tester,
    String name,
    ThemeModeSetting theme,
    String location,
    void Function(FakeArena) prepare,
  ) async {
    setScreen(tester);
    await pumpDuelApp(
      tester,
      location: location,
      count: 10,
      settings: AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        themeMode: theme,
      ),
      prepare: prepare,
    );
    await settleDuel(tester);
    await precacheImages(tester);
    await expectLater(
      find.byType(PravaGoAppFinder.type),
      matchesGoldenFile('goldens/${name}_${theme.name}.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }

  for (final theme in [ThemeModeSetting.light, ThemeModeSetting.dark]) {
    testWidgets('duel lobby ${theme.name}', (tester) async {
      await shoot(tester, 'duel_lobby', theme, Routes.duels, (a) {
        a
          ..rating = 1126
          ..rank = 14
          ..history = [
            _past('a', null, 8, null, null, 0),
            _past('b', 'Ziyrak Burgut 1377', 9, 7, 'win', 11),
            _past('c', 'Sokin Yulduz 2054', 6, 8, 'loss', -9),
            _past('d', 'Jasur Tulpor 7718', 8, 8, 'draw', 0),
          ];
      });
    });

    testWidgets('duel question ${theme.name}', (tester) async {
      await shoot(tester, 'duel_question', theme, Routes.duel(), (a) {
        a
          ..answers.addAll([for (final q in a.questions.take(4)) q.correct])
          ..opponentJoins()
          ..opponentAnswered = 5
          ..opponentCorrect = 3;
      });
    });
  }

  testWidgets('duel search light', (tester) async {
    await shoot(
      tester,
      'duel_search',
      ThemeModeSetting.light,
      Routes.duel(),
      (a) => a.waitedMs = 15000,
    );
  });

  testWidgets('duel result light', (tester) async {
    await shoot(tester, 'duel_result', ThemeModeSetting.light, Routes.duel(), (
      a,
    ) {
      a
        ..answers.addAll([
          for (final (i, q) in a.questions.indexed)
            i == 3 || i == 7 ? 'wrong' : q.correct,
        ])
        ..opponentJoins()
        ..opponentAnswered = 10
        ..opponentCorrect = 6
        ..rating = 1115
        ..finish('win', after: 1126);
    });
  });

  testWidgets('duel leaderboard light', (tester) async {
    await shoot(
      tester,
      'duel_leaderboard',
      ThemeModeSetting.light,
      Routes.duelLeaderboard,
      (a) {
        const names = [
          'Mohir Chavandoz 3310',
          'Tezkor Bars 8126',
          'Ziyrak Burgut 1377',
          'Dadil Sayyoh 4402',
          'Chaqqon Lochin 4821',
          'Sokin Yulduz 2054',
        ];
        a.top = [
          for (final (i, n) in names.indexed)
            {
              'rank': i + 1,
              'nickname': n,
              'rating': 1412 - i * 57,
              'games': 64 - i * 7,
              'is_me': i == 4,
            },
        ];
      },
    );
  });

  /// A guest against a bot: the level sheet, or the duel after [answers].
  Future<void> bot(
    WidgetTester tester,
    String name, {
    required int answers,
    bool sheet = false,
  }) async {
    setScreen(tester);
    var now = testNow;
    await pumpApp(
      tester,
      location: Routes.duels,
      now: () => now,
      extraOverrides: [botRandomProvider.overrideWithValue(() => Random(3))],
    );
    final right = await correctOptionIds(tester);
    await tester.tap(find.byKey(const ValueKey('duel-bot')));
    await settleDuel(tester);
    if (!sheet) {
      await tester.tap(find.byKey(const ValueKey('duel-bot-medium')));
      await settleDuel(tester);
      now = now.add(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 1500));
      await settleDuel(tester);
      for (var i = 0; i < answers; i++) {
        now = now.add(const Duration(seconds: 11));
        await tapAnswer(tester, right, correct: i != 2);
        await settleDuel(tester, const Duration(milliseconds: 150));
      }
    }
    await precacheImages(tester);
    await expectLater(
      find.byType(PravaGoAppFinder.type),
      matchesGoldenFile('goldens/${name}_light.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }

  testWidgets('duel bot levels light', (tester) async {
    await bot(tester, 'duel_bot_levels', answers: 0, sheet: true);
  });

  testWidgets('duel bot question light', (tester) async {
    await bot(tester, 'duel_bot_question', answers: 4);
  });

  testWidgets('duel bot result light', (tester) async {
    await bot(tester, 'duel_bot_result', answers: 10);
  });
}
