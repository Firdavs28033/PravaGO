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
            key: const ValueKey('delete-send-code'),
            onPressed: () => Navigator.of(d).pop(true),
            child: Text(l.deleteAccountSendCode),
          ),
        ],
      ),
    );
    if (go != true || !context.mounted) return;
    final auth = ref.read(authControllerProvider.notifier);
    final OtpChallenge challenge;
    try {
      challenge = await auth.requestDeletionCode();
    } on AuthException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(authFailureText(l, e.failure))),
      );
      return;
    }
    if (!context.mounted) return;
    final due = await showDialog<DateTime?>(
      context: context,
      barrierDismissible: false,
      builder: (d) => _DeletionCodeDialog(challenge: challenge),
    );
    if (due != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l.deleteAccountDone(DateFormat.yMMMd(locale).format(due.toLocal())),
          ),
        ),
      );
    }
  }
}

class _DeletionCodeDialog extends ConsumerStatefulWidget {
  const _DeletionCodeDialog({required this.challenge});

  final OtpChallenge challenge;

  @override
  ConsumerState<_DeletionCodeDialog> createState() =>
      _DeletionCodeDialogState();
}

class _DeletionCodeDialogState extends ConsumerState<_DeletionCodeDialog> {
  final _code = TextEditingController();
  AuthFailure? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final due = await ref
          .read(authControllerProvider.notifier)
          .confirmDeletion(widget.challenge, _code.text.trim());
      if (mounted) Navigator.of(context).pop(due ?? DateTime.now());
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.codeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('delete-code'),
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: widget.challenge.codeLength,
            decoration: InputDecoration(
              labelText: l.codeLabel,
              counterText: '',
            ),
          ),
          if (_error != null)
            Text(
              authFailureText(l, _error!),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l.cancelAction),
        ),
        FilledButton(
          key: const ValueKey('delete-confirm'),
          style: FilledButton.styleFrom(backgroundColor: context.colors.error),
          onPressed: _busy ? null : _confirm,
          child: Text(l.deleteAccountConfirm),
        ),
      ],
    );
  }
}
