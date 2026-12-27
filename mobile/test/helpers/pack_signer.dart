import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:pravago/core/content/content_pack_service.dart';

/// Signs packs and revocation lists with keys made for one test run, so
/// tests can publish any version without a key in the repository.
class PackSigner {
  PackSigner._(this._root, this._key, this.rootPublicKey, this._certificate);

  static Future<PackSigner> create() async {
    final ed = Ed25519();
    final root = await ed.newKeyPair();
    final key = await ed.newKeyPair();
    Future<String> public(SimpleKeyPair k) async =>
        base64.encode((await k.extractPublicKey()).bytes);
    final certificate = await _document(root, {
      'format': 'pravago-key-certificate/1',
      'root_key_id': rootKeyId,
      'key_id': keyId,
      'public_key': await public(key),
      'valid_from': '2026-12-01T00:00:00Z',
      'valid_until': '2027-12-01T00:00:00Z',
    });
    return PackSigner._(root, key, await public(root), certificate);
  }

  static const rootKeyId = 'root-test';
  static const keyId = 'cpk-test';

  final SimpleKeyPair _root;
  final SimpleKeyPair _key;
  final String rootPublicKey;
  final String _certificate;

  static Future<String> _sign(SimpleKeyPair key, List<int> bytes) async =>
      base64.encode((await Ed25519().sign(bytes, keyPair: key)).bytes);

  static Future<String> _document(
    SimpleKeyPair root,
    Map<String, Object?> json,
  ) async {
    final body = utf8.encode(jsonEncode(json));
    return base64.encode(
      utf8.encode(
        jsonEncode({
          'body': base64.encode(body),
          'signature': await _sign(root, body),
        }),
      ),
    );
  }

  Future<RawPack> pack(
    int version,
    Uint8List sqlite, {
    bool unreviewed = false,
    int schema = 4,
  }) async {
    final manifest = utf8.encode(
      jsonEncode({
        'format': 'pravago-content-pack/1',
        'channel': 'dev',
        'pack_version': version,
        'schema_version': schema,
        'sha256': crypto.sha256.convert(sqlite).toString(),
        'size_bytes': sqlite.length,
        'minimum_app_version': '0.1.0',
        'issued_at': '2026-12-10T00:00:00Z',
        'expires_at': '2027-12-10T00:00:00Z',
        'contains_synthetic': true,
        'contains_unreviewed': unreviewed,
        'signing_key_id': keyId,
        'key_certificate': _certificate,
      }),
    );
    return RawPack(
      manifest: manifest,
      signature: await _sign(_key, manifest),
      sqlite: sqlite,
    );
  }

  Future<String> revocations(int listVersion, {List<int> packs = const []}) =>
      _document(_root, {
        'format': 'pravago-revocation-list/1',
        'root_key_id': rootKeyId,
        'channel': 'dev',
        'list_version': listVersion,
        'revoked_pack_versions': packs,
        'revoked_key_ids': const <String>[],
      });
}
