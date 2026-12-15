import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Semantic colours that Material's ColorScheme does not cover.
@immutable
class PgPalette extends ThemeExtension<PgPalette> {
  const PgPalette({
    required this.success,
    required this.successText,
    required this.errorText,
    required this.accent,
    required this.accentText,
    required this.warning,
    required this.info,
    required this.infoText,
    required this.mutedText,
    required this.border,
    required this.card,
    required this.track,
  });

  final Color success;
  final Color successText;
  final Color errorText;
  final Color accent;
  final Color accentText;
  final Color warning;
  final Color info;
  final Color infoText;
  final Color mutedText;
  final Color border;
  final Color card;
  final Color track;

  static const light = PgPalette(
    success: PgColors.secondary,
    successText: PgColors.successText,
    errorText: PgColors.errorText,
    accent: PgColors.accent,
    accentText: PgColors.accentText,
    warning: PgColors.warning,
    info: PgColors.info,
    infoText: PgColors.infoText,
    mutedText: PgColors.slate500,
    border: PgColors.slate200,
    card: PgColors.surface,
    track: PgColors.slate200,
  );

  static const dark = PgPalette(
    success: PgColors.secondary,
    successText: PgColors.successOnDark,
    errorText: PgColors.errorOnDark,
    accent: PgColors.accent,
    accentText: PgColors.warning,
    warning: PgColors.warning,
    info: PgColors.info,
    infoText: Color(0xFF7DD3FC),
    mutedText: PgColors.slate400,
    border: Color(0xFF334155),
    card: PgColors.surfaceDark,
    track: Color(0xFF334155),
  );

  @override
  PgPalette copyWith() => this;

  @override
  PgPalette lerp(ThemeExtension<PgPalette>? other, double t) =>
      t < 0.5 ? this : (other as PgPalette? ?? this);
}

extension PgThemeX on BuildContext {
  PgPalette get pg => Theme.of(this).extension<PgPalette>()!;
  TextTheme get text => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
}

abstract final class AppTheme {
  static const _font = 'Inter';

  static TextTheme _textTheme(Color main, Color muted) => TextTheme(
    // display: numbers such as "72%" (tabular figures).
    displaySmall: TextStyle(
      fontSize: 36,
      height: 1.1,
      fontWeight: FontWeight.w700,
      color: main,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 36 / 28,
      fontWeight: FontWeight.w600,
      color: main,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w600,
      color: main,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w500,
      color: main,
    ),
    titleSmall: TextStyle(
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w600,
      color: main,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
      color: main,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
      color: muted,
    ),
    labelLarge: TextStyle(
      fontSize: 16,
      height: 20 / 16,
      fontWeight: FontWeight.w600,
      color: main,
    ),
    labelMedium: TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w500,
      color: muted,
    ),
    labelSmall: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      color: muted,
    ),
  );

  static ThemeData light() => _build(
    brightness: Brightness.light,
    scheme: const ColorScheme(
      brightness: Brightness.light,
      primary: PgColors.primary,
      onPrimary: Colors.white,
      secondary: PgColors.secondary,
      onSecondary: PgColors.slate900,
      tertiary: PgColors.accent,
      onTertiary: PgColors.slate900,
      error: PgColors.error,
      onError: Colors.white,
      surface: PgColors.surface,
      onSurface: PgColors.slate900,
      surfaceContainerLowest: PgColors.background,
      surfaceContainerLow: PgColors.slate50,
      surfaceContainer: PgColors.slate100,
      surfaceContainerHigh: PgColors.slate100,
      surfaceContainerHighest: PgColors.slate200,
      onSurfaceVariant: PgColors.slate500,
      outline: PgColors.slate200,
      outlineVariant: PgColors.slate200,
    ),
    background: PgColors.background,
    palette: PgPalette.light,
    textMain: PgColors.slate900,
    textMuted: PgColors.slate500,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: PgColors.primaryOnDark,
      onPrimary: PgColors.slate900,
      secondary: PgColors.successOnDark,
      onSecondary: PgColors.slate900,
      tertiary: PgColors.accent,
      onTertiary: PgColors.slate900,
      error: PgColors.errorOnDark,
      onError: PgColors.slate900,
      surface: PgColors.surfaceDark,
      onSurface: PgColors.slate50,
      surfaceContainerLowest: PgColors.backgroundDark,
      surfaceContainerLow: PgColors.backgroundDark,
      surfaceContainer: PgColors.slate800,
      surfaceContainerHigh: PgColors.slate800,
      surfaceContainerHighest: PgColors.slate700,
      onSurfaceVariant: PgColors.slate400,
      outline: Color(0xFF334155),
      outlineVariant: Color(0xFF334155),
    ),
    background: PgColors.backgroundDark,
    palette: PgPalette.dark,
    textMain: PgColors.slate50,
    textMuted: PgColors.slate400,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color background,
    required PgPalette palette,
    required Color textMain,
    required Color textMuted,
  }) {
    // Apply Inter to every style so component themes (buttons, chips) that
    // reuse these styles never fall back to the platform font.
    final text = _textTheme(textMain, textMuted).apply(fontFamily: _font);
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: _font,
      textTheme: text,
      scaffoldBackgroundColor: background,
      extensions: [palette],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textMain,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // Primary CTA keeps brand indigo in both themes (white text 6.29:1).
          backgroundColor: PgColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: isDark
              ? PgColors.slate700
              : PgColors.slate200,
          disabledForegroundColor: textMuted,
          minimumSize: const Size.fromHeight(PgSize.button),
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PgRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textMain,
          minimumSize: const Size.fromHeight(PgSize.button),
          side: BorderSide(color: palette.border),
          textStyle: text.labelLarge,
          backgroundColor: palette.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PgRadius.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(PgSize.touch, PgSize.touch),
          textStyle: text.labelLarge,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PgRadius.lg),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? PgColors.secondary
              : palette.track,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? scheme.primary : textMuted,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: palette.border),
        labelStyle: text.labelMedium,
        // DESIGN_SYSTEM §5: selected chip = primary fill + white label.
        selectedColor: PgColors.primary,
        secondarySelectedColor: PgColors.primary,
        secondaryLabelStyle: text.labelMedium?.copyWith(
          color: PgColors.surface,
        ),
        checkmarkColor: PgColors.surface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: PgSize.navBar,
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelSmall!.copyWith(
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : textMuted,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : textMuted,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 56,
        iconColor: textMuted,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodyMedium,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
