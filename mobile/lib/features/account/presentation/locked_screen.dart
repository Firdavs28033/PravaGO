import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../practice/presentation/widgets/content_gate.dart';
import '../domain/guest_access.dart';

/// Shown to a guest instead of a section that needs an account. Signing in
/// is done from Profil.
class LockedScreen extends StatelessWidget {
  const LockedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Icons.lock_rounded,
        title: l.lockedTitle,
        body: l.lockedBody(GuestAccess.freeTopics, GuestAccess.freeTickets),
        action: FilledButton(
          key: const ValueKey('locked-open-profile'),
          onPressed: () => context.go(Routes.profile),
          child: Text(l.lockedAction),
        ),
      ),
    );
  }
}
