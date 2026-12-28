import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/pg_card.dart';
import '../../../core/widgets/responsive.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../practice/domain/content.dart';
import '../../practice/domain/search.dart';
import '../../practice/presentation/practice_providers.dart';
import '../../practice/presentation/widgets/content_gate.dart';

String signGroupLabel(AppLocalizations l, String group) => switch (group) {
  'warning' => l.signGroupWarning,
  'priority' => l.signGroupPriority,
  'prohibitory' => l.signGroupProhibitory,
  'mandatory' => l.signGroupMandatory,
  'information' => l.signGroupInformation,
  'service' => l.signGroupService,
  'additional' => l.signGroupAdditional,
  _ => l.signGroupOther,
};

/// Offline road-sign encyclopedia, grouped by sign group, with a search by
/// name or number.
class SignsScreen extends ConsumerStatefulWidget {
  const SignsScreen({super.key});

  @override
  ConsumerState<SignsScreen> createState() => _SignsScreenState();
}

class _SignsScreenState extends ConsumerState<SignsScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() => setState(_controller.clear);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loaded = ref.watch(signsProvider);
    final signs = loaded.value ?? const <SignEntry>[];
    final query = _controller.text;
    final groups = <String, List<SignEntry>>{};
    for (final s in filterSigns(signs, query)) {
      groups.putIfAbsent(s.group, () => []).add(s);
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.signsTitle)),
      body: ContentGate(
        child: loaded.hasValue && signs.isEmpty
            ? EmptyState(
                icon: Icons.signpost_outlined,
                title: l.signsEmptyTitle,
                body: l.signsEmptyBody,
              )
            : MaxWidth(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        PgSpace.screen,
                        PgSpace.md,
                        PgSpace.screen,
                        0,
                      ),
                      child: TextField(
                        key: const ValueKey('signs-search'),
                        controller: _controller,
                        maxLength: 80,
                        textInputAction: TextInputAction.search,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: l.signsSearchHint,
                          counterText: '',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: query.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  tooltip: l.searchClear,
                                  onPressed: _clear,
                                ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: loaded.hasValue && groups.isEmpty
                          ? EmptyState(
                              icon: Icons.search_off_rounded,
                              title: l.searchNothingTitle,
                              body: l.searchNothingBody,
                            )
                          : _SignGrid(groups: groups),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _SignGrid extends StatelessWidget {
  const _SignGrid({required this.groups});

  final Map<String, List<SignEntry>> groups;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const side = EdgeInsets.symmetric(horizontal: PgSpace.screen);
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        for (final MapEntry(key: group, value: items) in groups.entries) ...[
          SliverPadding(
            padding: side,
            sliver: SliverToBoxAdapter(
              child: SectionHeader(signGroupLabel(l, group)),
            ),
          ),
          SliverPadding(
            padding: side,
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                // Only the text part of the tile grows with the system font.
                mainAxisExtent:
                    _tilePictureHeight +
                    MediaQuery.textScalerOf(context).scale(_tileTextHeight),
                crossAxisSpacing: PgSpace.md,
                mainAxisSpacing: PgSpace.md,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => _SignTile(sign: items[i]),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: PgSpace.xl)),
      ],
    );
  }
}

const double _tilePictureHeight = 116;
const double _tileTextHeight = 68;

class _SignTile extends StatelessWidget {
  const _SignTile({required this.sign});

  final SignEntry sign;

  @override
  Widget build(BuildContext context) => PgCard(
    padding: const EdgeInsets.all(PgSpace.md),
    onTap: () => context.push(Routes.sign(sign.code)),
    child: Column(
      children: [
        Expanded(
          // The name and the number below say the same.
          child: ExcludeSemantics(child: SvgPicture.memory(sign.media.bytes)),
        ),
        const SizedBox(height: PgSpace.sm),
        Text(
          sign.code,
          style: context.text.labelMedium?.copyWith(
            color: context.pg.mutedText,
          ),
        ),
        Text(
          sign.name,
          textAlign: TextAlign.center,
          style: context.text.bodySmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

class SignDetailScreen extends ConsumerWidget {
  const SignDetailScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final signs = ref.watch(signsProvider).value ?? const <SignEntry>[];
    final sign = signs.where((s) => s.code == code).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(l.signsTitle)),
      body: ContentGate(
        child: sign == null
            ? const SizedBox.shrink()
            : MaxWidth(
                child: ListView(
                  padding: const EdgeInsets.all(PgSpace.screen),
                  children: [
                    PgCard(
                      child: SizedBox(
                        height: 200,
                        child: SvgPicture.memory(
                          sign.media.bytes,
                          semanticsLabel: sign.media.alt,
                        ),
                      ),
                    ),
                    const SizedBox(height: PgSpace.lg),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${sign.code} · ${signGroupLabel(l, sign.group)}',
                            style: context.text.labelLarge?.copyWith(
                              color: context.pg.mutedText,
                            ),
                          ),
                        ),
                        if (sign.synthetic) const SyntheticBadge(),
                      ],
                    ),
                    const SizedBox(height: PgSpace.sm),
                    Semantics(
                      header: true,
                      child: Text(sign.name, style: context.text.titleLarge),
                    ),
                    const SizedBox(height: PgSpace.md),
                    Text(sign.description, style: context.text.bodyLarge),
                  ],
                ),
              ),
      ),
    );
  }
}
