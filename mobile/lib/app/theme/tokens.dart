import 'package:material_ui/material_ui.dart';

/// Design tokens from docs/DESIGN_SYSTEM.md (approved reference
/// docs/design/pravago-ui-reference-v1.png). Never hard-code colours,
/// spacing or radii in widgets; use these tokens.
abstract final class PgColors {
  // §2.1 Brand and semantic palette (approved).
  static const primary = Color(0xFF4F46E5);
  static const secondary = Color(0xFF10B981);
  static const accent = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFFBBF24);
  static const info = Color(0xFF0EA5E9);
  static const background = Color(0xFFF8FAFC);
  static const backgroundDark = Color(0xFF0F172A);

  // §2.2 Neutrals (slate scale).
  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);
  static const slate900 = Color(0xFF0F172A);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceDark = Color(0xFF1E293B);

  // §2.3 Accessible text-only variants (D-DS-2).
  static const successText = Color(0xFF047857);
  static const errorText = Color(0xFFDC2626);
  static const accentText = Color(0xFFB45309);
  static const infoText = Color(0xFF0369A1);

  // §2.5 Dark-theme tints.
  static const primaryOnDark = Color(0xFF818CF8);
  static const successOnDark = Color(0xFF34D399);
  static const errorOnDark = Color(0xFFF87171);

  // Extra brand hue used in the blue-violet gradient.
  static const violet = Color(0xFF7C3AED);
  static const indigoDeep = Color(0xFF312E81);
  static const indigoLight = Color(0xFF6366F1);
}

abstract final class PgGradients {
  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [PgColors.primary, PgColors.violet],
  );
  static const hero = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.6, 1),
    colors: [PgColors.indigoLight, PgColors.primary, PgColors.indigoDeep],
  );
  static const success = LinearGradient(
    colors: [PgColors.successOnDark, PgColors.secondary],
  );
  static const premium = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [PgColors.warning, PgColors.accent],
  );
}

abstract final class PgSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
  static const huge = 40.0;
  static const screen = 16.0;
}

abstract final class PgRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const full = 999.0;
}

/// Upper limits for the system text size, only where larger text cannot fit
/// on a small phone. Body text always follows the system setting.
abstract final class PgTextScale {
  static const navigation = 1.0;
  static const compact = 1.15;
  static const control = 1.3;
  static const title = 1.5;
}

abstract final class PgSize {
  /// Minimum touch target (NFR-A11Y-1).
  static const touch = 48.0;
  static const button = 52.0;
  static const navBar = 64.0;
  static const maxContentWidth = 640.0;
}

abstract final class PgMotion {
  static const micro = Duration(milliseconds: 150);
  static const component = Duration(milliseconds: 250);
  static const screen = Duration(milliseconds: 350);
}

abstract final class PgShadows {
  static const card = [
    BoxShadow(color: Color(0x0F0F172A), blurRadius: 16, offset: Offset(0, 4)),
  ];
  static const raised = [
    BoxShadow(color: Color(0x2E4F46E5), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

/// Palette for the original vector illustrations (car, intersection, road).
/// Kept separate from UI tokens so illustrations can be tuned without
/// touching component colours.
abstract final class PgArt {
  static const skyTop = Color(0xFFC7D2FE);
  static const skyBottom = Color(0xFFEEF2FF);
  static const skyTopDark = Color(0xFF1E1B4B);
  static const skyBottomDark = Color(0xFF312E81);
  static const skyline = Color(0xFFA5B4FC);
  static const skylineFar = Color(0xFFC7D2FE);
  static const grass = Color(0xFF86EFAC);
  static const grassDark = Color(0xFF4ADE80);
  static const tree = Color(0xFF16A34A);
  static const asphalt = Color(0xFF475569);
  static const asphaltLight = Color(0xFF64748B);
  static const marking = Color(0xFFFFFFFF);
  static const carBody = Color(0xFFFFFFFF);
  static const carBodyShade = Color(0xFFCBD5E1);
  static const carGlassTop = Color(0xFF1E293B);
  static const carGlassBottom = Color(0xFF4338CA);
  static const tyre = Color(0xFF0F172A);
  static const headlight = Color(0xFFFEF3C7);
  static const carBlue = Color(0xFF3B82F6);
  static const carYellow = Color(0xFFFACC15);
  static const signRed = Color(0xFFDC2626);
  static const shadow = Color(0x330F172A);
}

/// Palette of the animated junctions (docs/QUESTION_ANIMATIONS.md). Fixed in
/// both themes: a traffic light must look like one everywhere.
abstract final class PgSceneArt {
  static const road = Color(0xFF485462);
  static const pavement = Color(0xFFF4F2E5);
  static const kerb = Color(0xFFB9BEBA);
  static const kerbInner = Color(0xFFDFE1DA);
  static const lawnEdge = Color(0xFF81AB71);
  static const lawn = Color(0xFF9AC482);
  static const median = Color(0xFF8FBC78);
  static const divider = Color(0xFFA2C38B);
  static const roadLine = Color(0xFFFAF8E8);
  static const line = Color(0xFFFFFFFF);
  static const lineSoft = Color(0xFFEEEEEE);
  static const zebra = Color(0xFFF4F4ED);
  static const shadow = Color(0x80071320);
  static const treeShadow = Color(0x55203524);
  static const railBed = Color(0xFF89939D);
  static const railSleeper = Color(0xFF566272);
  static const rail = Color(0xFFD8DEE4);
  static const railInner = Color(0xFF66737F);
  static const trackEdge = Color(0xFF828586);
  static const trackRail = Color(0xFFBFC2BC);
  static const trackGap = Color(0xFF687071);
  static const trackBed = Color(0xFF92958C);
  static const trackSleeper = Color(0xFF6B7074);
  static const lampCase = Color(0xFF101A24);
  static const lampOff = Color(0xFF283746);
  static const lampRed = Color(0xFFFF4747);
  static const lampAmber = Color(0xFFFFCC27);
  static const lampGreen = Color(0xFF26F295);
  static const lampArrow = Color(0xFF2AFFB7);
  static const tag = Color(0xFF102639);
  static const oneway = Color(0xFF1670B7);
  static const route = Color(0xFFFFDB67);
  static const indicator = Color(0xFFFFCE44);
  static const indicatorGlow = Color(0x55FFB000);
  static const brake = Color(0xFFFF4237);
  static const sound = Color(0xFFFFE589);
  static const siren = Color(0xFF147AFF);
  static const truckBox = Color(0xFFFADB27);
}
