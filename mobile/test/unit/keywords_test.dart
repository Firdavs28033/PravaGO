import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/keywords/data/keywords_repository.dart';
import 'package:pravago/features/keywords/domain/keyword_card.dart';
import 'package:pravago/features/keywords/domain/keyword_drill.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

KeywordDeck _deck() => KeywordDeck.fromJson(
  jsonDecode(File(keywordsAsset).readAsStringSync()) as Map<String, dynamic>,
);

void main() {
  group('bundled deck', () {
    final deck = _deck();

    test('ids are unique and every group has cards', () {
      expect(deck.cards.map((c) => c.id).toSet(), hasLength(deck.cards.length));
      for (final g in deck.groups) {
        expect(deck.cardsOf(g.id), isNotEmpty, reason: g.id);
      }
      final groups = deck.groups.map((g) => g.id).toSet();
      expect(deck.cards.map((c) => c.group), everyElement(isIn(groups)));
    });

    test('every text exists in all app languages', () {
      final langs = AppLanguage.values.map((l) => l.code);
      for (final (id, text) in [
        for (final g in deck.groups) (g.id, g.name),
        for (final c in deck.cards)
          for (final t in [c.keyText, c.title, c.body, c.hook]) (c.id, t),
      ]) {
        expect(text.keys, unorderedEquals(langs), reason: id);
        for (final v in text.values) {
          expect(v.trim(), isNotEmpty, reason: id);
        }
        // Uzbek apostrophes are ʻ and ʼ (docs/CONTENT_POLICY.md §5).
        expect(text['uz'], isNot(matches(RegExp("['`‘’]"))), reason: id);
        expect(
          text['uz_Cyrl'],
          isNot(matches(RegExp('[ʻʼa-z]'))),
          reason: '$id has Latin letters left in Uzbek Cyrillic',
        );
      }
    });

    test('every card cites the traffic rules', () {
      for (final c in deck.cards) {
        expect([...c.clauses, ...c.annexes], isNotEmpty, reason: c.id);
        for (final n in c.clauses) {
          expect(int.parse(n), inInclusiveRange(1, 186), reason: c.id);
        }
        expect(c.annexes, everyElement(isIn(['1', '2', '3'])), reason: c.id);
      }
    });

    test('is not claimed to be instructor-reviewed', () {
      expect(deck.instructorReviewed, isFalse);
      expect(deck.rulesEdition, DateTime(2026, 10, 30));
    });
  });

  test('an unknown deck schema is refused', () {
    expect(
      () => KeywordDeck.fromJson(const {'schema': 2}),
      throwsFormatException,
    );
  });

  group('drill', () {
    final cards = _deck().cards.take(3).toList();
    final [a, b, c] = [for (final x in cards) x.id];

    test('a forgotten card comes back until it is remembered', () {
      var d = KeywordDrill.start(cards, const {});
      d = d.reveal().answer(remembered: false);
      expect(d.queue.map((x) => x.id), [b, c, a]);
      expect(d.revealed, isFalse);
      expect(d.remembered, 0);
      for (var i = 0; i < 3; i++) {
        d = d.reveal().answer(remembered: true);
      }
      expect(d.current, isNull);
      expect(d.remembered, 3);
    });

    test('skips known cards, or repeats all when all are known', () {
      expect(KeywordDrill.start(cards, {a, c}).queue.map((x) => x.id), [b]);
      expect(KeywordDrill.start(cards, {a, b, c}).total, 3);
    });
  });

  test('memorised cards survive an app restart', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(await DriftKnownKeywordsRepository(db).load(), isEmpty);
    await DriftKnownKeywordsRepository(db).save({'x', 'y'});
    expect(await DriftKnownKeywordsRepository(db).load(), {'x', 'y'});
  });
}
