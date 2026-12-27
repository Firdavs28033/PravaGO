import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('dev allows the local HTTP backend and synthetic content', () {
      final c = AppConfig.dev();
      expect(c.flavor, Flavor.dev);
      expect(c.apiBaseUrl, startsWith('http://'));
      expect(c.allowsSyntheticContent, isTrue);
      expect(c.allowsUnreviewedContent, isTrue);
      expect(c.showsDevGallery, isTrue);
    });

    test('staging and prod are HTTPS-only and refuse synthetic content', () {
      for (final c in [AppConfig.staging(), AppConfig.prod()]) {
        expect(Uri.parse(c.apiBaseUrl).scheme, 'https');
        expect(c.allowsSyntheticContent, isFalse);
        expect(c.allowsUnreviewedContent, isFalse);
        expect(c.showsDevGallery, isFalse);
      }
    });

    test('a non-HTTPS URL outside dev is rejected', () {
      expect(
        () => AppConfig(flavor: Flavor.prod, apiBaseUrl: 'http://example.com/'),
        throwsArgumentError,
      );
      expect(
        () => AppConfig(
          flavor: Flavor.staging,
          apiBaseUrl: 'http://example.com/',
        ),
        throwsArgumentError,
      );
    });

    test('kAppVersion matches pubspec.yaml', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final match = RegExp(
        r'^version:\s*(\S+)',
        multiLine: true,
      ).firstMatch(pubspec);
      expect(match?.group(1), kAppVersion);
    });
  });
}
