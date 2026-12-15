import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/core/content/content_pack_service.dart';
import 'package:pravago/features/practice/data/content_repository.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

void main() {
  late ContentState state;
  late Directory dir;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('repo_test');
    state = await testPackService(AppConfig.dev(), dir: dir).load();
  });
  tearDownAll(() async {
    await state.database?.close();
    dir.deleteSync(recursive: true);
  });

  ContentRepository repo([AppLanguage lang = AppLanguage.uzLatin]) =>
      ContentRepository(state.database!, language: lang);

  test('the dev pack meets the Phase 2 fixture size', () async {
    expect(await repo().questionCount(), greaterThanOrEqualTo(200));
    final topics = await repo().topics(LicenceCategory.b);
    expect(topics.length, greaterThanOrEqualTo(8));
  });

  test('A1 lists its own topic first, then the shared theory', () async {
    final a1 = await repo().topics(LicenceCategory.a1);
    final b = await repo().topics(LicenceCategory.b);
    expect(a1.first.categorySlug, 'a1');
    expect(a1.length, b.length + 1);
    expect(b.where((t) => t.categorySlug == 'a1'), isEmpty);
  });

  test('topic questions are complete and well formed', () async {
    final topic = (await repo().topics(LicenceCategory.b)).first;
    final qs = await repo().topicQuestions(topic.id);
    expect(qs.length, topic.questionCount);
    for (final q in qs) {
      expect(q.stem, startsWith('[SYNTHETIC]'));
      expect(q.choices.length, inInclusiveRange(2, 5));
      expect(q.choices.where((c) => c.isCorrect).length, 1);
      expect(q.explanation, isNotEmpty);
      expect(q.synthetic, isTrue);
    }
    expect(qs.where((q) => q.media != null), isNotEmpty);
  });

  test('tickets follow the approved B / A1 sizes', () async {
    final b = await repo().tickets(LicenceCategory.b);
    expect(b.length, 10);
    for (final t in b) {
      expect(t.questionCount, 20);
      final qs = await repo().ticketQuestions(t.id);
      expect(qs.length, 20);
      expect(qs.map((q) => q.questionId).toSet().length, 20);
    }
    final a1 = await repo().tickets(LicenceCategory.a1);
    expect(a1.single.categoryCode, 'A1');
  });

  test('all three scripts are present', () async {
    final topic = (await repo().topics(LicenceCategory.b)).first;
    final latn = await repo().topicQuestions(topic.id);
    final cyrl = await repo(AppLanguage.uzCyrillic).topicQuestions(topic.id);
    final ru = await repo(AppLanguage.russian).topicQuestions(topic.id);
    expect(latn.first.revisionId, cyrl.first.revisionId);
    expect(latn.first.stem, contains('ʻ'));
    expect(cyrl.first.stem, contains(RegExp('[ЎўҒғҚқҲҳ]')));
    expect(ru.first.stem, contains(RegExp('[а-яА-Я]')));
    expect(cyrl.first.choices.first.text, isNot(latn.first.choices.first.text));
  });

  test('signs encyclopedia has synthetic art and texts', () async {
    final signs = await repo().signs();
    expect(signs.length, greaterThanOrEqualTo(20));
    expect(signs.map((s) => s.group).toSet().length, greaterThanOrEqualTo(4));
    for (final s in signs) {
      expect(s.synthetic, isTrue);
      expect(String.fromCharCodes(s.media.bytes.take(4)), '<svg');
      expect(s.media.alt, isNotEmpty);
    }
  });

  test('mistakes resolve to current revisions and skip unknown ids', () async {
    final topic = (await repo().topics(LicenceCategory.b)).first;
    final qs = await repo().topicQuestions(topic.id);
    final picked = await repo().questionsByQuestionId([
      qs[3].questionId,
      'not-in-pack',
      qs[1].questionId,
    ]);
    expect(picked.map((q) => q.questionId), [
      qs[3].questionId,
      qs[1].questionId,
    ]);
  });

  test('each category reads its own approved exam config', () async {
    final b = (await repo().examConfig(LicenceCategory.b))!;
    expect(b.id, 'theory_b@1');
    expect(b.licenseCategory, 'B');
    expect(
      (b.questionCount, b.timeLimit.inSeconds, b.minCorrect, b.maxIncorrect),
      (20, 1500, 18, 2),
    );
    expect(b.freeAnswerOrder, isTrue);
    expect(b.unansweredCountsAsIncorrect, isTrue);
    expect(b.legalReference, contains('408'));

    final a1 = (await repo().examConfig(LicenceCategory.a1))!;
    expect(a1.id, 'theory_a1@1');
    expect(
      (a1.questionCount, a1.timeLimit.inSeconds, a1.minCorrect),
      (20, 1500, 16),
    );
  });

  test('exam draws distinct questions spread across the topics', () async {
    for (final cat in [LicenceCategory.b, LicenceCategory.a1]) {
      final topics = await repo().topics(cat);
      final topicIds = {for (final t in topics) t.id};
      final qs = await repo().examQuestions(cat, 20, random: Random(3));
      expect(qs.length, 20);
      expect({for (final q in qs) q.questionId}.length, 20);
      expect(qs.every((q) => topicIds.contains(q.topicId)), isTrue);
      final perTopic = <String, int>{};
      for (final q in qs) {
        perTopic[q.topicId] = (perTopic[q.topicId] ?? 0) + 1;
      }
      // Round-robin: no topic gets more than ceil(20 / topics) questions.
      final cap = (20 / topics.length).ceil();
      expect(perTopic.values.every((n) => n <= cap), isTrue);
    }
    // Same seed, same exam (reproducible goldens / bug reports).
    final x = await repo().examQuestions(
      LicenceCategory.b,
      20,
      random: Random(9),
    );
    final y = await repo().examQuestions(
      LicenceCategory.b,
      20,
      random: Random(9),
    );
    expect(
      [for (final q in x) q.revisionId],
      [for (final q in y) q.revisionId],
    );
  });

  test('a blueprint fixes the per-topic counts', () async {
    final topics = await repo().topics(LicenceCategory.b);
    final bp = {topics[0].slug: 3, topics[1].slug: 2};
    final qs = await repo().examQuestions(
      LicenceCategory.b,
      5,
      random: Random(1),
      blueprint: bp,
    );
    expect(qs.where((q) => q.topicId == topics[0].id).length, 3);
    expect(qs.where((q) => q.topicId == topics[1].id).length, 2);
    expect(ContentRepository.decodeBlueprint('{"a":2,"b":3}'), {
      'a': 2,
      'b': 3,
    });
    expect(ContentRepository.decodeBlueprint(null), isNull);
  });
}
