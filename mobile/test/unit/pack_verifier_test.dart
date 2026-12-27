import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/content/pack_verifier.dart';

/// Runs the shared vectors produced by the backend reference verifier
/// (`python manage.py make_pack_vectors`); both must agree on every case.
void main() {
  final vectors = jsonDecode(
    File('test/fixtures/pack_vectors.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final roots = (vectors['root_public_keys']! as Map).cast<String, String>();
  final cases = (vectors['cases']! as List).cast<Map<String, Object?>>();
  final verifier = PackVerifier(rootPublicKeys: roots);

  test('vector file covers the Phase 2 acceptance cases', () {
    final names = cases.map((c) => c['name']).toSet();
    expect(
      names,
      containsAll([
        'tampered_pack_one_byte',
        'rollback_lower_version',
        'expired_flagged',
        'revoked_key',
        'wrong_channel',
        'revoked_pack',
        'synthetic_not_allowed',
        'unreviewed_not_allowed',
      ]),
    );
  });

  for (final c in cases) {
    test('vector ${c['name']}', () async {
      var revocations = RevocationList.empty;
      final encoded = c['revocation_list'] as String?;
      if (encoded != null) {
        revocations =
            await verifier.parseRevocationList(
              encoded,
              channel: c['channel']! as String,
              minListVersion: c['min_list_version']! as int,
            ) ??
            RevocationList.empty;
      }
      final verdict = await verifier.verify(
        manifestBytes: base64.decode(c['manifest_b64']! as String),
        signature: c['signature']! as String,
        packBytes: base64.decode(c['pack_b64']! as String),
        channel: c['channel']! as String,
        allowSynthetic: c['allow_synthetic']! as bool,
        allowUnreviewed: c['allow_unreviewed']! as bool,
        appVersion: c['app_version']! as String,
        highestAcceptedVersion: c['highest_accepted_version']! as int,
        revocations: revocations,
        now: DateTime.parse(c['now']! as String),
      );
      final expected = c['expected']! as Map<String, Object?>;
      expect(verdict.accepted, expected['accepted'], reason: '$verdict');
      expect(verdict.reason?.code, expected['reason']);
      expect(verdict.expired, expected['expired']);
    });
  }

  test('an empty trust store accepts nothing', () async {
    final valid = cases.firstWhere((c) => c['name'] == 'valid');
    final verdict = await PackVerifier(rootPublicKeys: const {}).verify(
      manifestBytes: base64.decode(valid['manifest_b64']! as String),
      signature: valid['signature']! as String,
      packBytes: base64.decode(valid['pack_b64']! as String),
      channel: 'dev',
      allowSynthetic: true,
      allowUnreviewed: true,
      appVersion: '0.1.0',
      highestAcceptedVersion: 0,
      now: DateTime.utc(2026, 12, 2),
    );
    expect(verdict.reason, PackRejection.badCertificate);
  });

  test('version comparison ignores build metadata', () {
    expect(compareVersions('0.1.0+7', '0.1.0'), 0);
    expect(compareVersions('0.2.0', '0.10.0'), lessThan(0));
    expect(compareVersions('1.0', '0.9.9'), greaterThan(0));
  });
}
