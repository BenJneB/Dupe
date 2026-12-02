import 'dart:convert';
import 'dart:typed_data';

import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/backup/data/auto_backups.dart';
import 'package:dupe/features/backup/data/file_io.dart';
import 'package:dupe/features/backup/data/json_backup.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_file_io.dart';
import '../../helpers/memory_backup_store.dart';
import '../../helpers/scan_helpers.dart';
import '../../helpers/screen_helpers.dart';

/// PLAN_V5 phase 40: a backup file checked without restoring it.
void main() {
  late String json;
  final at = DateTime(2026, 12, 2, 9, 30);

  Future<void> seed(AppDatabase db) async {
    final repo = repoOf(db);
    final series = repo.newSeries(CollectionType.bd).copyWith(title: 'Blast');
    await repo.saveSeries(series);
    await repo.addVolumeRange(series, from: 1, to: 4);
    json = await JsonBackup(db).export(now: at);
  }

  OpenedFile file(String name, String text) =>
      (name: name, bytes: Uint8List.fromList(utf8.encode(text)));

  testWidgets('a backup file is summed up, nothing restored', (tester) async {
    final files = FakeFileIo();
    await pumpApp(
      tester,
      seed: seed,
      overrides: [fileIoProvider.overrideWithValue(files)],
    );
    files.toOpen = file('dupe-sauvegarde.json', json);
    await openSettings(tester);
    await tapTile(tester, 'checkBackupFile');

    expect(find.byKey(const Key('backupCheckDialog')), findsOneWidget);
    expect(find.text('4 ouvrages · 1 série · aucun prêt'), findsOneWidget);
    expect(find.textContaining('2 déc. 2026'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();

    // Cut in half (copy interrupted): said so.
    files.toOpen = file('coupee.json', json.substring(0, json.length ~/ 2));
    await tapTile(tester, 'checkBackupFile');
    expect(
      find.text('Ce fichier n’est pas une sauvegarde Dupe'),
      findsOneWidget,
    );
  });

  testWidgets('a damaged automatic backup is pointed out', (tester) async {
    final store = MemoryBackupStore();
    await pumpApp(
      tester,
      seed: (db) async {
        await seed(db);
        final good = AutoBackup.nameFor(AutoBackupKind.weekly, at, 4, 1);
        final bad = AutoBackup.nameFor(
          AutoBackupKind.beforeImport,
          at.add(const Duration(days: 1)),
          4,
        );
        store.files
          ..[good] = json
          ..[bad] = json.substring(0, 200);
      },
      backups: store,
    );
    await goTo(tester, AppRoutes.autoBackups);
    expect(find.textContaining('1 série'), findsOneWidget);

    await tester.tap(find.byKey(const Key('autoBackupsCheck')));
    await tester.pumpAndSettle();

    expect(find.text('1 sur 2 sauvegardes lisibles'), findsOneWidget);
    expect(find.textContaining('Illisible'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });
}
