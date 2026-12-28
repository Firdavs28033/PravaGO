import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/bot_duel.dart';

const botIcon = Icons.smart_toy_rounded;

/// Always says that the opponent is a computer.
String botName(AppLocalizations l, DuelBotLevel level) =>
    l.duelBotName(_levelName(l, level));

String _levelName(AppLocalizations l, DuelBotLevel level) => switch (level) {
  DuelBotLevel.easy => l.duelBotEasy,
  DuelBotLevel.medium => l.duelBotMedium,
  DuelBotLevel.hard => l.duelBotHard,
};

/// Asks for the bot's strength; null when dismissed.
Future<DuelBotLevel?> pickBotLevel(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showModalBottomSheet<DuelBotLevel>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: PgSpace.screen),
              child: Column(
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l.duelBotPick,
                      textAlign: TextAlign.center,
                      style: sheet.text.titleMedium,
                    ),
                  ),
                  const SizedBox(height: PgSpace.xs),
                  Text(
                    l.duelBotNote,
                    textAlign: TextAlign.center,
                    style: sheet.text.bodySmall?.copyWith(
                      color: sheet.pg.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: PgSpace.sm),
            for (final level in DuelBotLevel.values)
              ListTile(
                key: ValueKey('duel-bot-${level.name}'),
                leading: Icon(botIcon, color: sheet.colors.primary),
                title: Text(_levelName(l, level)),
                onTap: () => Navigator.of(sheet).pop(level),
              ),
            const SizedBox(height: PgSpace.sm),
          ],
        ),
      ),
    ),
  );
}
