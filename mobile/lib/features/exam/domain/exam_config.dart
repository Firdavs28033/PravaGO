import 'package:flutter/foundation.dart';

/// Versioned exam-simulator parameters for one licence category, read from
/// the signed content pack (docs/LEGAL_REFERENCES.md). There is no default:
/// a category without its own config cannot be simulated.
@immutable
class ExamConfig {
  const ExamConfig({
    required this.code,
    required this.version,
    required this.licenseCategory,
    required this.questionCount,
    required this.timeLimit,
    required this.minCorrect,
    required this.maxIncorrect,
    required this.unansweredCountsAsIncorrect,
    required this.freeAnswerOrder,
    required this.legalReference,
    this.blueprint,
  });

  final String code;
  final int version;
  final String licenseCategory;
  final int questionCount;
  final Duration timeLimit;
  final int minCorrect;
  final int maxIncorrect;
  final bool unansweredCountsAsIncorrect;
  final bool freeAnswerOrder;
  final String legalReference;

  /// Topic slug -> question count; null until a sourced blueprint exists.
  final Map<String, int>? blueprint;

  /// `theory_b@1`: stored with every session (FR-T-3a).
  String get id => '$code@$version';
}
