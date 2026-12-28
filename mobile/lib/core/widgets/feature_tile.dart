import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import 'badges.dart';
import 'icon_chip.dart';
import 'pg_card.dart';

/// Dashboard / hub tile. When [soon] is true the tile is visibly disabled,
/// shows a "Tez kunda" badge and announces that to screen readers. A [locked]
/// tile needs an account: it stays tappable and leads to the sign-in hint.
class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.soon = true,
    this.locked = false,
    this.onTap,
    this.layout = Axis.vertical,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool soon;
  final bool locked;
  final VoidCallback? onTap;
  final Axis layout;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: context.text.titleSmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: context.text.bodySmall?.copyWith(color: context.pg.mutedText),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
    final content = layout == Axis.vertical
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconChip(icon: icon, color: color),
                  const Spacer(),
                  if (soon) const SoonBadge(),
                  if (locked) const LockMark(),
                ],
              ),
              const SizedBox(height: PgSpace.md),
              texts,
            ],
          )
        : Row(
            children: [
              IconChip(icon: icon, color: color, size: 44),
              const SizedBox(width: PgSpace.md),
              Expanded(child: texts),
              if (soon) ...[
                const SizedBox(width: PgSpace.sm),
                const SoonBadge(),
              ],
              if (locked) ...[
                const SizedBox(width: PgSpace.sm),
                const LockMark(),
              ],
            ],
          );
    return Semantics(
      button: !soon,
      enabled: !soon,
      label: soon
          ? l.featureSoonSemantics(title)
          : locked
          ? l.lockedSemantics(title)
          : title,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: PgSize.touch),
        child: Opacity(
          opacity: soon ? 0.78 : 1,
          child: PgCard(
            onTap: soon ? null : onTap,
            padding: const EdgeInsets.all(PgSpace.md),
            child: content,
          ),
        ),
      ),
    );
  }
}
