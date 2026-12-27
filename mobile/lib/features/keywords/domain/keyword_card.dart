import 'package:flutter/foundation.dart';

/// Text in the three app languages, keyed by `AppLanguage.code`.
typedef LocalizedText = Map<String, String>;

@immutable
class KeywordGroup {
  const KeywordGroup({required this.id, required this.name});

  final String id;
  final LocalizedText name;
}

/// One memory card: a short [keyText] that stands for a traffic rule, what it
/// means, and a hook that makes it stick.
@immutable
class KeywordCard {
  const KeywordCard({
    required this.id,
    required this.group,
    required this.keyText,
    required this.title,
    required this.body,
    required this.hook,
    required this.clauses,
    required this.annexes,
  });

  final String id;
  final String group;
  final LocalizedText keyText;
  final LocalizedText title;
  final LocalizedText body;
  final LocalizedText hook;

  /// Clauses and annexes of the traffic rules the card is based on.
  final List<String> clauses;
  final List<String> annexes;
}

/// The bundled set of cards with its review status.
@immutable
class KeywordDeck {
  const KeywordDeck({
    required this.groups,
    required this.cards,
    required this.instructorReviewed,
    required this.rulesEdition,
  });

  factory KeywordDeck.fromJson(Map<String, dynamic> json) {
    if (json['schema'] != 1) {
      throw FormatException('Unknown keyword deck schema: ${json['schema']}');
    }
    LocalizedText text(Object? v) => (v! as Map).cast<String, String>();
    final rules = json['rules'] as Map<String, dynamic>;
    return KeywordDeck(
      instructorReviewed: json['review'] == 'instructor',
      rulesEdition: DateTime.parse(rules['edition'] as String),
      groups: [
        for (final g in (json['groups'] as List).cast<Map<String, dynamic>>())
          KeywordGroup(id: g['id'] as String, name: text(g['name'])),
      ],
      cards: [
        for (final c in (json['cards'] as List).cast<Map<String, dynamic>>())
          KeywordCard(
            id: c['id'] as String,
            group: c['group'] as String,
            keyText: text(c['key']),
            title: text(c['title']),
            body: text(c['text']),
            hook: text(c['hook']),
            clauses: (c['clauses'] as List).cast<String>(),
            annexes: (c['annexes'] as List).cast<String>(),
          ),
      ],
    );
  }

  final List<KeywordGroup> groups;
  final List<KeywordCard> cards;

  /// False until a qualified instructor has approved the cards
  /// (docs/CONTENT_POLICY.md §4).
  final bool instructorReviewed;

  /// Edition of the traffic rules the cards were written from.
  final DateTime rulesEdition;

  /// Cards of [group], or all cards when it is null.
  List<KeywordCard> cardsOf(String? group) => [
    for (final c in cards)
      if (group == null || c.group == group) c,
  ];
}
