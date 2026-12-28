import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../core/content/content_providers.dart';
import '../../../../l10n/gen/app_localizations.dart';
import 'content_update.dart';

/// Shows [child] only when a verified content pack is loaded; otherwise a
/// loading or "no content yet" state. Adds the expiry banner and, for
/// synthetic or unreviewed development packs, a visible note.
class ContentGate extends ConsumerWidget {
  const ContentGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(contentStateProvider);
    return switch (state) {
      AsyncData(:final value) when value.isReady => Column(
        children: [
          if (value.expired)
            ContentNotice(
              icon: Icons.update_rounded,
              color: context.pg.accentText,
              text: l.contentExpiredBanner,
            ),
          if (value.manifest!.containsSynthetic)
            ContentNotice(
              icon: Icons.science_rounded,
              color: context.pg.infoText,
              text: l.syntheticContentNote,
            ),
          if (value.manifest!.containsUnreviewed)
            ContentNotice(
              icon: Icons.fact_check_outlined,
              color: context.pg.infoText,
              text: l.unreviewedContentNote,
            ),
          Expanded(child: child),
        ],
      ),
      AsyncData() || AsyncError() => EmptyState(
        icon: Icons.cloud_off_rounded,
        title: l.contentUnavailableTitle,
        body: l.contentUnavailableBody,
        action: const ContentUpdateButton(),
      ),
      _ => Center(
        child: Semantics(
          label: l.contentLoading,
          child: const CircularProgressIndicator(),
        ),
      ),
    };
  }
}

class ContentNotice extends StatelessWidget {
  const ContentNotice({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: color.withValues(alpha: 0.10),
    padding: const EdgeInsets.symmetric(
      horizontal: PgSpace.screen,
      vertical: PgSpace.sm,
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: PgSpace.sm),
        Expanded(
          child: Text(
            text,
            style: context.text.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(PgSpace.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: context.colors.primary),
          const SizedBox(height: PgSpace.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.text.titleMedium,
          ),
          const SizedBox(height: PgSpace.sm),
          Text(
            body,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.pg.mutedText,
            ),
          ),
          if (action != null) ...[const SizedBox(height: PgSpace.xl), action!],
        ],
      ),
    ),
  );
}
