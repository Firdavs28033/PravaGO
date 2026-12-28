import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/router/routes.dart';
import '../../practice/domain/content.dart';
import '../../practice/presentation/practice_providers.dart';
import '../domain/guest_access.dart';
import 'account_providers.dart';

/// Current access, for lock marks in lists. Until the stored session has
/// been read nothing is marked, so signed-in learners never see locks flash.
final guestAccessProvider = Provider<GuestAccess>((ref) {
  if (!ref.watch(appConfigProvider).limitsGuests) {
    return const GuestAccess.full();
  }
  final auth = ref.watch(authControllerProvider);
  if (auth.isLoading || auth.value != null) return const GuestAccess.full();
  return GuestAccess.guest(
    topicIds: [
      for (final t in ref.watch(topicsProvider).value ?? const <TopicInfo>[])
        t.id,
    ],
    ticketIds: [
      for (final t in ref.watch(ticketsProvider).value ?? const <TicketInfo>[])
        t.id,
    ],
  );
});

/// Router redirect: sends a guest to [Routes.locked] instead of [location].
///
/// It runs only when a screen is opened. A session that ends while a test is
/// open (refused refresh token) therefore never interrupts that test, and a
/// signed-in learner needs no network: the stored session is enough.
Future<String?> guestRedirect(Ref ref, String location) async {
  if (await ref.read(authControllerProvider.future) != null) return null;
  try {
    await ref.read(topicsProvider.future);
    await ref.read(ticketsProvider.future);
  } on Object {
    // Content cannot be read: no topic or ticket is known to be free.
  }
  return ref.read(guestAccessProvider).isLocked(location)
      ? Routes.locked
      : null;
}
