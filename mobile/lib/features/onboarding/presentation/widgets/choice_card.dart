import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../core/widgets/pg_card.dart';

/// Selectable card with a green check when selected (reference: category
/// picker).
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pg = context.pg;
    return Semantics(
      selected: selected,
      button: true,
      inMutuallyExclusiveGroup: true,
      child: PgCard(
        onTap: onTap,
        color: selected ? pg.success.withValues(alpha: 0.10) : null,
        borderColor: selected ? pg.success : null,
        padding: const EdgeInsets.symmetric(
          horizontal: PgSpace.lg,
          vertical: PgSpace.md,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PgSize.touch),
          child: Row(
            children: [
              SizedBox(width: 40, child: Center(child: leading)),
              const SizedBox(width: PgSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: context.text.titleSmall),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: context.text.bodySmall?.copyWith(
                          color: pg.mutedText,
                        ),
                      ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: PgMotion.micro,
                child: selected
                    ? Icon(
                        Icons.check_circle_rounded,
                        key: const ValueKey(true),
                        color: pg.success,
                        size: 26,
                      )
                    : Icon(
                        Icons.radio_button_unchecked_rounded,
                        key: const ValueKey(false),
                        color: pg.border,
                        size: 26,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
