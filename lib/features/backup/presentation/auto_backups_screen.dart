import 'dart:async';

import 'package:dupe/app/widgets/load_error_view.dart';
import 'package:dupe/core/logging/app_log.dart';
import 'package:dupe/features/backup/data/auto_backups.dart';
import 'package:dupe/features/backup/presentation/backup_actions.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Automatic backups, newest first; each one can be merged, restored
/// exactly or exported, and all of them read back ("Vérifier", PLAN_V5
/// phase 40) to see that none is damaged.
class AutoBackupsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AutoBackupsScreen> createState() => _State();
}

class _State extends ConsumerState<AutoBackupsScreen> {
  /// Readable or not, by backup name; empty before "Vérifier".
  final _readable = <String, bool>{};
  var _checking = false;

  Future<void> _checkAll(List<AutoBackup> backups) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(autoBackupsProvider);
    // Only this check: older results may name backups pruned since.
    setState(() {
      _checking = true;
      _readable.clear();
    });
    for (final b in backups) {
      var ok = true;
      try {
        await store.check(b);
      } on Object catch (e) {
        ok = false;
        appLog.warning('backup', '${b.name}: $e');
      }
      if (!mounted) return;
      setState(() => _readable[b.name] = ok);
    }
    setState(() => _checking = false);
    final ok = _readable.values.where((v) => v).length;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.autoBackupsChecked(ok, backups.length))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final backups = ref.watch(autoBackupListProvider);
    final list = backups.value ?? const <AutoBackup>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.autoBackups),
        actions: [
          IconButton(
            key: const Key('autoBackupsCheck'),
            tooltip: l10n.autoBackupsCheck,
            icon: _checking
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.fact_check_outlined),
            onPressed: _checking || list.isEmpty
                ? null
                : () => unawaited(_checkAll(list)),
          ),
        ],
      ),
      body: switch (backups) {
        AsyncData(value: []) => Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.autoBackupsEmpty),
        ),
        AsyncData(:final value) => ListView(
          children: [
            for (final b in value) _BackupTile(b, readable: _readable[b.name]),
          ],
        ),
        AsyncError(:final error) => LoadErrorView(error),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _BackupTile extends ConsumerWidget {
  const new(this.backup, {this.readable});

  final AutoBackup backup;

  /// Null before "Vérifier".
  final bool? readable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final when = DateFormat.yMMMd(l10n.localeName)
        .add_Hm()
        .format(backup.at.toLocal());
    final kind = switch (backup.kind) {
      AutoBackupKind.weekly => l10n.autoBackupWeekly,
      AutoBackupKind.beforeImport => l10n.autoBackupBeforeImport,
      AutoBackupKind.beforeRestore => l10n.autoBackupBeforeRestore,
    };
    final label = '$when · $kind';
    return ListTile(
      key: Key('autoBackup-${backup.name}'),
      leading: Icon(switch (backup.kind) {
        AutoBackupKind.weekly => Icons.event_repeat,
        AutoBackupKind.beforeImport => Icons.upload_file,
        AutoBackupKind.beforeRestore => Icons.settings_backup_restore,
      }),
      title: Text(when),
      subtitle: Text(
        [
          kind,
          l10n.autoBackupItems(backup.items),
          if (backup.series case final n? when n > 0) l10n.autoBackupSeries(n),
          if (readable == false) l10n.autoBackupDamaged,
        ].join(' · '),
      ),
      trailing: switch (readable) {
        null => null,
        true => Icon(
          Icons.check_circle_outline,
          semanticLabel: l10n.autoBackupReadable,
        ),
        false => Icon(
          Icons.error_outline,
          color: Theme.of(context).colorScheme.error,
          semanticLabel: l10n.autoBackupDamaged,
        ),
      },
      onTap: () => unawaited(BackupActions(context).restoreAuto(backup, label)),
    );
  }
}
