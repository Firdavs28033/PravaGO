import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/config/app_config.dart';
import '../../app/providers.dart';
import '../../features/practice/data/content_repository.dart';
import '../../features/settings/presentation/settings_controller.dart';
import '../storage/secure_store.dart';
import 'content_pack_service.dart';
import 'pack_verifier.dart';

/// Builds the pack service for this flavour. Overridden in tests.
final contentPackServiceProvider = Provider<ContentPackService>((ref) {
  final config = ref.watch(appConfigProvider);
  final bundled = config.bundledPackPath;
  return ContentPackService(
    verifier: PackVerifier(rootPublicKeys: config.contentRootKeys),
    channel: config.contentChannel,
    allowSynthetic: config.allowsSyntheticContent,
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
