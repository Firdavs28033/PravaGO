import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/theme/app_theme.dart';
import 'package:pravago/core/widgets/bar_chart.dart';

void main() {
  Future<void> pump(WidgetTester tester, double scale) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: 256,
              child: PgBarChart(
                values: const [0, 0.1, 0.2, 0.4, 0.6, 0.8, 1],
                labels: const ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'],
                valueLabels: const [
                  '',
                  '10%',
                  '20%',
                  '40%',
                  '60%',
                  '80%',
                  '100%',
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets('each value fits above its own bar @${scale}x', (tester) async {
      await pump(tester, scale);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final chart = tester.getRect(find.byType(PgBarChart));
      final column = chart.width / 7;
      for (final (i, text) in [(1, '10%'), (3, '40%'), (6, '100%')]) {
        final box = tester.getRect(find.text(text));
        expect(box.left, greaterThanOrEqualTo(chart.left + column * i));
        expect(box.right, lessThanOrEqualTo(chart.left + column * (i + 1)));
        expect(box.bottom, lessThan(tester.getRect(find.text('Du')).top));
      }
    });
  }
}
