import 'package:flutter/foundation.dart';

import 'content.dart';

const _map = {
  'а': 'a', 'б': 'b', 'в': 'v', 'г': 'g', 'д': 'd', 'е': 'e', 'з': 'z', //
  'и': 'i', 'й': 'y', 'к': 'k', 'л': 'l', 'м': 'm', 'н': 'n', 'о': 'o',
  'п': 'p', 'р': 'r', 'с': 's', 'т': 't', 'у': 'u', 'ф': 'f', 'х': 'x',
  'ы': 'i', 'э': 'e', 'ё': 'yo', 'ж': 'j', 'ц': 'ts', 'ч': 'ch',
  'ш': 'sh', 'щ': 'sh', 'ю': 'yu', 'я': 'ya', 'ў': 'o', 'қ': 'q',
  'ғ': 'g', 'ҳ': 'h', 'ъ': '', 'ь': '',
  // Every apostrophe a keyboard may produce for oʻ / gʻ / ʼ.
  'ʻ': '', 'ʼ': '', "'": '', '`': '', '‘': '', '’': '', '´': '',
};

final _asciiAlnum = RegExp('[a-z0-9]');

/// Script-independent search form (lower-case Latin letters and digits), so
/// a query typed in Latin, Cyrillic or Russian finds the same question.
/// Mirrors `search_key` in backend/apps/content/services/text.py; both are
/// tested against test/fixtures/search_vectors.json.
String searchKey(String text) {
  final out = StringBuffer();
  final source = text
      .replaceAll('[SYNTHETIC]', ' ')
      .toLowerCase()
      // Some keyboards send й/ё/ў as letter + combining mark.
      .replaceAll('и\u0306', 'й')
      .replaceAll('у\u0306', 'ў')
      .replaceAll('е\u0308', 'ё');
  for (final rune in source.runes) {
    final ch = String.fromCharCode(rune);
    out.write(_map[ch] ?? (_asciiAlnum.hasMatch(ch) ? ch : ' '));
  }
  return out.toString().split(' ').where((w) => w.isNotEmpty).join(' ');
}

/// FTS5 expression: every word as a prefix (Uzbek is suffix-rich, so
/// "chorraha" must find "chorrahada"). Null when nothing is searchable yet.
/// Only [a-z0-9] reaches the expression, so user input cannot inject syntax.
String? ftsMatch(String query) {
  final key = searchKey(query);
  if (key.length < 2) return null;
  return key.split(' ').take(8).map((w) => '"$w"*').join(' ');
}

/// Signs whose number starts with the query ("3.2" finds 3.2 and 3.20), or
/// whose name has a word starting with every word of it. An empty query
/// keeps all signs.
List<SignEntry> filterSigns(List<SignEntry> signs, String query) {
  final number = query.trim().replaceAll(',', '.');
  if (RegExp(r'^\d[\d.]*$').hasMatch(number)) {
    return [
      for (final s in signs)
        if (s.code.startsWith(number)) s,
    ];
  }
  final wanted = searchKey(query).split(' ');
  return [
    for (final s in signs)
      if (_hasWords(' ${searchKey(s.name)}', wanted)) s,
  ];
}

bool _hasWords(String name, List<String> wanted) =>
    wanted.every((w) => name.contains(' $w'));

@immutable
class QuestionHit {
  const QuestionHit({
    required this.questionId,
    required this.stem,
    required this.topic,
  });

  final String questionId;
  final String stem;
  final String topic;
}

@immutable
class SearchResults {
  const SearchResults({required this.questions, required this.signCodes});

  final List<QuestionHit> questions;
  final List<String> signCodes;

  bool get isEmpty => questions.isEmpty && signCodes.isEmpty;

  static const empty = SearchResults(questions: [], signCodes: []);
}
