import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/responsive.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../practice/presentation/widgets/content_gate.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/keyword_card.dart';
import 'keyword_card_view.dart';
import 'keywords_providers.dart';

/// Key numbers and rules in a short, memorable form, by topic.
class KeywordsScreen extends ConsumerStatefulWidget {
  const KeywordsScreen({super.key});

  @override
  ConsumerState<KeywordsScreen> createState() => _KeywordsScreenState();
}

class _KeywordsScreenState extends ConsumerState<KeywordsScreen> {
  String? _group;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final deck = ref.watch(keywordDeckProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.keywordsTitle)),
      body: switch (deck) {
        AsyncData(:final value?) => _body(context, value),
        AsyncData() || AsyncError() => EmptyState(
          icon: Icons.key_off_rounded,
          title: l.contentUnavailableTitle,
          body: l.contentUnavailableBody,
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _body(BuildContext context, KeywordDeck deck) {
    final l = AppLocalizations.of(context);
    final lang = ref.watch(settingsControllerProvider).language.code;
    final known = ref.watch(knownKeywordsProvider).value ?? const <String>{};
    final cards = deck.cardsOf(_group);
    return Column(
      children: [
        if (!deck.instructorReviewed)
          ContentNotice(
            icon: Icons.fact_check_outlined,
            color: context.pg.infoText,
            text: l.keywordsReviewNote(
              DateFormat('dd.MM.yyyy').format(deck.rulesEdition),
            ),
          ),
        Expanded(
          child: MaxWidth(
            child: CustomScrollView(
              // A new topic starts at the top.
              key: ValueKey(_group),
              slivers: [
                SliverToBoxAdapter(child: _groupChips(context, deck, lang)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PgSpace.screen,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _Progress(
                      known: cards.where((c) => known.contains(c.id)).length,
                      total: cards.length,
                      group: _group,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(PgSpace.screen),
                  sliver: SliverList.separated(
                    itemCount: cards.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: PgSpace.md),
                    itemBuilder: (context, i) => KeywordCardView(
                      card: cards[i],
                      lang: lang,
                      known: known.contains(cards[i].id),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _groupChips(BuildContext context, KeywordDeck deck, String lang) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      key: const PageStorageKey('keyword-groups'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: PgSpace.screen,
        vertical: PgSpace.md,
      ),
      child: Row(
        children: [
          for (final (id, name) in [
            (null, l.keywordsAll),
            for (final g in deck.groups) (g.id, g.name[lang]!),
          ]) ...[
            ChoiceChip(
              key: ValueKey('keyword-group-${id ?? 'all'}'),
              label: Text(name),
              selected: _group == id,
              onSelected: (_) => setState(() => _group = id),
            ),
            const SizedBox(width: PgSpace.sm),
          ],
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.known,
    required this.total,
    required this.group,
  });

  final int known;
  final int total;
  final String? group;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.keywordsProgress(known, total),
            style: context.text.titleSmall,
          ),
          const SizedBox(height: PgSpace.sm),
          PgProgressBar(value: total == 0 ? 0 : known / total),
          const SizedBox(height: PgSpace.lg),
          FilledButton.icon(
            key: const ValueKey('keywords-start'),
            onPressed: () => context.push(Routes.keywordDrill(group)),
            icon: const Icon(Icons.psychology_rounded),
            label: Text(known == total ? l.keywordsRepeatAll : l.keywordsStart),
          ),
        ],
      ),
    );
  }
}
