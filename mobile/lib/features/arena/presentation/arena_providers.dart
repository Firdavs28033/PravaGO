import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../account/presentation/account_providers.dart';
import '../data/arena_api.dart';
import '../domain/duel.dart';

final arenaApiProvider = Provider<ArenaApi>(
  (ref) => ArenaApi(ref.watch(accountApiProvider)),
);

/// Overridden in tests to make a bot duel reproducible.
final botRandomProvider = Provider<Random Function()>((ref) => Random.new);

/// The server's data is shown as it is now: nothing here is kept offline, and
/// a failed call is retried by the learner, not in the background.
final duelLobbyProvider = FutureProvider.autoDispose<Lobby>(
  (ref) => ref.watch(arenaApiProvider).lobby(),
  retry: (_, _) => null,
);

final duelHistoryProvider = FutureProvider.autoDispose<List<DuelSummary>>(
  (ref) => ref.watch(arenaApiProvider).history(),
  retry: (_, _) => null,
);

final leaderboardProvider = FutureProvider.autoDispose<Leaderboard>(
  (ref) => ref.watch(arenaApiProvider).leaderboard(),
  retry: (_, _) => null,
);

String duelFailureText(AppLocalizations l, Object error) =>
    switch (error is DuelException ? error.failure : DuelFailure.server) {
      DuelFailure.network => l.errNetwork,
      DuelFailure.tooManyOpen => l.duelErrTooMany,
      DuelFailure.contentNotSupported => l.duelErrContent,
      DuelFailure.rateLimited => l.errRateLimited,
      DuelFailure.signedOut => l.duelSignInTitle,
      DuelFailure.gone || DuelFailure.server => l.errServer,
    };
