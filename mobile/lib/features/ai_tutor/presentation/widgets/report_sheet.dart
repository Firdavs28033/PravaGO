import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/ai_models.dart';

typedef AiReport = ({AiFlagReason reason, String comment});

/// Asks what is wrong with an answer; null when dismissed.
Future<AiReport?> showReportSheet(BuildContext context) =>
    showModalBottomSheet<AiReport>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.pg.card,
      builder: (context) => const _ReportSheet(),
    );

class _ReportSheet extends StatefulWidget {
  const _ReportSheet();

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _comment = TextEditingController();
  AiFlagReason _reason = AiFlagReason.wrong;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = {
      AiFlagReason.wrong: l.aiReportWrong,
      AiFlagReason.unclear: l.aiReportUnclear,
      AiFlagReason.outdated: l.aiReportOutdated,
      AiFlagReason.other: l.aiReportOther,
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          PgSpace.screen,
          0,
          PgSpace.screen,
          PgSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.aiReportTitle, style: context.text.titleMedium),
            const SizedBox(height: PgSpace.sm),
            RadioGroup<AiFlagReason>(
              groupValue: _reason,
              onChanged: (r) => setState(() => _reason = r!),
              child: Column(
                children: [
                  for (final MapEntry(:key, :value) in labels.entries)
                    RadioListTile<AiFlagReason>(
                      key: ValueKey('ai-reason-${key.name}'),
                      contentPadding: EdgeInsets.zero,
                      value: key,
                      title: Text(value, style: context.text.bodyLarge),
                    ),
                ],
              ),
            ),
            const SizedBox(height: PgSpace.sm),
            TextField(
              controller: _comment,
              maxLength: 500,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l.aiReportComment,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(PgRadius.md),
                ),
              ),
            ),
            const SizedBox(height: PgSpace.md),
            FilledButton(
              key: const ValueKey('ai-report-send'),
              onPressed: () => Navigator.pop(context, (
                reason: _reason,
                comment: _comment.text,
              )),
              child: Text(l.aiReportSend),
            ),
          ],
        ),
      ),
    );
  }
}
