import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// Centres content and caps its width on tablets / landscape.
class MaxWidth extends StatelessWidget {
  const MaxWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: PgSize.maxContentWidth),
      child: child,
    ),
  );
}
