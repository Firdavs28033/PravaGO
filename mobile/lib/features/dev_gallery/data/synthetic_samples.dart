// [SYNTHETIC] DEVELOPMENT FIXTURES — DEV FLAVOUR ONLY.
//
// Invented sample data for previewing components. It is NOT exam content,
// NOT official, and must never reach staging or production builds. This file
// is imported only by the dev gallery, which is registered only by
// lib/main_dev.dart (see test/unit/router_test.dart).

abstract final class SyntheticSamples {
  static const marker = '[SYNTHETIC]';

  static const question =
      '[SYNTHETIC] Namuna savol: rasmdagi vaziyatda oq avtomobil qanday harakatlanishi mumkin?';
  static const answers = [
    '[SYNTHETIC] Namuna javob A',
    '[SYNTHETIC] Namuna javob B',
    '[SYNTHETIC] Namuna javob C',
  ];
  static const correctIndex = 1;
  static const wrongIndex = 2;

  static const readiness = 0.72;
  static const weekly = [0.35, 0.5, 0.42, 0.6, 0.55, 0.68, 0.8];

  static const dailyTask = '[SYNTHETIC] Namuna mavzu';
  static const dailyTaskMeta = '[SYNTHETIC] 12 ta savol';

  static const topics = [
    ('[SYNTHETIC] Mavzu 1', 0.8),
    ('[SYNTHETIC] Mavzu 2', 0.45),
    ('[SYNTHETIC] Mavzu 3', 0.1),
  ];

  /// Pricing hypothesis (docs/MONETIZATION.md, Model B). Not live prices.
  static const plans = [
    ('[SYNTHETIC] 14 kun', '14 900 soʻm'),
    ('[SYNTHETIC] 30 kun', '29 900 soʻm'),
    ('[SYNTHETIC] 60 kun', '44 900 soʻm'),
  ];

  static const mentorQuestion = '[SYNTHETIC] Namuna foydalanuvchi savoli';
  static const mentorAnswer =
      '[SYNTHETIC] Namuna javob. Haqiqiy AI Mentor tasdiqlangan bilim bazasiga tayanadi va manbani koʻrsatadi.';

  static const journeyStops = [
    '[SYNTHETIC] 1-bosqich',
    '[SYNTHETIC] 2-bosqich',
    '[SYNTHETIC] 3-bosqich',
    '[SYNTHETIC] 4-bosqich',
  ];
}
