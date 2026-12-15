import 'package:flutter/foundation.dart';

/// Build flavours. Each one has its own Android application ID suffix and
/// Dart entrypoint (`lib/main_<flavor>.dart`).
enum Flavor { dev, staging, prod }

/// Immutable, per-flavour runtime configuration.
///
/// Values are compile-time constants in the entrypoints; nothing here is a
/// secret. Outside `dev`, the API base URL must use HTTPS
/// (docs/SECURITY.md §16).
@immutable
class AppConfig {
  AppConfig({required this.flavor, required this.apiBaseUrl}) {
    final uri = Uri.parse(apiBaseUrl);
    if (flavor != Flavor.dev && uri.scheme != 'https') {
      throw ArgumentError.value(
        apiBaseUrl,
        'apiBaseUrl',
        'Only HTTPS is allowed outside the dev flavour',
      );
    }
  }

  /// Local backend: the Android emulator reaches the host as 10.0.2.2.
  factory AppConfig.dev() => AppConfig(
    flavor: Flavor.dev,
    apiBaseUrl: const String.fromEnvironment(
      'PRAVAGO_API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8000/api/v1/',
    ),
  );

  /// No staging or production server exists yet (no paid infrastructure is
  /// authorised). The placeholder hosts are HTTPS-only and unused in Phase 1.
  factory AppConfig.staging() => AppConfig(
    flavor: Flavor.staging,
    apiBaseUrl: 'https://staging-api.pravago.invalid/api/v1/',
  );

  factory AppConfig.prod() => AppConfig(
    flavor: Flavor.prod,
    apiBaseUrl: 'https://api.pravago.invalid/api/v1/',
  );

  final Flavor flavor;
  final String apiBaseUrl;

  bool get isDev => flavor == Flavor.dev;

  /// Synthetic `[SYNTHETIC]` development content is allowed only in dev.
  /// Staging and prod must refuse it (docs/CONTENT_POLICY.md).
  bool get allowsSyntheticContent => flavor == Flavor.dev;

  /// The developer component gallery is reachable only in dev.
  bool get showsDevGallery => flavor == Flavor.dev;
}

/// Must equal `version:` in pubspec.yaml (checked by test/unit/config_test.dart).
const kAppVersion = '0.1.0+1';
