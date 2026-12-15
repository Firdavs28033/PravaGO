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
import '../../practice/presentation/practice_providers.dart';
import '../../practice/presentation/widgets/content_gate.dart';

String signGroupLabel(AppLocalizations l, String group) => switch (group) {
  'warning' => l.signGroupWarning,
  'priority' => l.signGroupPriority,
  'prohibitory' => l.signGroupProhibitory,
  'mandatory' => l.signGroupMandatory,
  'information' => l.signGroupInformation,
  'service' => l.signGroupService,
  _ => l.signGroupOther,
};

/// Offline road-sign encyclopedia, grouped by sign group.
class SignsScreen extends ConsumerWidget {
  const SignsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final signs = ref.watch(signsProvider).value ?? const <SignEntry>[];
    final groups = <String, List<SignEntry>>{};
    for (final s in signs) {
      groups.putIfAbsent(s.group, () => []).add(s);
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.signsTitle)),
      body: ContentGate(
        child: MaxWidth(
          child: CustomScrollView(
            slivers: [
              for (final MapEntry(key: group, value: items)
                  in groups.entries) ...[
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PgSpace.screen,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: SectionHeader(signGroupLabel(l, group)),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PgSpace.screen,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 180,
                          mainAxisExtent: 168,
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
          ),
        ),
      ),
    );
  }
}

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
          child: SvgPicture.memory(
            sign.media.bytes,
            semanticsLabel: sign.media.alt,
          ),
        ),
        const SizedBox(height: PgSpace.sm),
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
                            signGroupLabel(l, sign.group),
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
