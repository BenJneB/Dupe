import 'dart:convert';

import 'package:dupe/app/error_text.dart';
import 'package:dupe/features/backup/data/backup_check.dart';
import 'package:dupe/features/backup/data/file_io.dart';
import 'package:dupe/features/backup/data/json_backup.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Settings → "Vérifier un fichier de sauvegarde" (PLAN_V5 phase 40): a JSON
/// backup or a full archive is read and summed up; nothing is restored.
Future<void> checkBackupFile(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  void show(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
  try {
    final file = await ref
        .read(fileIoProvider)
        .open(
          label: 'Sauvegarde',
          extensions: const ['json', 'zip'],
          mimeTypes: const ['application/json', 'application/zip'],
        );
    if (file == null) return;
    final summary = file.name.toLowerCase().endsWith('.zip')
        ? summarizeArchive(file.bytes)
        : summarizeBackup(utf8.decode(file.bytes));
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => _SummaryDialog(file.name, summary),
    );
  } on BackupFormatException {
    show(l10n.restoreInvalid);
  } on FormatException {
    show(l10n.restoreInvalid); // Not UTF-8: not a backup.
  } on Object catch (e, stack) {
    show(l10n.fileError(reportError(l10n, 'backup', e, stack)));
  }
}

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
              l10n.backupCheckDate(
                DateFormat.yMMMd(l10n.localeName).add_Hm().format(at),
              ),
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
