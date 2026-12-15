import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/learning_engine.dart';
import '../domain/learning_snapshot.dart';

/// Localized title of a plan task.
String taskTitle(AppLocalizations l, PlanTask t, LearningSnapshot s) =>
    switch (t.kind) {
      PlanTaskKind.review => l.taskReview(t.count),
      PlanTaskKind.mistakes => l.taskMistakes(t.count),
      PlanTaskKind.topic => l.taskTopic(s.topicName(t.topic!), t.count),
      PlanTaskKind.mockExam => l.taskMock,
    };

/// Human-readable reason (reason code + parameters) in the UI language.
String taskReason(AppLocalizations l, PlanTask t, LearningSnapshot s) {
  final topic = t.topic == null ? '' : s.topicName(t.topic!);
  final p = t.params;
  return switch (t.reason) {
    ReasonCode.dueReview => l.reasonDueReview(p['count'] ?? t.count),
    ReasonCode.repeatedMistake => l.reasonRepeatedMistake(
      p['count'] ?? t.count,
    ),
    ReasonCode.weakTopic =>
      (p['wrong'] ?? 0) > 0
          ? l.reasonWeakTopic(topic, p['mastery'] ?? 0, p['wrong']!)
          : l.reasonWeakTopicNoWrong(topic, p['mastery'] ?? 0),
    ReasonCode.notStartedTopic => l.reasonNotStartedTopic(topic),
    ReasonCode.maintainTopic => l.reasonMaintainTopic(topic, p['mastery'] ?? 0),
    ReasonCode.mockExamDue => l.reasonMockExamDue,
    ReasonCode.examDateNear => l.reasonExamDateNear(p['days_left'] ?? 1),
    // Only used for single questions, never for plan tasks.
    ReasonCode.newQuestion => l.reasonNotStartedTopic(topic),
  };
}

IconData taskIcon(PlanTask t) => switch (t.kind) {
  PlanTaskKind.review => Icons.update_rounded,
  PlanTaskKind.mistakes => Icons.psychology_alt_rounded,
  PlanTaskKind.topic => Icons.menu_book_rounded,
  PlanTaskKind.mockExam => Icons.timer_rounded,
};

Color taskColor(BuildContext context, PlanTask t) => switch (t.kind) {
  PlanTaskKind.review => context.pg.info,
  PlanTaskKind.mistakes => context.pg.accent,
  PlanTaskKind.topic => context.colors.primary,
  PlanTaskKind.mockExam => context.pg.success,
};

/// Opens the practice run (or exam intro) that fulfils a plan task.
void openTask(BuildContext context, PlanTask t, LearningSnapshot s) {
  final l = AppLocalizations.of(context);
  final title = taskTitle(l, t, s);
  switch (t.kind) {
    case PlanTaskKind.review:
      context.push(Routes.practice('review', 'queue', title: title));
    case PlanTaskKind.mistakes:
      context.push(Routes.practice('repeated', 'all', title: title));
    case PlanTaskKind.topic:
      context.push(Routes.practice('smart', t.topic!, title: title));
    case PlanTaskKind.mockExam:
      context.go(Routes.exam);
  }
}
