import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Canonical JSON used for sync payload hashes: object keys sorted, no
/// insignificant whitespace, UTF-8. Must match Python's
/// `json.dumps(v, sort_keys=True, separators=(",", ":"), ensure_ascii=False)`
/// (checked against shared vectors in test/fixtures/sync_vectors.json).
String canonicalJson(Object? value) => jsonEncode(_sorted(value));

Object? _sorted(Object? v) {
  if (v is Map) {
    final keys = v.keys.map((k) => k as String).toList()..sort();
    return {for (final k in keys) k: _sorted(v[k])};
  }
  if (v is List) return [for (final e in v) _sorted(e)];
  return v;
}

String payloadSha256(Map<String, Object?> payload) =>
    sha256.convert(utf8.encode(canonicalJson(payload))).toString();
