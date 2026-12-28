import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/features/arena/domain/bot_duel.dart';
import 'package:pravago/features/arena/domain/duel.dart';
import 'package:pravago/features/practice/domain/content.dart';

final _questions = [
  for (var i = 0; i < 10; i++)
    PracticeQuestion(
      revisionId: 'r$i',
      questionId: 'q$i',
      publicCode: '$i',
      topicId: 't',
      stem: '',
      explanation: '',
      synthetic: true,
      choices: [
        AnswerChoice(id: 'ok$i', text: '', isCorrect: true, whyIncorrect: ''),
        AnswerChoice(id: 'no$i', text: '', isCorrect: false, whyIncorrect: ''),
      ],
    ),
];

void main() {
  late DateTime now;
  void pass(Duration d) => now = now.add(d);

  BotDuel duel([DuelBotLevel level = DuelBotLevel.medium, int seed = 1]) =>
      BotDuel(
        level: level,
        questions: _questions,
        clock: () => now,
        random: Random(seed),
      );

  /// Plays [right] right answers and then wrong ones, [each] per question.
  Future<DuelState> play(BotDuel d, int right, Duration each) async {
    late DuelState s;
    for (var i = 0; i < 10; i++) {
      pass(each);
      s = await d.answer('bot', i, i < right ? 'ok$i' : 'no$i');
    }
    return s;
  }

  setUp(() => now = DateTime(2026, 12, 28));

  test('starts after the countdown and shows the bot answering', () async {
    final d = duel(DuelBotLevel.hard);
    var s = await d.poll('bot');
    expect(s.bot, DuelBotLevel.hard);
    expect(s.startsIn, BotDuel.countdown);
    expect(s.remaining, BotDuel.clock);
    expect((s.position, s.revisionId), (0, 'r0'));
    pass(BotDuel.countdown + const Duration(seconds: 12));
    s = await d.poll('bot');
    expect(s.startsIn, Duration.zero);
    expect(s.opponent!.answered, inInclusiveRange(1, 2));
    expect(s.result, isNull);
  });

  test(
    'ends with the last answer, is never rated and can be reviewed',
    () async {
      final d = duel(DuelBotLevel.easy);
      pass(BotDuel.countdown);
      final s = await play(d, 10, const Duration(seconds: 3));
      expect(s.status, DuelStatus.finished);
      expect(s.me.correct, 10);
      expect(s.me.timeMs, 30000);
      expect(s.opponent!.answered, 10);
      expect(s.result!.outcome, DuelOutcome.win);
      expect(s.result!.rated, isFalse);
      expect(s.result!.change, isNull);
      expect(s.review, hasLength(10));
      expect(s.review.every((r) => r.isCorrect), isTrue);
    },
  );

  test('more right answers win, then the faster player', () async {
    // The bot's run depends only on the seed.
    final probe = duel();
    pass(BotDuel.countdown);
    final p = await play(probe, 0, const Duration(seconds: 1));
    final bot = p.opponent!.correct!;
    final botTime = Duration(milliseconds: p.opponent!.timeMs!);
    expect(bot, inInclusiveRange(1, 9));

    Future<DuelOutcome> outcome(int right, Duration total) async {
      final d = duel();
      pass(BotDuel.countdown);
      return (await play(d, right, total ~/ 10)).result!.outcome;
    }

    const margin = Duration(seconds: 5);
    expect(await outcome(bot + 1, botTime + margin), DuelOutcome.win);
    expect(await outcome(bot - 1, botTime - margin), DuelOutcome.loss);
    expect(await outcome(bot, botTime - margin), DuelOutcome.win);
    expect(await outcome(bot, botTime + margin), DuelOutcome.loss);
    expect(await outcome(bot, botTime), DuelOutcome.draw);
  });

  test(
    'the clock ends the duel; late and repeated answers do nothing',
    () async {
      final d = duel();
      pass(BotDuel.countdown + const Duration(seconds: 1));
      await d.answer('bot', 0, 'ok0');
      var s = await d.answer('bot', 0, 'no0');
      expect((s.me.answered, s.me.correct), (1, 1));
      pass(BotDuel.clock);
      s = await d.answer('bot', 1, 'ok1');
      expect(s.status, DuelStatus.finished);
      expect(s.me.answered, 1);
      expect(s.me.timeMs, BotDuel.clock.inMilliseconds);
      expect(s.review[1].optionId, isNull);
      expect((await d.resign('bot'))!.me.resigned, isFalse);
    },
  );

  test('resigning loses', () async {
    final d = duel();
    pass(BotDuel.countdown);
    final s = await d.resign('bot');
    expect(s!.result!.outcome, DuelOutcome.loss);
  });

  test('levels differ in strength and always fit in the clock', () async {
    final average = <double>[];
    for (final level in DuelBotLevel.values) {
      var sum = 0;
      for (var seed = 0; seed < 300; seed++) {
        final d = duel(level, seed);
        pass(BotDuel.countdown);
        final s = await play(d, 0, const Duration(seconds: 1));
        sum += s.opponent!.correct!;
        expect(s.opponent!.timeMs, lessThan(BotDuel.clock.inMilliseconds));
      }
      average.add(sum / 300);
    }
    expect(average[0], closeTo(5.5, 0.5));
    expect(average[1], closeTo(7.5, 0.5));
    expect(average[2], closeTo(9.2, 0.5));
  });
}
