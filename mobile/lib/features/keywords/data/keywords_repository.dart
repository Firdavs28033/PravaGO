import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/db/app_database.dart';
import '../domain/keyword_card.dart';

const keywordsAsset = 'assets/keywords/keywords.json';

/// Reads the deck bundled with the app, so it works offline.
Future<KeywordDeck> loadKeywordDeck(AssetBundle bundle) async {
  final data = await bundle.load(keywordsAsset);
  final json = utf8.decode(Uint8List.sublistView(data));
  return KeywordDeck.fromJson(jsonDecode(json) as Map<String, dynamic>);
}

/// Ids of the cards the learner has memorised. Kept on this device only.
abstract interface class KnownKeywordsRepository {
  Future<Set<String>> load();
  Future<void> save(Set<String> ids);
}

class DriftKnownKeywordsRepository implements KnownKeywordsRepository {
  DriftKnownKeywordsRepository(this._db);

  final AppDatabase _db;

  static const _key = 'keywords.known';

  @override
  Future<Set<String>> load() async {
    final raw = await _db.readValue(_key);
    return raw == null
        ? const {}
        : (jsonDecode(raw) as List).cast<String>().toSet();
  }

  @override
  Future<void> save(Set<String> ids) =>
      _db.writeValue(_key, jsonEncode(ids.toList()..sort()));
}

/// In-memory implementation for widget tests and previews.
class MemoryKnownKeywordsRepository implements KnownKeywordsRepository {
  Set<String> ids = {};

  @override
  Future<Set<String>> load() async => ids;

  @override
  Future<void> save(Set<String> value) async => ids = value;
}
