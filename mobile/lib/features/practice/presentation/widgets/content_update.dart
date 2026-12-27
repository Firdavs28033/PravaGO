import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/content/content_providers.dart';
import '../../../../core/content/content_updater.dart';
import '../../../../core/widgets/icon_chip.dart';
import '../../../../l10n/gen/app_localizations.dart';

String _message(AppLocalizations l, ContentUpdateResult r, bool hadContent) =>
    switch (r.outcome) {
      ContentUpdateOutcome.upToDate =>
        hadContent ? l.updateUpToDate : l.updateNothingYet,
      ContentUpdateOutcome.staged =>
        hadContent ? l.updateReady : l.updateInstalled,
      ContentUpdateOutcome.needsConfirmation => '',
      ContentUpdateOutcome.offline => l.errNetwork,
      ContentUpdateOutcome.failed => l.updateFailed,
    };

/// Checks for new content and tells the learner the result; asks before a
/// large download.
Future<void> checkForContent(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final updates = ref.read(contentUpdateProvider.notifier);
  final hadContent = ref.read(contentStateProvider).value?.isReady ?? false;
  var result = await updates.check(allowLarge: false);
  if (result?.outcome == ContentUpdateOutcome.needsConfirmation) {
    if (!context.mounted) return;
    final megabytes = (result!.sizeBytes! / (1024 * 1024)).ceil();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.updateLargeTitle),
        content: Text(l.updateLargeBody(megabytes)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.updateDownload),
          ),
        ],
      ),
    );
    if (!(ok ?? false)) return;
    result = await updates.check(allowLarge: true);
  }
  if (result == null) return; // a check was already running
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(_message(l, result, hadContent))));
}

/// Profil → Ilova haqida: question bank version and manual update check.
class ContentUpdateTile extends ConsumerWidget {
  const ContentUpdateTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final manifest = ref.watch(contentStateProvider).value?.manifest;
    final running = ref.watch(contentUpdateProvider.select((s) => s.running));
    return ListTile(
      key: const ValueKey('content-update'),
      leading: IconChip(
        icon: Icons.cloud_download_rounded,
        color: context.colors.primary,
      ),
      title: Text(
        manifest == null
            ? l.updateNoContent
            : l.updateVersion(manifest.packVersion),
      ),
      subtitle: Text(running ? l.updateChecking : l.updateCheck),
      trailing: running
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.refresh_rounded),
      onTap: running ? null : () => checkForContent(context, ref),
    );
  }
}

/// Download button for the "no content yet" state.
class ContentUpdateButton extends ConsumerWidget {
  const ContentUpdateButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final running = ref.watch(contentUpdateProvider.select((s) => s.running));
    return FilledButton.icon(
      onPressed: running ? null : () => checkForContent(context, ref),
      icon: const Icon(Icons.cloud_download_rounded),
      label: Text(running ? l.updateChecking : l.updateDownload),
    );
  }
}
