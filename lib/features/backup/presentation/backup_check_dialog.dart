import 'package:dupe/core/utils/formatters.dart';
import 'package:dupe/features/backup/data/backup_check.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The summary of a checked backup file (`BackupActions.checkFile`).
Future<void> showBackupSummary(
  BuildContext context,
  String name,
  BackupSummary summary,
) => showDialog<void>(
  context: context,
  builder: (context) => _SummaryDialog(name, summary),
);

class _SummaryDialog extends StatelessWidget {
  const new(this.name, this.summary);

  final String name;
  final BackupSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    final s = summary;
    return AlertDialog(
      key: const Key('backupCheckDialog'),
      icon: const Icon(Icons.verified_outlined),
      title: Text(l10n.backupCheckTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name),
          if (s.exportedAt case final at?)
            Text(
              l10n.backupCheckDate(Formatters.dateTime(at, l10n.localeName)),
            ),
          const SizedBox(height: 8),
          Text(l10n.backupCheckContents(s.items, s.series, s.loans)),
          if (s.photos case final photos?) Text(l10n.backupCheckPhotos(photos)),
          if (s.missingPhotos > 0)
            Text(
              l10n.backupCheckMissingPhotos(s.missingPhotos),
              style: TextStyle(color: error),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}
