import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/theme/app_theme.dart';
import 'package:pravago/app/theme/tokens.dart';

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final la = _lum(a);
  final lb = _lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('WCAG AA text contrast (>= 4.5:1)', () {
    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      final pg = theme.extension<PgPalette>()!;
      final bg = theme.scaffoldBackgroundColor;
      final card = pg.card;
      final pairs = {
        'body on background': (theme.colorScheme.onSurface, bg),
        'body on card': (theme.colorScheme.onSurface, card),
        'muted on card': (pg.mutedText, card),
        'muted on background': (pg.mutedText, bg),
        'success text on card': (pg.successText, card),
        'error text on card': (pg.errorText, card),
        'accent text on card': (pg.accentText, card),
        'info text on card': (pg.infoText, card),
        // Review badges (FR-AI-7): text on a 12% tint of the card.
        'reviewed badge': (
          pg.successText,
          Color.alphaBlend(pg.success.withValues(alpha: 0.12), card),
        ),
        'unreviewed badge': (
          pg.accentText,
          Color.alphaBlend(pg.accent.withValues(alpha: 0.12), card),
        ),
      };
      pairs.forEach((label, p) {
        test('$name: $label', () {
          expect(contrast(p.$1, p.$2), greaterThanOrEqualTo(4.5));
        });
      });
    }

    test('white on primary CTA', () {
      expect(
        contrast(Colors.white, PgColors.primary),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  test('approved brand tokens are unchanged', () {
    expect(PgColors.primary, const Color(0xFF4F46E5));
    expect(PgColors.secondary, const Color(0xFF10B981));
    expect(PgColors.accent, const Color(0xFFF59E0B));
    expect(PgColors.warning, const Color(0xFFFBBF24));
    expect(PgColors.error, const Color(0xFFEF4444));
    expect(PgColors.background, const Color(0xFFF8FAFC));
    expect(PgColors.backgroundDark, const Color(0xFF0F172A));
  });
}
