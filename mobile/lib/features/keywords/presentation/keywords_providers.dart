import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/keywords_repository.dart';
import '../domain/keyword_card.dart';

/// The keyword deck, or null in builds that must not show content without an
/// instructor's review (staging and production, docs/CONTENT_POLICY.md §4).
final keywordDeckProvider = FutureProvider<KeywordDeck?>((ref) async {
  final allowUnreviewed = ref.watch(appConfigProvider).allowsUnreviewedContent;
  final deck = await loadKeywordDeck(rootBundle);
  return deck.instructorReviewed || allowUnreviewed ? deck : null;
});

final knownKeywordsRepositoryProvider = Provider<KnownKeywordsRepository>(
  (ref) => DriftKnownKeywordsRepository(ref.watch(databaseProvider)),
);

/// Ids of the memorised cards.
final knownKeywordsProvider = AsyncNotifierProvider<KnownKeywords, Set<String>>(
  KnownKeywords.new,
);

class KnownKeywords extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() =>
      ref.watch(knownKeywordsRepositoryProvider).load();

  Future<void> setKnown(String id, {required bool known}) async {
    final next = {...await future};
    if (!(known ? next.add(id) : next.remove(id))) return;
    state = AsyncData(next);
    await ref.read(knownKeywordsRepositoryProvider).save(next);
  }
}
