import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/auth_models.dart';
import 'account_providers.dart';
import 'auth_messages.dart';

/// Profil → Hisob: sync status, sign-out and account deletion. Shown only
/// when signed in.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(authControllerProvider).value;
    if (session == null) return const SizedBox.shrink();
    final sync = ref.watch(syncControllerProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final subtitle = sync.running
        ? l.syncRunning
        : sync.error != null && sync.error != AuthFailure.signedOut
        ? l.syncFailed
        : sync.lastSyncAt == null
        ? l.syncNever
        : l.syncLastAt(
            DateFormat.MMMd(locale).add_Hm().format(sync.lastSyncAt!.toLocal()),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.accountSection),
        PgCard(
          padding: const EdgeInsets.symmetric(vertical: PgSpace.xs),
          child: Column(
            children: [
              ListTile(
                key: const ValueKey('account-sync'),
                leading: IconChip(
                  icon: Icons.sync_rounded,
                  color: context.pg.success,
                ),
                title: Text(l.syncNow),
                subtitle: Text(subtitle),
                trailing: sync.running
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded),
                onTap: sync.running
                    ? null
                    : () => ref.read(syncControllerProvider.notifier).syncNow(),
              ),
              ListTile(
                key: const ValueKey('account-sign-out'),
                leading: IconChip(
                  icon: Icons.logout_rounded,
                  color: context.colors.primary,
                ),
                title: Text(l.signOut),
                onTap: () => _confirmSignOut(context, ref),
              ),
              ListTile(
                key: const ValueKey('account-delete'),
                leading: IconChip(
                  icon: Icons.delete_outline_rounded,
                  color: context.colors.error,
                ),
                title: Text(
                  l.deleteAccount,
                  style: TextStyle(color: context.colors.error),
                ),
                onTap: () => _deleteAccount(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Future<void> _confirmSignOut(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.signOutConfirmTitle),
        content: Text(l.signOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(d).pop(false),
            child: Text(l.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('sign-out-confirm'),
            onPressed: () => Navigator.of(d).pop(true),
            child: Text(l.signOut),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(authControllerProvider.notifier).signOut();
  }

  static Future<void> _deleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final go = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.deleteAccountTitle),
        content: Text(l.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(d).pop(false),
            child: Text(l.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('delete-confirm-telegram'),
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.error,
            ),
            onPressed: () => Navigator.of(d).pop(true),
            child: Text(l.deleteAccountConfirmTelegram),
          ),
        ],
      ),
    );
    if (go != true || !context.mounted) return;
    final DateTime? due;
    try {
      due = await ref.read(authControllerProvider.notifier).deleteAccount();
    } on AuthException catch (e) {
      if (e.failure != AuthFailure.cancelled) {
        messenger.showSnackBar(
          SnackBar(content: Text(authFailureText(l, e.failure))),
        );
      }
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l.deleteAccountDone(
            DateFormat.yMMMd(locale).format((due ?? DateTime.now()).toLocal()),
          ),
        ),
      ),
    );
  }
}
