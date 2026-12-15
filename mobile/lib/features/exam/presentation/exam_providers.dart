import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/content/content_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/exam_history_repository.dart';
import '../domain/exam_config.dart';

final examHistoryRepositoryProvider = Provider<ExamHistoryRepository>(
  (ref) => DriftExamHistoryRepository(ref.watch(databaseProvider)),
);

LicenceCategory selectedCategory(Ref ref) =>
    ref.watch(settingsControllerProvider.select((s) => s.category)) ??
    LicenceCategory.b;

/// The selected category's own exam config, or null when none is approved.
final examConfigProvider = FutureProvider<ExamConfig?>((ref) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  return repo?.examConfig(selectedCategory(ref));
});

/// Simulation history for the selected category, newest first.
final examHistoryProvider = FutureProvider<List<ExamRecord>>((ref) async {
  final code = selectedCategory(ref).code;
  final all = await ref.watch(examHistoryRepositoryProvider).list();
  return [
    for (final r in all)
      if (r.licenseCategory == code) r,
  ];
});
