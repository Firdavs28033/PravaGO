import 'package:flutter/foundation.dart';

import '../../../app/router/routes.dart';

/// What a learner without an account may open (PO decision 2026-12-28).
///
/// This is the only place that decides it. Every location that is not listed
/// here needs an account, so a new screen is locked until it is added.
/// It is a product rule, not a security boundary: the content pack is on the
/// device (docs/SECURITY.md §8).
@immutable
class GuestAccess {
  const GuestAccess._({
    required this.limited,
    this.freeTopicIds = const {},
    this.freeTicketIds = const {},
  });

  /// Signed in, or a build without guest limits.
  const GuestAccess.full() : this._(limited: false);

  /// A guest: the first [freeTopics] topics and [freeTickets] tickets of the
  /// selected category, in the order the lists show them.
  factory GuestAccess.guest({
    required Iterable<String> topicIds,
    required Iterable<String> ticketIds,
  }) => GuestAccess._(
    limited: true,
    freeTopicIds: topicIds.take(freeTopics).toSet(),
    freeTicketIds: ticketIds.take(freeTickets).toSet(),
  );

  static const freeTopics = 3;
  static const freeTickets = 3;

  static const _openPaths = {
    Routes.splash,
    Routes.language,
    Routes.onboarding,
    Routes.category,
    Routes.home,
    Routes.learn,
    Routes.topics,
    Routes.tickets,
    Routes.stats,
    Routes.profile,
    Routes.signIn,
    Routes.locked,
    Routes.devGallery,
  };

  final bool limited;
  final Set<String> freeTopicIds;
  final Set<String> freeTicketIds;

  /// True for locations a guest may open whatever the content is.
  static bool isAlwaysOpen(String location) =>
      _openPaths.contains(Uri.parse(location).path);

  bool isLocked(String location) {
    if (!limited || isAlwaysOpen(location)) return false;
    return switch (Uri.parse(location).pathSegments) {
      ['practice', 'topic', final id] => !freeTopicIds.contains(id),
      ['practice', 'ticket', final id] => !freeTicketIds.contains(id),
      _ => true,
    };
  }

  bool isTopicLocked(String id) => limited && !freeTopicIds.contains(id);
  bool isTicketLocked(String id) => limited && !freeTicketIds.contains(id);
}
