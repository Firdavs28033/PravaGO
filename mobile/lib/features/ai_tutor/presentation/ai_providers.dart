import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../account/presentation/account_providers.dart';
import '../data/ai_cache.dart';
import '../data/ai_tutor_repository.dart';

final aiCacheProvider = Provider<AiCacheStore>(
  (ref) => DriftAiCache(ref.watch(databaseProvider)),
);

final aiTutorRepositoryProvider = Provider<AiTutorRepository>(
  (ref) => AiTutorRepository(
    ref.watch(accountApiProvider),
    ref.watch(aiCacheProvider),
    clock: ref.watch(nowProvider),
  ),
);
