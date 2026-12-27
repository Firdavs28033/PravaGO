import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/core/content/content_pack_service.dart';
import 'package:pravago/features/practice/data/content_repository.dart';
import 'package:pravago/features/practice/domain/search.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

void main() {
  test('searchKey matches every shared vector', () {
    final vectors = jsonDecode(
      File('test/fixtures/search_vectors.json').readAsStringSync(),
    ) as List;
    expect(vectors, isNotEmpty);
    for (final v in vectors.cast<Map<String, Object?>>()) {
      expect(searchKey(v['text']! as String), v['key'], reason: '${v['text']}');
    }
  });

  test('letters sent as base + combining mark give the same key', () {
    expect(searchKey('и\u0306у\u0306л'), searchKey('йўл'));
  });

  test('the FTS expression never contains user syntax', () {
    expect(ftsMatch('a'), isNull);
    expect(ftsMatch('  "" * '), isNull);
    expect(ftsMatch('yoʻl" OR ref:x*'), '"yol"* "or"* "ref"* "x"*');
  });

  group('in the dev pack', () {
    late ContentState state;
    late Directory dir;

    setUpAll(() async {
      dir = Directory.systemTemp.createTempSync('search_test');
      state = await testPackService(AppConfig.dev(), dir: dir).load();
    });
    tearDownAll(() async {
      await state.database?.close();
      dir.deleteSync(recursive: true);
    });

    ContentRepository repo(AppLanguage lang) =>
        ContentRepository(state.database!, language: lang);

    test('the same questions are found in all three scripts', () async {
      final r = repo(AppLanguage.uzLatin);
      final byScript = [
        for (final q in ["yo'l belgilari", 'йўл белгилари', 'дорожные знаки'])
          (await r.search(
            q,
            LicenceCategory.b,
          )).questions.map((h) => h.questionId).toSet(),
      ];
      expect(byScript.first, isNotEmpty);
      expect(byScript[1], byScript[0]);
      expect(byScript[2], byScript[0]);
    });

    test('results are shown in the display language', () async {
      final hits = await repo(AppLanguage.russian)
          .search('chorraha', LicenceCategory.b);
      expect(hits.questions.first.stem, contains(RegExp('[а-я]')));
      expect(hits.questions.first.topic, 'Перекрёстки');
    });

    test('prefixes match, signs are found, nonsense is not', () async {
      final r = repo(AppLanguage.uzLatin);
      expect(
        (await r.search('chorr', LicenceCategory.b)).questions,
        isNotEmpty,
      );
      expect(
        (await r.search('ogohlantiruvchi', LicenceCategory.b)).signCodes,
        isNotEmpty,
      );
      expect((await r.search('qwzzx', LicenceCategory.b)).isEmpty, isTrue);
    });

    test('A1-only questions stay out of the B results', () async {
      final r = repo(AppLanguage.uzLatin);
      final a1 = await r.search('mototsikl haydash', LicenceCategory.a1);
      final b = await r.search('mototsikl haydash', LicenceCategory.b);
      expect(a1.questions, isNotEmpty);
      expect(b.questions.length, lessThan(a1.questions.length));
    });
  });
}
