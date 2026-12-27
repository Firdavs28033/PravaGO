import 'package:flutter/foundation.dart';

import '../../practice/domain/content.dart';

/// What the learner opened the AI instructor with: the question on screen
/// and the option they picked.
@immutable
class AiQuestionContext {
  const AiQuestionContext({required this.question, this.selectedOptionId});

  final PracticeQuestion question;
  final String? selectedOptionId;

  AnswerChoice? get chosen {
    for (final c in question.choices) {
      if (c.id == selectedOptionId) return c;
    }
    return null;
  }

  /// The picked option when it is wrong ("why is my choice wrong").
  AnswerChoice? get wrongChoice => chosen?.isCorrect ?? true ? null : chosen;
}

/// Who stands behind a text. The UI must never show [aiUnreviewed] without
/// its "not reviewed" label (FR-AI-7).
enum AiSource { reviewed, aiUnreviewed, none }

/// Why the server answered without AI.
enum AiFallback { insufficientEvidence, aiUnavailable, quotaExceeded, offline }

@immutable
class AiRuleRef {
  const AiRuleRef({
    required this.document,
    required this.clause,
    required this.version,
    required this.excerpt,
  });

  final String document;
  final String clause;
  final String version;
  final String excerpt;
}

@immutable
class AiOptionReason {
  const AiOptionReason({required this.optionId, required this.reason});

  final String optionId;
  final String reason;
}

@immutable
class AiQuota {
  const AiQuota({
    required this.limit,
    required this.remaining,
    this.aiAvailable,
  });

  final int limit;
  final int remaining;

  /// Null when the response did not say (only the quota endpoint does).
  final bool? aiAvailable;
}

/// One answer, already reduced to what the chat shows. Texts are plain
/// text: they are never rendered as markup.
@immutable
class AiAnswer {
  const AiAnswer({
    required this.source,
    this.id,
    this.targetType,
    this.fallback,
    this.answer = '',
    this.explanation = '',
    this.summary = '',
    this.optionReasons = const [],
    this.refs = const [],
  });

  final AiSource source;

  /// Id and type for a report; null when there is nothing to report.
  final String? id;
  final String? targetType;
  final AiFallback? fallback;
  final String answer;
  final String explanation;
  final String summary;
  final List<AiOptionReason> optionReasons;
  final List<AiRuleRef> refs;

  bool get canReport =>
      source != AiSource.none && id != null && targetType != null;

  AiAnswer withFallback(AiFallback f) => AiAnswer(
    source: source,
    id: id,
    targetType: targetType,
    fallback: f,
    answer: answer,
    explanation: explanation,
    summary: summary,
    optionReasons: optionReasons,
    refs: refs,
  );
}

enum AiFlagReason { wrong, unclear, outdated, other }

enum AiFailure { network, signedOut, rateLimited, notFound, busy, server }

class AiException implements Exception {
  const AiException(this.failure);

  final AiFailure failure;

  @override
  String toString() => 'AiException($failure)';
}

/// The reviewed explanation bundled with the question: shown to guests and
/// whenever the server cannot be reached.
AiAnswer localExplanation(AiQuestionContext c, {AiFallback? fallback}) {
  final wrong = c.wrongChoice;
  return AiAnswer(
    source: AiSource.reviewed,
    fallback: fallback,
    explanation: c.question.explanation,
    optionReasons: [
      for (final o in wrong == null ? c.question.choices : [wrong])
        if (!o.isCorrect && o.whyIncorrect.isNotEmpty)
          AiOptionReason(optionId: o.id, reason: o.whyIncorrect),
    ],
  );
}
