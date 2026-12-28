import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/features/account/domain/guest_access.dart';

List<String> _fullPaths(List<RouteBase> routes, [String parent = '']) => [
  for (final r in routes)
    if (r is GoRoute) ...[
      if (r.path.startsWith('/')) r.path else '$parent/${r.path}',
      ..._fullPaths(
        r.routes,
        r.path.startsWith('/') ? r.path : '$parent/${r.path}',
      ),
    ] else
      ..._fullPaths(r.routes, parent),
];

void main() {
  final guest = GuestAccess.guest(
    topicIds: ['t1', 't2', 't3', 't4'],
    ticketIds: ['k1', 'k2', 'k3', 'k4'],
  );
  String practice(String mode, String id) =>
      Routes.practice(mode, id, title: 'x', limit: 10);

  test('a guest gets the first 3 topics and the first 3 tickets', () {
    expect(guest.isLocked(practice('topic', 't3')), isFalse);
    expect(guest.isLocked(practice('topic', 't4')), isTrue);
    expect(guest.isLocked(practice('ticket', 'k3')), isFalse);
    expect(guest.isLocked(practice('ticket', 'k4')), isTrue);
    // An id of one kind does not open the other.
    expect(guest.isLocked(practice('ticket', 't1')), isTrue);
    expect(guest.isTopicLocked('t1'), isFalse);
    expect(guest.isTicketLocked('k4'), isTrue);
  });

  test('other practice modes and unknown screens need an account', () {
    for (final mode in ['smart', 'quick', 'review', 'mistakes', 'marathon']) {
      expect(guest.isLocked(practice(mode, 't1')), isTrue, reason: mode);
    }
    expect(guest.isLocked(Routes.examRun(confirm: true)), isTrue);
    expect(guest.isLocked('/some-future-screen'), isTrue);
  });

  test('full access locks nothing', () {
    const full = GuestAccess.full();
    expect(full.isLocked(Routes.exam), isFalse);
    expect(full.isTopicLocked('t9'), isFalse);
  });

  test('exactly these screens are open to every guest', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final paths = _fullPaths(c.read(routerProvider).configuration.routes);
    expect(paths.where(GuestAccess.isAlwaysOpen).toSet(), {
      Routes.splash,
      Routes.language,
      Routes.onboarding,
      Routes.category,
      Routes.home,
      Routes.learn,
      Routes.topics,
      Routes.tickets,
      Routes.locked,
      Routes.stats,
      Routes.profile,
      Routes.signIn,
    });
  });

  test('limits are on in staging and prod, off in dev by default', () {
    expect(AppConfig.staging().limitsGuests, isTrue);
    expect(AppConfig.prod().limitsGuests, isTrue);
    expect(AppConfig.dev().limitsGuests, isFalse);
  });
}
