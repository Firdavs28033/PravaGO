import 'package:flutter/foundation.dart';

import 'keyword_card.dart';

/// A memorising run: a card the learner did not remember goes to the end of
/// the queue and comes back until it is remembered.
@immutable
class KeywordDrill {
  const KeywordDrill._(this.queue, this.total, this.revealed);

  /// Starts with the cards not yet known; when all are known, repeats all.
  factory KeywordDrill.start(List<KeywordCard> cards, Set<String> known) {
    final fresh = [
      for (final c in cards)
        if (!known.contains(c.id)) c,
    ];
    final queue = fresh.isEmpty ? cards : fresh;
    return KeywordDrill._(List.unmodifiable(queue), queue.length, false);
  }

  final List<KeywordCard> queue;
  final int total;
  final bool revealed;

  KeywordCard? get current => queue.firstOrNull;
  int get remembered => total - queue.length;

  KeywordDrill reveal() => KeywordDrill._(queue, total, true);

  KeywordDrill answer({required bool remembered}) => KeywordDrill._(
    List.unmodifiable([...queue.skip(1), if (!remembered) queue.first]),
    total,
    false,
  );
}
