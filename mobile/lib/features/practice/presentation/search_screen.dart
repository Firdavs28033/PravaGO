import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/content.dart';
import '../domain/search.dart';
import 'practice_providers.dart';
import 'widgets/content_gate.dart';

/// Offline search over questions and road signs, in any script.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  /// Kept on screen while the next query loads, so the list never flickers.
  SearchResults _shown = SearchResults.empty;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = text);
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final searchable = ftsMatch(_query) != null;
    final results = searchable ? ref.watch(searchProvider(_query)) : null;
    if (results?.value case final r?) _shown = r;
    final signs = ref.watch(signsProvider).value ?? const <SignEntry>[];
    final byCode = {for (final s in signs) s.code: s};
    final signHits = [for (final c in _shown.signCodes) ?byCode[c]];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          // Clear of the dev-build corner banner.
          padding: const EdgeInsets.only(right: PgSpace.screen),
          child: TextField(
            key: const ValueKey('search-field'),
            controller: _controller,
            autofocus: true,
            maxLength: 80,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            decoration: InputDecoration(
              hintText: l.searchHint,
              counterText: '',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: l.searchClear,
                onPressed: _clear,
              ),
            ),
          ),
        ),
      ),
      body: ContentGate(
        child: !searchable
            ? EmptyState(
                icon: Icons.search_rounded,
                title: l.searchTitle,
                body: l.searchIntro,
              )
            : results!.hasValue && _shown.isEmpty
            ? EmptyState(
                icon: Icons.search_off_rounded,
                title: l.searchNothingTitle,
                body: l.searchNothingBody,
              )
            : MaxWidth(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    PgSpace.screen,
                    0,
                    PgSpace.screen,
                    PgSpace.xl,
                  ),
                  children: [
                    if (signHits.isNotEmpty) ...[
                      SectionHeader(l.signsTitle),
                      for (final s in signHits) _SignHit(sign: s),
                    ],
                    if (_shown.questions.isNotEmpty) ...[
                      SectionHeader(l.searchQuestions),
                      for (final q in _shown.questions) _QuestionHit(hit: q),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _SignHit extends StatelessWidget {
  const _SignHit({required this.sign});

  final SignEntry sign;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: PgSpace.sm),
    child: PgCard(
      padding: const EdgeInsets.all(PgSpace.md),
      onTap: () => context.push(Routes.sign(sign.code)),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 44,
            child: SvgPicture.memory(
              sign.media.bytes,
              semanticsLabel: sign.media.alt,
            ),
          ),
          const SizedBox(width: PgSpace.md),
          Expanded(child: Text(sign.name, style: context.text.titleSmall)),
        ],
      ),
    ),
  );
}

class _QuestionHit extends StatelessWidget {
  const _QuestionHit({required this.hit});

  final QuestionHit hit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: PgSpace.sm),
    child: PgCard(
      padding: const EdgeInsets.all(PgSpace.md),
      onTap: () => context.push(
        Routes.practice('search', hit.questionId, title: hit.topic),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hit.stem,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: PgSpace.xs),
          Text(
            hit.topic,
            style: context.text.bodySmall?.copyWith(
              color: context.pg.mutedText,
            ),
          ),
        ],
      ),
    ),
  );
}
