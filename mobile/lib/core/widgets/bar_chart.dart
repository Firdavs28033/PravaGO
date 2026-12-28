import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import 'motion.dart';

/// Simple vertical bar chart (weekly activity). Values are 0..1; an all-zero
/// list renders empty bars, never placeholder heights.
class PgBarChart extends StatelessWidget {
  const PgBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.valueLabels,
    this.height = 140,
    this.semanticLabel,
  }) : assert(values.length == labels.length),
       assert(valueLabels == null || valueLabels.length == values.length);

  final List<double> values;
  final List<String> labels;

  /// Text above each bar (e.g. `12` or `80%`); empty = no text.
  final List<String>? valueLabels;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final duration = PgMotionScope.duration(
      context,
      const Duration(milliseconds: 700),
    );
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: PgSpace.xs),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (valueLabels != null) ...[
                        // Scaled down rather than cut in narrow columns.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ExcludeSemantics(
                            child: Text(
                              valueLabels![i],
                              style: context.text.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: PgSpace.xs),
                      ],
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 0,
                              end: values[i].clamp(0.0, 1.0),
                            ),
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            builder: (context, v, _) => FractionallySizedBox(
                              heightFactor: v == 0 ? 0.04 : v,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: v == 0 ? context.pg.track : null,
                                  gradient: v == 0 ? null : PgGradients.success,
                                  borderRadius: BorderRadius.circular(
                                    PgRadius.sm,
                                  ),
                                ),
                                child: const SizedBox(width: double.infinity),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: PgSpace.xs),
                      ExcludeSemantics(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            labels[i],
                            style: context.text.labelSmall?.copyWith(
                              color: context.pg.mutedText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
