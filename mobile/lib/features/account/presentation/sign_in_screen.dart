import 'dart:async';

import 'package:flutter/services.dart';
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

/// Phone + SMS code sign-in (two steps on one screen).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  OtpChallenge? _challenge;
  String? _e164;
  AuthFailure? _error;
  bool _busy = false;
  int _resendIn = 0;
  Timer? _timer;

  static const _resendSeconds = 60;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _resendIn = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _resendIn = _resendIn > 0 ? _resendIn - 1 : 0);
      if (_resendIn == 0) t.cancel();
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _requestCode() => _run(() async {
    final phone = normalizeUzPhone(_phone.text);
    if (phone == null) throw const AuthException(AuthFailure.invalidPhone);
    final ch = await ref
        .read(authControllerProvider.notifier)
        .requestCode(phone);
    if (!mounted) return;
    setState(() {
      _challenge = ch;
      _e164 = phone;
      _code.clear();
    });
    _startResendTimer();
  });

  Future<void> _verify() => _run(() async {
    final ch = _challenge!;
    final code = _code.text.trim();
    if (code.length != ch.codeLength) {
      throw const AuthException(AuthFailure.invalidCode);
    }
    await ref
        .read(authControllerProvider.notifier)
        .verifyCode(ch, _e164!, code);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.signedInMessage)));
    context.go(Routes.profile);
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final codeStep = _challenge != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.signInTitle),
        leading: BackButton(
          onPressed: () => codeStep
              ? setState(() {
                  _challenge = null;
                  _error = null;
                })
              : context.go(Routes.profile),
        ),
      ),
      body: SafeArea(
        child: MaxWidth(
          child: ListView(
            padding: const EdgeInsets.all(PgSpace.screen),
            children: [
              const SizedBox(height: PgSpace.xl),
              Center(
                child: IconChip(
                  icon: codeStep
                      ? Icons.sms_rounded
                      : Icons.phone_iphone_rounded,
                  color: context.colors.primary,
                  size: 72,
                ),
              ),
              const SizedBox(height: PgSpace.xxl),
              Semantics(
                header: true,
                child: Text(
                  codeStep ? l.codeTitle : l.signInTitle,
                  textAlign: TextAlign.center,
                  style: context.text.headlineSmall,
                ),
              ),
              const SizedBox(height: PgSpace.sm),
              Text(
                codeStep ? l.codeSent(formatUzPhone(_e164!)) : l.signInSubtitle,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.pg.mutedText,
                ),
              ),
              const SizedBox(height: PgSpace.xxl),
              if (!codeStep)
                TextField(
                  key: const ValueKey('sign-in-phone'),
                  controller: _phone,
                  enabled: !_busy,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                    LengthLimitingTextInputFormatter(14),
                  ],
                  decoration: InputDecoration(
                    labelText: l.phoneLabel,
                    prefixText: '+998 ',
                    hintText: '90 123 45 67',
                  ),
                  onSubmitted: (_) => _requestCode(),
                )
              else
                TextField(
                  key: const ValueKey('sign-in-code'),
                  controller: _code,
                  enabled: !_busy,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(_challenge!.codeLength),
                  ],
                  textAlign: TextAlign.center,
                  style: context.text.headlineSmall?.copyWith(letterSpacing: 8),
                  decoration: InputDecoration(labelText: l.codeLabel),
                  onSubmitted: (_) => _verify(),
                ),
              if (_error != null) ...[
                const SizedBox(height: PgSpace.md),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    authFailureText(l, _error!),
                    key: const ValueKey('sign-in-error'),
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: PgSpace.xxl),
              FilledButton(
                key: const ValueKey('sign-in-submit'),
                onPressed: _busy ? null : (codeStep ? _verify : _requestCode),
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(codeStep ? l.verifyCode : l.sendCode),
              ),
              if (codeStep) ...[
                const SizedBox(height: PgSpace.sm),
                TextButton(
                  key: const ValueKey('sign-in-resend'),
                  onPressed: _busy || _resendIn > 0 ? null : _requestCode,
                  child: Text(
                    _resendIn > 0 ? l.resendIn(_resendIn) : l.resendCode,
                  ),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _challenge = null;
                          _error = null;
                        }),
                  child: Text(l.changeNumber),
                ),
              ],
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
