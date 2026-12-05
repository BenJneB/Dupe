// Writes a generated collection (5 000 volumes, 400 series, PLAN_V5 phase 44)
// as a Dupe backup, to profile the app on a big collection:
//   flutter test tool/large_collection_backup_test.dart
//   flutter build apk --profile --dart-define-from-file=env.example.json
//   adb install -r build/app/outputs/flutter-apk/app-profile.apk
//   adb push build/dupe-large-collection.json /sdcard/Download/
// then Plus → Paramètres → « Restaurer une sauvegarde » → Fusionner in
// "Dupe profil" (dev.dupe.dupe.profile, installed beside the real app, with
// its own data). Never restore this file
// in the real app: it would replace the collection.
// Covers point to a non-existent host: no network noise while profiling.
import 'dart:io';

import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/backup/data/json_backup.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/helpers/large_collection.dart';

void main() {
  test('write the large collection backup', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    await seedLargeCollection(db, largeCollection());
    final json = await JsonBackup(db).export(now: DateTime.utc(2026, 12, 5));
    final file = File('build/dupe-large-collection.json');
    await file.parent.create(recursive: true);
    await file.writeAsString(json);
    // A tool: its output is for the console.
    // ignore: avoid_print
    print('Written: ${file.absolute.path}');
  });
}
