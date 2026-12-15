import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/db/app_database.dart';
import 'config/app_config.dart';

/// Overridden in `bootstrap()` with the flavour's config.
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider must be overridden'),
);

/// Overridden in `bootstrap()` (on-device DB) and in tests (in-memory DB).
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// Wall clock for learning data (attempt timestamps, exam deadlines, daily
/// statistics). Tests pin it so results and goldens are deterministic.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);
