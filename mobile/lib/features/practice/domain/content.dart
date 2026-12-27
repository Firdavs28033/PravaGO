import 'package:flutter/foundation.dart';

import 'scene.dart';

/// Read-only learning content, resolved to one display language.
///
/// Ids are the server's immutable revision/option ids, so attempts always
/// point at exactly the text the learner saw.

@immutable
class TopicInfo {
  const TopicInfo({
    required this.id,
    required this.slug,
    required this.name,
    required this.categorySlug,
    required this.questionCount,
  });

  final String id;
  final String slug;
  final String name;
  final String categorySlug;
  final int questionCount;
}

@immutable
class AnswerChoice {
  const AnswerChoice({
    required this.id,
    required this.text,
    required this.isCorrect,
    required this.whyIncorrect,
  });

  final String id;
  final String text;
  final bool isCorrect;
  final String whyIncorrect;
}

@immutable
class MediaItem {
  const MediaItem({required this.id, required this.bytes, required this.alt});

  final String id;
  final Uint8List bytes;
  final String alt;
}

/// Who checked a question (pack column `questions.review`).
enum QuestionReview {
  /// A qualified instructor approved it.
  instructor,

  /// Compared with the text of the traffic rules, not by an instructor.
  rulesText,

  none;

  static QuestionReview parse(String value) => switch (value) {
    'instructor' => instructor,
    'rules_text' => rulesText,
    _ => none,
  };
}

/// Origin of a question. [kind] is the backend's `Source.Kind` value:
/// `official`, `partner`, `in_house` or `synthetic`.
@immutable
class ContentSource {
  const ContentSource({required this.kind, required this.name});

  final String kind;
  final String name;
}

@immutable
class RuleRef {
  const RuleRef({
    required this.document,
    required this.version,
    required this.clause,
  });

  final String document;
  final String version;
  final String clause;
}

@immutable
class PracticeQuestion {
  const PracticeQuestion({
    required this.revisionId,
    required this.questionId,
    required this.publicCode,
    required this.topicId,
    required this.stem,
    required this.explanation,
    required this.choices,
    required this.synthetic,
    this.media,
    this.source,
    this.review = QuestionReview.none,
    this.ruleRefs = const [],
    this.animation,
  });

  final String revisionId;
  final String questionId;
  final String publicCode;
  final String topicId;
  final String stem;
  final String explanation;
  final List<AnswerChoice> choices;
  final bool synthetic;
  final MediaItem? media;

  /// Where the question comes from (FR-Q-4).
  final ContentSource? source;

  final QuestionReview review;

  /// Traffic-rule clauses the explanation is based on (FR-Q-3).
  final List<RuleRef> ruleRefs;

  /// Shown after answering, in place of [media]; most questions have none.
  final QuestionAnimation? animation;

  AnswerChoice get correct => choices.firstWhere((c) => c.isCorrect);
}

@immutable
class TicketInfo {
  const TicketInfo({
    required this.id,
    required this.code,
    required this.name,
    required this.categoryCode,
    required this.questionCount,
  });

  final String id;
  final String code;
  final String name;
  final String categoryCode;
  final int questionCount;
}

@immutable
class SignEntry {
  const SignEntry({
    required this.code,
    required this.group,
    required this.name,
    required this.description,
    required this.media,
    required this.synthetic,
  });

  final String code;
  final String group;
  final String name;
  final String description;
  final MediaItem media;
  final bool synthetic;
}

/// Topic with its exam blueprint weight (learning engine input).
@immutable
class LearningTopic {
  const LearningTopic({required this.info, required this.weight});

  final TopicInfo info;
  final double weight;
}

/// Question metadata the learning engine needs (no texts).
@immutable
class LearningQuestion {
  const LearningQuestion({
    required this.questionId,
    required this.topicId,
    required this.difficulty,
  });

  final String questionId;
  final String topicId;
  final int difficulty;
}

@immutable
class LearningContent {
  const LearningContent({required this.topics, required this.questions});

  final List<LearningTopic> topics;
  final List<LearningQuestion> questions;
}

/// Outcome and time of a question's most recent answer.
typedef LatestAnswer = ({bool correct, DateTime at});

/// Where a practice session's questions come from. Five are chosen by the learning engine (Phase 4): `review` = daily review queue,
/// `smart` = adaptive selection (all topics or one topic), `quick` =
/// 5-minute practice, `repeated` = confusing questions, `placement` =
/// starting test. `marathon` = every question of the category in legs,
/// `saved` = bookmarked questions, `search` = one question opened from
/// search. Values are stored by name, so only append.
enum PracticeMode {
  topic,
  ticket,
  mistakes,
  exam,
  review,
  smart,
  quick,
  repeated,
  placement,
  marathon,
  saved,
  search,
}
