import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/auth_models.dart';
import 'account_providers.dart';
import 'auth_messages.dart';

/// "Log In With Telegram": one button, Telegram confirms the user and
/// shares their verified number. No SMS codes.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  AuthFailure? _error;
  bool _busy = false;

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).signInWithTelegram();
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.signedInMessage)));
      context.go(Routes.profile);
    } on AuthException catch (e) {
      // Closing Telegram's page is not an error worth a red message.
      if (mounted && e.failure != AuthFailure.cancelled) {
        setState(() => _error = e.failure);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.signInTitle),
        leading: BackButton(onPressed: () => context.go(Routes.profile)),
      ),
      body: SafeArea(
        child: MaxWidth(
          child: ListView(
            padding: const EdgeInsets.all(PgSpace.screen),
            children: [
              const SizedBox(height: PgSpace.xl),
              Center(
                child: IconChip(
                  icon: Icons.send_rounded,
                  color: context.colors.primary,
                  size: 72,
                ),
              ),
              const SizedBox(height: PgSpace.xxl),
              Semantics(
                header: true,
                child: Text(
                  l.signInTitle,
                  textAlign: TextAlign.center,
                  style: context.text.headlineSmall,
                ),
              ),
              const SizedBox(height: PgSpace.sm),
              Text(
                l.signInSubtitle,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.pg.mutedText,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: PgSpace.lg),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    authFailureText(l, _error!),
                    key: const ValueKey('sign-in-error'),
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: PgSpace.xxl),
              FilledButton.icon(
                key: const ValueKey('sign-in-telegram'),
                onPressed: _busy ? null : _signIn,
                icon: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(l.signInWithTelegram),
              ),
              const SizedBox(height: PgSpace.lg),
              Text(
                l.signInTelegramNote,
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(
                  color: context.pg.mutedText,
                ),
              ),
              if (ref.watch(appConfigProvider).isDev) ...[
                const SizedBox(height: PgSpace.lg),
                Text(
                  'DEV: ${ref.watch(appConfigProvider).apiBaseUrl}',
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall?.copyWith(
                    color: context.pg.mutedText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
