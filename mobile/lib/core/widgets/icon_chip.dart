import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// Coloured rounded-square icon holder used on feature tiles and lists.
class IconChip extends StatelessWidget {
  const IconChip({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(PgRadius.md),
    ),
    child: Icon(icon, color: color, size: size * 0.55),
  );
}
