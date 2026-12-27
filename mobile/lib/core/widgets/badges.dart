import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../../l10n/gen/app_localizations.dart';

/// Marks a feature that is not implemented yet ("Tez kunda").
class SoonBadge extends StatelessWidget {
  const SoonBadge({super.key});

  @override
  Widget build(BuildContext context) => _Pill(
    label: AppLocalizations.of(context).soonBadge,
    background: context.pg.accent.withValues(alpha: 0.16),
    foreground: context.pg.accentText,
  );
}

/// Marks synthetic development data ("SINTETIK"). Never shown in prod
/// because synthetic data is only reachable in the dev flavour.
class SyntheticBadge extends StatelessWidget {
  const SyntheticBadge({super.key});

  @override
  Widget build(BuildContext context) => _Pill(
    label: AppLocalizations.of(context).syntheticBadge,
    background: context.pg.info.withValues(alpha: 0.16),
    foreground: context.pg.infoText,
  );
}

/// Says who stands behind an explanation (FR-AI-7): the editorial team, or
/// an AI whose text nobody has reviewed yet.
class ReviewBadge extends StatelessWidget {
  const ReviewBadge({super.key, required this.reviewed});

  final bool reviewed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _Pill(
      label: reviewed ? l.aiBadgeReviewed : l.aiBadgeUnreviewed,
      background: (reviewed ? context.pg.success : context.pg.accent)
          .withValues(alpha: 0.12),
      foreground: reviewed ? context.pg.successText : context.pg.accentText,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: PgSpace.sm, vertical: 2),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(PgRadius.full),
    ),
    child: Text(
      label,
      maxLines: 1,
      style: context.text.labelSmall?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// "Tez kunda" badge for gradient (dark) backgrounds.
class SoonBadgeOnDark extends StatelessWidget {
  const SoonBadgeOnDark({super.key});

  @override
  Widget build(BuildContext context) => _Pill(
    label: AppLocalizations.of(context).soonBadge,
    background: PgColors.backgroundDark.withValues(alpha: 0.35),
    foreground: PgColors.warning,
  );
}
