import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_store.dart';
import '../../exam/presentation/exam_providers.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../practice/presentation/practice_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/account_api.dart';
import '../data/sync_service.dart';
import '../data/sync_store.dart';
import '../data/telegram_authenticator.dart';
import '../data/token_store.dart';
import '../domain/auth_models.dart';

final tokenStoreProvider = Provider<TokenStore>(
  (ref) => SecureTokenStore(ref.watch(secureStoreProvider)),
);

final accountApiProvider = Provider<AccountApi>(
  (ref) => AccountApi(
    ref.watch(apiClientProvider),
    ref.watch(tokenStoreProvider),
    platform: defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
  ),
);

final telegramAuthenticatorProvider = Provider<TelegramAuthenticator>(
  (ref) => const WebTelegramAuthenticator(),
);

final syncStoreProvider = Provider<SyncStore>(
  (ref) => SyncStore(ref.watch(databaseProvider)),
);

String apiLang(AppLanguage l) => switch (l) {
  AppLanguage.uzLatin => 'uz_latn',
  AppLanguage.uzCyrillic => 'uz_cyrl',
  AppLanguage.russian => 'ru',
};

/// The signed-in session, or null for "Mehmon" (local-only) use.
final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(AuthController.new);

class AuthController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    try {
      return await ref.watch(tokenStoreProvider).read();
    } on Object {
      return null; // unreadable secure storage behaves as signed out
    }
  }

  AccountApi get _api => ref.read(accountApiProvider);
  String get _lang => apiLang(ref.read(settingsControllerProvider).language);

  Future<Uri> _openTelegram(TelegramLogin login) => ref
      .read(telegramAuthenticatorProvider)
      .authenticate(
        login.authorizationUrl,
        callbackScheme: ref.read(appConfigProvider).telegramCallbackScheme,
      );

  /// "Log In With Telegram": opens Telegram, then signs in with the result.
  Future<void> signInWithTelegram() async {
    final login = await _api.startTelegramLogin();
    final callback = await _openTelegram(login);
    final session = await _api.completeTelegramLogin(
      login,
      callback,
      lang: _lang,
    );
    // A new account may already have history from other devices.
    await ref.read(syncStoreProvider).reset();
    state = AsyncData(session);
    await ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> signOut() async {
    await _api.signOut();
    await _afterSignOut();
  }

  /// Confirms deletion with Telegram, then schedules it (7-day grace).
  Future<DateTime?> deleteAccount() async {
    final login = await _api.startDeletionReauth();
    final callback = await _openTelegram(login);
    final due = await _api.confirmDeletion(login, callback);
    await _afterSignOut();
    return due;
  }

  /// The server refused the refresh token (expired, revoked or reused).
  Future<void> markSignedOut() async {
    await ref.read(tokenStoreProvider).clear();
    await _afterSignOut();
  }

  Future<void> _afterSignOut() async {
    try {
      await ref.read(syncStoreProvider).reset();
    } on Object {
      // No local DB (tests): nothing to reset.
    }
    ref.read(syncControllerProvider.notifier).clear();
    state = const AsyncData(null);
  }
}

@immutable
class SyncStatus {
  const SyncStatus({this.running = false, this.lastSyncAt, this.error});

  final bool running;
  final DateTime? lastSyncAt;
  final AuthFailure? error;
}

final syncControllerProvider = NotifierProvider<SyncController, SyncStatus>(
  SyncController.new,
);

class SyncController extends Notifier<SyncStatus> {
  @override
  SyncStatus build() => const SyncStatus();

  void clear() => state = const SyncStatus();

  /// Runs one sync if signed in; errors are kept for the Profil screen.
  Future<void> syncNow() async {
    if (state.running) return;
    final session = ref.read(authControllerProvider).value;
    if (session == null) return;
    state = SyncStatus(running: true, lastSyncAt: state.lastSyncAt);
    final store = ref.read(syncStoreProvider);
    try {
      final report = await SyncService(
        ref.read(accountApiProvider),
        store,
        clock: ref.read(nowProvider),
      ).run();
      if (report.downloaded > 0) _refreshLearningData();
      state = SyncStatus(lastSyncAt: await store.lastSyncAt());
    } on AuthException catch (e) {
      state = SyncStatus(lastSyncAt: state.lastSyncAt, error: e.failure);
      if (e.failure == AuthFailure.signedOut) {
        await ref.read(authControllerProvider.notifier).markSignedOut();
      }
    }
  }

  /// Profil → "Progressni tozalash". Signed in, the account and the learner's
  /// other devices are cleared too (at once, or at the next sync if offline).
  Future<void> resetProgress() async {
    final signedIn = (await ref.read(authControllerProvider.future)) != null;
    await ref
        .read(syncStoreProvider)
        .resetProgress(ref.read(nowProvider)(), everywhere: signedIn);
    _refreshLearningData();
    if (signedIn) unawaited(syncNow());
  }

  void _refreshLearningData() {
    ref
      ..invalidate(topicProgressProvider)
      ..invalidate(bestTicketScoresProvider)
      ..invalidate(mistakesProvider)
      ..invalidate(examHistoryProvider)
      ..invalidate(planSettingsProvider)
      ..invalidate(savedQuestionIdsProvider)
      ..invalidate(marathonProvider);
  }
}
