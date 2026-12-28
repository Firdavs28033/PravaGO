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
  AppConfig({
    required this.flavor,
    required this.apiBaseUrl,
    this.limitsGuests = true,
  }) {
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
    limitsGuests: const bool.fromEnvironment('PRAVAGO_GUEST_LIMITS'),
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

  /// Without an account only a few topics and tickets are open
  /// (`GuestAccess`). Off in dev builds unless they are built with
  /// `--dart-define=PRAVAGO_GUEST_LIMITS=true`: signing in needs a public
  /// server, which does not exist yet, so testers would be locked out.
  final bool limitsGuests;

  bool get isDev => flavor == Flavor.dev;

  /// Synthetic `[SYNTHETIC]` development content is allowed only in dev.
  /// Staging and prod must refuse it (docs/CONTENT_POLICY.md).
  bool get allowsSyntheticContent => flavor == Flavor.dev;

  /// Previews of real questions without an instructor review are for the PO's
  /// dev build only (docs/CONTENT_PACKS.md).
  bool get allowsUnreviewedContent => flavor == Flavor.dev;

  /// The developer component gallery is reachable only in dev.
  bool get showsDevGallery => flavor == Flavor.dev;

  /// URL scheme of Telegram's login redirect back to the app: the Android
  /// application ID of this flavour (AndroidManifest.xml registers it).
  /// The matching redirect URI `<scheme>://telegram-login` is registered for
  /// the bot in @BotFather and set as the backend's TELEGRAM_REDIRECT_URI.
  String get telegramCallbackScheme => switch (flavor) {
    Flavor.dev => 'uz.pravago.app.dev',
    Flavor.staging => 'uz.pravago.app.staging',
    Flavor.prod => 'uz.pravago.app',
  };

  /// Content-pack channel this build accepts (manifest `channel`).
  String get contentChannel => switch (flavor) {
    Flavor.dev => 'dev',
    Flavor.staging => 'staging',
    Flavor.prod => 'production',
  };

  /// Trusted content root public keys (root_key_id -> base64 Ed25519).
  ///
  /// Only the dev root exists so far; its private half is a throw-away dev
  /// key kept outside Git. Staging and production roots are created in the
  /// offline key ceremony (docs/ARCHITECTURE.md §4.3.2) before launch, so
  /// until then those builds trust no pack at all.
  Map<String, String> get contentRootKeys => switch (flavor) {
    Flavor.dev => const {
      'root-dev-3': 'crXCYs4ArMH/Vynv6kNlc3GYckCrjk7KQ5mqMR2qSSQ=',
    },
    Flavor.staging || Flavor.prod => const {},
  };

  /// Starter pack bundled as Flutter assets (dev flavour only).
  String? get bundledPackPath =>
      flavor == Flavor.dev ? 'assets/content/dev/4' : null;
}

/// Must equal `version:` in pubspec.yaml (checked by test/unit/config_test.dart).
const kAppVersion = '0.1.0+1';
