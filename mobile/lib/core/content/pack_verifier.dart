import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

/// Why a content pack was refused. Values match the backend reference
/// verifier (`backend/apps/content/services/pack_verifier.py`).
enum PackRejection {
  badCertificate('bad_certificate'),
  certificateExpired('certificate_expired'),
  keyRevoked('key_revoked'),
  badSignature('bad_signature'),
  hashMismatch('hash_mismatch'),
  wrongChannel('wrong_channel'),
  syntheticNotAllowed('synthetic_not_allowed'),
  unreviewedNotAllowed('unreviewed_not_allowed'),
  unsupportedSchema('unsupported_schema'),
  appTooOld('app_too_old'),
  rollback('rollback'),
  packRevoked('pack_revoked'),
  malformed('malformed');

  const PackRejection(this.code);
  final String code;
}

@immutable
class PackManifest {
  const PackManifest(this.json);

  final Map<String, Object?> json;

  String get channel => json['channel']! as String;
  int get packVersion => json['pack_version']! as int;
  int get schemaVersion => json['schema_version']! as int;
  String get sha256 => json['sha256']! as String;
  String get minimumAppVersion => json['minimum_app_version']! as String;
  DateTime get issuedAt => DateTime.parse(json['issued_at']! as String);
  DateTime get expiresAt => DateTime.parse(json['expires_at']! as String);
  bool get containsSynthetic => json['contains_synthetic']! as bool;

  /// Real questions that no instructor has reviewed (dev previews only).
  bool get containsUnreviewed => json['contains_unreviewed']! as bool;
  String get signingKeyId => json['signing_key_id']! as String;
  String get keyCertificate => json['key_certificate']! as String;
}

@immutable
class PackVerdict {
  const PackVerdict.accepted(this.manifest, {required this.expired})
    : accepted = true,
      reason = null;

  const PackVerdict.rejected(this.reason, [this.manifest])
    : accepted = false,
      expired = false;

  final bool accepted;
  final PackRejection? reason;

  /// Expired packs stay usable offline but the app shows a banner.
  final bool expired;
  final PackManifest? manifest;

  @override
  String toString() => accepted
      ? 'PackVerdict.accepted(expired: $expired)'
      : 'PackVerdict.rejected(${reason?.code})';
}

/// Root-signed list of revoked pack versions and signing keys.
@immutable
class RevocationList {
  const RevocationList({
    this.listVersion = 0,
    this.revokedPackVersions = const {},
    this.revokedKeyIds = const {},
  });

  final int listVersion;
  final Set<int> revokedPackVersions;
  final Set<String> revokedKeyIds;

  static const empty = RevocationList();
}

/// Verifies signed content packs (docs/ARCHITECTURE.md §4.3.1).
///
/// Trust chain: an embedded root public key signs the pack-signing key's
/// certificate; that key signs the manifest; the manifest carries the pack's
/// SHA-256. Checks run in the same order as the backend reference verifier,
/// and both are tested against `test/fixtures/pack_vectors.json`.
class PackVerifier {
  PackVerifier({required this.rootPublicKeys});

  static const supportedSchemaVersions = {4, 5};
  static const _certFormat = 'pravago-key-certificate/1';
  static const _revocationFormat = 'pravago-revocation-list/1';

  /// root_key_id -> base64 Ed25519 public key. Empty means "trust nothing".
  final Map<String, String> rootPublicKeys;

  final _ed25519 = Ed25519();

  Future<bool> _verifySignature(
    String publicKeyB64,
    List<int> payload,
    String signatureB64,
  ) async {
    try {
      final pub = SimplePublicKey(
        base64.decode(publicKeyB64),
        type: KeyPairType.ed25519,
      );
      return await _ed25519.verify(
        payload,
        signature: Signature(base64.decode(signatureB64), publicKey: pub),
      );
    } on Object {
      return false;
    }
  }

  /// Decodes `base64(canonical {"body": base64(json), "signature": ...})`.
  Future<Map<String, Object?>?> _verifiedRootDocument(
    String encoded,
    String expectedFormat,
  ) async {
    try {
      final outer = jsonDecode(
        utf8.decode(base64.decode(encoded.trim())),
      ) as Map<String, Object?>;
      final body = base64.decode(outer['body']! as String);
      final signature = outer['signature']! as String;
      final json = jsonDecode(utf8.decode(body)) as Map<String, Object?>;
      final root = rootPublicKeys[json['root_key_id']];
      if (root == null || json['format'] != expectedFormat) return null;
      return await _verifySignature(root, body, signature) ? json : null;
    } on Object {
      return null;
    }
  }

  /// Returns null when the list is not root-signed, is for another channel,
  /// or is older than [minListVersion]; callers then keep their last list.
  Future<RevocationList?> parseRevocationList(
    String encoded, {
    required String channel,
    int minListVersion = 0,
  }) async {
    final json = await _verifiedRootDocument(encoded, _revocationFormat);
    if (json == null || json['channel'] != channel) return null;
    final version = json['list_version'];
    if (version is! int || version < minListVersion) return null;
    return RevocationList(
      listVersion: version,
      revokedPackVersions: (json['revoked_pack_versions']! as List)
          .cast<int>()
          .toSet(),
      revokedKeyIds: (json['revoked_key_ids']! as List).cast<String>().toSet(),
    );
  }

  Future<PackVerdict> verify({
    required List<int> manifestBytes,
    required String signature,
    required List<int> packBytes,
    required String channel,
    required bool allowSynthetic,
    required bool allowUnreviewed,
    required String appVersion,
    required int highestAcceptedVersion,
    RevocationList revocations = RevocationList.empty,
    required DateTime now,
  }) async {
    try {
      return await _verify(
        manifestBytes: manifestBytes,
        signature: signature,
        packBytes: packBytes,
        channel: channel,
        allowSynthetic: allowSynthetic,
        allowUnreviewed: allowUnreviewed,
        appVersion: appVersion,
        highestAcceptedVersion: highestAcceptedVersion,
        revocations: revocations,
        now: now,
      );
    } on Object {
      return const PackVerdict.rejected(PackRejection.malformed);
    }
  }

  Future<PackVerdict> _verify({
    required List<int> manifestBytes,
    required String signature,
    required List<int> packBytes,
    required String channel,
    required bool allowSynthetic,
    required bool allowUnreviewed,
    required String appVersion,
    required int highestAcceptedVersion,
    required RevocationList revocations,
    required DateTime now,
  }) async {
    final Map<String, Object?> json;
    try {
      json = jsonDecode(utf8.decode(manifestBytes)) as Map<String, Object?>;
    } on Object {
      return const PackVerdict.rejected(PackRejection.malformed);
    }
    final m = PackManifest(json);

    final cert = await _verifiedRootDocument(
      (json['key_certificate'] as String?) ?? '',
      _certFormat,
    );
    if (cert == null || cert['key_id'] != json['signing_key_id']) {
      return PackVerdict.rejected(PackRejection.badCertificate, m);
    }
    final validFrom = DateTime.parse(cert['valid_from']! as String);
    final validUntil = DateTime.parse(cert['valid_until']! as String);
    if (m.issuedAt.isBefore(validFrom) || m.issuedAt.isAfter(validUntil)) {
      return PackVerdict.rejected(PackRejection.certificateExpired, m);
    }
    if (revocations.revokedKeyIds.contains(m.signingKeyId)) {
      return PackVerdict.rejected(PackRejection.keyRevoked, m);
    }
    if (!await _verifySignature(
      cert['public_key']! as String,
      manifestBytes,
      signature.trim(),
    )) {
      return PackVerdict.rejected(PackRejection.badSignature, m);
    }
    if (crypto.sha256.convert(packBytes).toString() != m.sha256) {
      return PackVerdict.rejected(PackRejection.hashMismatch, m);
    }
    if (m.channel != channel) {
      return PackVerdict.rejected(PackRejection.wrongChannel, m);
    }
    if (m.containsSynthetic && !allowSynthetic) {
      return PackVerdict.rejected(PackRejection.syntheticNotAllowed, m);
    }
    if (!supportedSchemaVersions.contains(m.schemaVersion)) {
      return PackVerdict.rejected(PackRejection.unsupportedSchema, m);
    }
    if (m.containsUnreviewed && !allowUnreviewed) {
      return PackVerdict.rejected(PackRejection.unreviewedNotAllowed, m);
    }
    if (compareVersions(appVersion, m.minimumAppVersion) < 0) {
      return PackVerdict.rejected(PackRejection.appTooOld, m);
    }
    if (revocations.revokedPackVersions.contains(m.packVersion)) {
      return PackVerdict.rejected(PackRejection.packRevoked, m);
    }
    if (m.packVersion < highestAcceptedVersion) {
      return PackVerdict.rejected(PackRejection.rollback, m);
    }
    return PackVerdict.accepted(m, expired: now.isAfter(m.expiresAt));
  }
}

/// Compares `MAJOR.MINOR.PATCH[-pre][+build]` numerically (build ignored).
int compareVersions(String a, String b) {
  List<int> parts(String v) =>
      v.split('+').first.split('-').first.split('.').map(int.parse).toList();
  final pa = parts(a);
  final pb = parts(b);
  for (var i = 0; i < 3; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}
