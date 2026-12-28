import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../practice/presentation/widgets/content_gate.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/keyword_card.dart';
import '../domain/keyword_drill.dart';
import 'keyword_card_view.dart';
import 'keywords_providers.dart';

/// Memorising mode: recall the key from the question, reveal it, then say
/// whether it was remembered. [group] limits the run to one topic.
class KeywordDrillScreen extends ConsumerStatefulWidget {
  const KeywordDrillScreen({super.key, this.group});

  final String? group;

  @override
  ConsumerState<KeywordDrillScreen> createState() => _KeywordDrillScreenState();
}

class _KeywordDrillScreenState extends ConsumerState<KeywordDrillScreen> {
  KeywordDrill? _drill;

  void _answer(KeywordDrill drill, {required bool remembered}) {
    unawaited(
      ref
          .read(knownKeywordsProvider.notifier)
          .setKnown(drill.current!.id, known: remembered),
    );
    setState(() => _drill = drill.answer(remembered: remembered));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final deck = ref.watch(keywordDeckProvider);
    final known = ref.watch(knownKeywordsProvider);
    if (deck.isLoading || known.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final cards = deck.value?.cardsOf(widget.group) ?? const <KeywordCard>[];
    // Fixed once at the start: answers must not reshuffle the run.
    final drill = _drill ??= KeywordDrill.start(cards, known.value ?? const {});
    return Scaffold(
      appBar: AppBar(
        title: Text(l.keywordsDrillTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: l.closeAction,
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: cards.isEmpty
            ? EmptyState(
                icon: Icons.key_off_rounded,
                title: l.contentUnavailableTitle,
                body: l.contentUnavailableBody,
              )
            : drill.current == null
            ? EmptyState(
                icon: Icons.emoji_events_rounded,
                title: l.keywordsDoneTitle,
                body: l.keywordsDoneBody(drill.total),
                action: FilledButton(
                  onPressed: () => context.pop(),
                  child: Text(l.closeAction),
                ),
              )
            : MaxWidth(child: _run(context, drill, drill.current!)),
      ),
    );
  }

  Widget _run(BuildContext context, KeywordDrill drill, KeywordCard card) {
    final l = AppLocalizations.of(context);
    final lang = ref.watch(settingsControllerProvider).language.code;
    return Padding(
      padding: const EdgeInsets.all(PgSpace.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.keywordsProgress(drill.remembered, drill.total),
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: PgSpace.sm),
          PgProgressBar(value: drill.remembered / drill.total),
          const SizedBox(height: PgSpace.xl),
          Expanded(
            child: SingleChildScrollView(
              key: ValueKey('${card.id}-${drill.revealed}'),
              child: drill.revealed
                  ? KeywordCardView(card: card, lang: lang)
                  : _Front(
                      title: card.title[lang]!,
                      onTap: () => setState(() => _drill = drill.reveal()),
                    ),
            ),
          ),
          const SizedBox(height: PgSpace.lg),
          if (drill.revealed)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('keyword-again'),
                    onPressed: () => _answer(drill, remembered: false),
                    child: Text(l.keywordsAgain, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: PgSpace.md),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('keyword-remembered'),
                    onPressed: () => _answer(drill, remembered: true),
                    child: Text(
                      l.keywordsRemembered,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            )
          else
            FilledButton(
              key: const ValueKey('keyword-reveal'),
              onPressed: () => setState(() => _drill = drill.reveal()),
              child: Text(l.keywordsReveal),
            ),
        ],
      ),
    );
  }
}

/// The question side of a card.
class _Front extends StatelessWidget {
  const _Front({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PgCard(
    gradient: PgGradients.brand,
    padding: const EdgeInsets.symmetric(
      horizontal: PgSpace.xl,
      vertical: PgSpace.huge,
    ),
    onTap: onTap,
    child: Column(
      children: [
        const ExcludeSemantics(
          child: Icon(Icons.key_rounded, size: 48, color: PgColors.surface),
        ),
        const SizedBox(height: PgSpace.lg),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.text.titleLarge?.copyWith(color: PgColors.surface),
        ),
        const SizedBox(height: PgSpace.sm),
        Text(
          AppLocalizations.of(context).keywordsRecallHint,
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(color: PgColors.surface),
        ),
      ],
    ),
  );
}
