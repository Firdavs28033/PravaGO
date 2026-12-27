import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/config/app_config.dart';
import '../../app/providers.dart';
import '../../features/practice/data/content_repository.dart';
import '../../features/settings/presentation/settings_controller.dart';
import '../network/api_client.dart';
import '../storage/secure_store.dart';
import 'content_pack_service.dart';
import 'content_updater.dart';
import 'pack_verifier.dart';

/// Builds the pack service for this flavour. Overridden in tests.
final contentPackServiceProvider = Provider<ContentPackService>((ref) {
  final config = ref.watch(appConfigProvider);
  final bundled = config.bundledPackPath;
  return ContentPackService(
    verifier: PackVerifier(rootPublicKeys: config.contentRootKeys),
    channel: config.contentChannel,
    allowSynthetic: config.allowsSyntheticContent,
    allowUnreviewed: config.allowsUnreviewedContent,
    appVersion: kAppVersion,
    floorStore: SecurePackFloorStore(ref.watch(secureStoreProvider)),
    directory: () async =>
        Directory('${(await getApplicationSupportDirectory()).path}/content'),
    bundled: bundled == null ? null : AssetPackSource(bundled),
  );
});

/// Verified content, loaded once per app start.
final contentStateProvider = FutureProvider<ContentState>((ref) async {
  final state = await ref.watch(contentPackServiceProvider).load();
  ref.onDispose(() => state.database?.close());
  return state;
});

final contentUpdaterProvider = Provider<ContentUpdater>(
  (ref) => ContentUpdater(
    ref.watch(apiClientProvider),
    ref.watch(contentPackServiceProvider),
  ),
);

/// Result of the last content update check in this app run.
final contentUpdateProvider =
    NotifierProvider<ContentUpdateController, ContentUpdateState>(
      ContentUpdateController.new,
    );

@immutable
class ContentUpdateState {
  const ContentUpdateState({this.running = false, this.result});

  final bool running;
  final ContentUpdateResult? result;
}

class ContentUpdateController extends Notifier<ContentUpdateState> {
  @override
  ContentUpdateState build() => const ContentUpdateState();

  /// Background check: at most once a day, small packs only, silent.
  Future<void> autoCheck() async {
    final service = ref.read(contentPackServiceProvider);
    try {
      final content = await ref.read(contentStateProvider.future);
      final last = await service.lastUpdateCheck();
      final age = last == null
          ? null
          : ref.read(nowProvider)().difference(last);
      final recent = age != null && !age.isNegative && age.inHours < 24;
      if (content.isReady && recent) return;
      await check(allowLarge: false);
    } on Object {
      // Offline or no storage: the installed pack keeps working.
    }
  }

  /// Looks for a newer pack. A running session keeps the open pack; the new
  /// one is used from the next app start (or at once if there was none).
  Future<ContentUpdateResult?> check({required bool allowLarge}) async {
    if (state.running) return null;
    state = ContentUpdateState(running: true, result: state.result);
    ContentUpdateResult result;
    try {
      final content = await ref.read(contentStateProvider.future);
      result = await ref
          .read(contentUpdaterProvider)
          .check(
            currentVersion: content.manifest?.packVersion ?? 0,
            allowLarge: allowLarge,
          );
      if (result.outcome == ContentUpdateOutcome.staged && !content.isReady) {
        ref.invalidate(contentStateProvider);
      }
    } on Object {
      result = const ContentUpdateResult(ContentUpdateOutcome.failed);
    }
    if (ref.mounted) state = ContentUpdateState(result: result);
    return result;
  }
}

/// Content queries in the current display language, or null when no
/// verified pack is available.
final contentRepositoryProvider = FutureProvider<ContentRepository?>((
  ref,
) async {
  final state = await ref.watch(contentStateProvider.future);
  final language = ref.watch(
    settingsControllerProvider.select((s) => s.language),
  );
  final db = state.database;
  return db == null ? null : ContentRepository(db, language: language);
});
