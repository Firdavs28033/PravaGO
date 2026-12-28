import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/icon_chip.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../practice/presentation/widgets/content_gate.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/plan_repository.dart';
import '../domain/learning_engine.dart';
import '../domain/learning_snapshot.dart';
import 'learning_providers.dart';
import 'plan_texts.dart';

/// 14-day personal study plan (docs/SMART_LEARNING_ENGINE.md §3.7). Every
/// task shows why it was recommended; nothing is ever locked.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final snapshot = ref.watch(learningSnapshotProvider);
    final s = snapshot.value;
    return Scaffold(
      appBar: AppBar(title: Text(l.planTitle)),
      body: ContentGate(
        child: s == null
            ? const Center(child: CircularProgressIndicator())
            : MaxWidth(
                child: !s.hasPlan || s.planEnded
                    ? _PlanSetup(ended: s.planEnded)
                    : _PlanView(snapshot: s),
              ),
      ),
    );
  }
}

class _PlanSetup extends ConsumerStatefulWidget {
  const _PlanSetup({required this.ended});

  final bool ended;

  @override
  ConsumerState<_PlanSetup> createState() => _PlanSetupState();
}

class _PlanSetupState extends ConsumerState<_PlanSetup> {
  static const _choices = [10, 15, 30, 45];
  int _minutes = LearningSnapshot.defaultDailyMinutes;
  DateTime? _exam;

  Future<void> _pickDate() async {
    final now = ref.read(nowProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _exam ?? today.add(const Duration(days: 14)),
      firstDate: today.add(const Duration(days: 1)),
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _exam = picked);
  }

  Future<void> _create() async {
    final now = ref.read(nowProvider)();
    await ref
        .read(planRepositoryProvider)
        .save(
          _category(ref),
          PlanSettings(
            startDay: epochDay(now),
            examDay: _exam == null ? null : epochDay(_exam!),
            dailyMinutes: _minutes,
          ),
        );
    ref.invalidate(planSettingsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    return ListView(
      padding: const EdgeInsets.all(PgSpace.screen),
      children: [
        if (widget.ended) ...[
          PgCard(
            child: Row(
              children: [
                IconChip(
                  icon: Icons.emoji_events_rounded,
                  color: context.pg.accent,
                ),
                const SizedBox(width: PgSpace.md),
                Expanded(
                  child: Text(l.planEnded, style: context.text.bodyMedium),
                ),
              ],
            ),
          ),
          const SizedBox(height: PgSpace.lg),
        ],
        Semantics(
          header: true,
          child: Text(l.planSetupTitle, style: context.text.headlineSmall),
        ),
        const SizedBox(height: PgSpace.sm),
        Text(l.planSetupBody, style: context.text.bodyMedium),
        SectionHeader(l.planDailyTime),
        Wrap(
          spacing: PgSpace.sm,
          runSpacing: PgSpace.sm,
          children: [
            for (final m in _choices)
              ChoiceChip(
                key: ValueKey('plan-minutes-$m'),
                label: Text(l.planMinutes(m)),
                selected: _minutes == m,
                onSelected: (_) => setState(() => _minutes = m),
              ),
          ],
        ),
        SectionHeader(l.planExamDate),
        PgCard(
          // The buttons move to their own line when the text is large.
          child: OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            overflowAlignment: OverflowBarAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconChip(icon: Icons.event_rounded, color: context.pg.info),
                  const SizedBox(width: PgSpace.md),
                  Flexible(
                    child: Text(
                      _exam == null
                          ? l.planExamDateNone
                          : MaterialLocalizations.of(context)
                                .formatMediumDate(_exam!),
                      key: ValueKey('plan-exam-$loc'),
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.end,
                children: [
                  if (_exam != null)
                    TextButton(
                      onPressed: () => setState(() => _exam = null),
                      child: Text(l.planClearDate),
                    ),
                  TextButton(onPressed: _pickDate, child: Text(l.planPickDate)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PgSpace.xxl),
        FilledButton(
          key: const ValueKey('plan-create'),
          onPressed: _create,
          child: Text(l.planCreate),
        ),
      ],
    );
  }
}

class _PlanView extends ConsumerWidget {
  const _PlanView({required this.snapshot});

  final LearningSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = snapshot;
    final today = s.todayPlan;
    final total = s.planLength;
    final dayNo = (today?.index ?? 0) + 1;
    final allDone = today != null && s.todayDone.every((d) => d);
    final upcoming = s.plan.where((d) => d.day != s.today).toList();
    return ListView(
      padding: const EdgeInsets.all(PgSpace.screen),
      children: [
        PgCard(
          gradient: PgGradients.brand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.planDayOf(dayNo, total),
                key: const ValueKey('plan-day-of'),
                style: context.text.titleLarge?.copyWith(
                  color: PgColors.surface,
                ),
              ),
              const SizedBox(height: PgSpace.md),
              PgProgressBar(value: total == 0 ? 0 : dayNo / total),
            ],
          ),
        ),
        SectionHeader(l.planToday),
        if (today == null || today.tasks.isEmpty || allDone)
          PgCard(
            child: Row(
              children: [
                IconChip(
                  icon: Icons.check_circle_rounded,
                  color: context.pg.success,
                ),
                const SizedBox(width: PgSpace.md),
                Expanded(
                  child: Text(
                    l.planAllDoneToday,
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        if (today != null)
          for (var i = 0; i < today.tasks.length; i++) ...[
            const SizedBox(height: PgSpace.sm),
            PlanTaskCard(
              key: ValueKey('plan-task-$i'),
              task: today.tasks[i],
              snapshot: s,
              done: s.todayDone[i],
            ),
          ],
        if (upcoming.isNotEmpty) SectionHeader(l.planUpcoming),
        for (final d in upcoming)
          Padding(
            padding: const EdgeInsets.only(bottom: PgSpace.sm),
            child: PgCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.planDayLabel(d.index + 1),
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: PgSpace.xs),
                  for (final t in d.tasks)
                    Padding(
                      padding: const EdgeInsets.only(top: PgSpace.xs),
                      child: Row(
                        children: [
                          Icon(
                            taskIcon(t),
                            size: 18,
                            color: taskColor(context, t),
                          ),
                          const SizedBox(width: PgSpace.sm),
                          Expanded(
                            child: Text(
                              taskTitle(l, t, s),
                              style: context.text.bodyMedium,
                            ),
                          ),
                          Text(
                            l.taskMinutes(t.minutes),
                            style: context.text.bodySmall?.copyWith(
                              color: context.pg.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: PgSpace.lg),
        OutlinedButton.icon(
          key: const ValueKey('plan-reset'),
          onPressed: () async {
            await ref.read(planRepositoryProvider).clear(_category(ref));
            ref.invalidate(planSettingsProvider);
          },
          icon: const Icon(Icons.refresh_rounded),
          label: Text(l.planReset),
        ),
      ],
    );
  }
}

/// One plan task with its reason and a start button (or a done mark).
class PlanTaskCard extends StatelessWidget {
  const PlanTaskCard({
    super.key,
    required this.task,
    required this.snapshot,
    required this.done,
  });

  final PlanTask task;
  final LearningSnapshot snapshot;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = taskTitle(l, task, snapshot);
    return PgCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconChip(icon: taskIcon(task), color: taskColor(context, task)),
          const SizedBox(width: PgSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  l.taskMinutes(task.minutes),
                  style: context.text.bodySmall?.copyWith(
                    color: context.pg.mutedText,
                  ),
                ),
                const SizedBox(height: PgSpace.sm),
                Text(
                  taskReason(l, task, snapshot),
                  key: const ValueKey('plan-task-reason'),
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: PgSpace.sm),
          if (done)
            Semantics(
              label: l.planTaskDone,
              child: Icon(
                Icons.check_circle_rounded,
                color: context.pg.success,
                size: 32,
              ),
            )
          else
            PlayButton(
              semanticLabel: l.dailyTaskStartSemantics(title),
              onPressed: () => openTask(context, task, snapshot),
            ),
        ],
      ),
    );
  }
}

/// Round green play button ("Bugungi vazifa" card in the design reference).
class PlayButton extends StatelessWidget {
  const PlayButton({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
  });

  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel,
    excludeSemantics: true,
    child: SizedBox(
      width: PgSize.touch,
      height: PgSize.touch,
      child: IconButton.filled(
        style: IconButton.styleFrom(
          backgroundColor: context.pg.success,
          foregroundColor: PgColors.slate900,
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.play_arrow_rounded),
      ),
    ),
  );
}

LicenceCategory _category(WidgetRef ref) =>
    ref.read(settingsControllerProvider).category ?? LicenceCategory.b;
