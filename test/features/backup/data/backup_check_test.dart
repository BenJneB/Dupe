import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:dupe/features/backup/data/auto_backups.dart';
import 'package:dupe/features/backup/data/backup_check.dart';
import 'package:dupe/features/backup/data/full_archive.dart';
import 'package:dupe/features/backup/data/json_backup.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/memory_backup_store.dart';
import '../../../helpers/test_repositories.dart';

/// A disk that loses the second half of what it is given.
class TruncatingStore extends MemoryBackupStore {
  @override
  Future<void> write(String name, String content) async =>
      files[name] = content.substring(0, content.length ~/ 2);
}

/// PLAN_V5 phase 40: backups read back.
void main() {
  late TestEnv env;

  setUp(() async {
    env = TestEnv();
    final series = env.repo
        .newSeries(CollectionType.manga)
        .copyWith(title: 'Blame');
    await env.repo.saveSeries(series);
    await env.repo.addVolumeRange(series, from: 1, to: 3);
    final gone = env.repo.newItem(CollectionType.livre).copyWith(title: 'X');
    await env.repo.saveItem(gone);
    await env.repo.deleteItem(gone.id);
  });
  tearDown(() => env.dispose());

  test('a backup is summed up: live items and series', () async {
    final json = await JsonBackup(env.db).export(now: env.now);
    final s = summarizeBackup(json);
    expect((s.items, s.series, s.loans), (3, 1, 0));
    expect(s.rows['items'], 4, reason: 'deleted rows are in the file');
    expect(s.exportedAt, env.now.toLocal());
  });

  test('a truncated or foreign file is not a backup', () async {
    final json = await JsonBackup(env.db).export(now: env.now);
    expect(
      () => summarizeBackup(json.substring(0, json.length ~/ 2)),
      throwsA(isA<BackupFormatException>()),
    );
    expect(
      () => summarizeBackup('{"hello": 1}'),
      throwsA(isA<BackupFormatException>()),
    );
    expect(
      () => verifyReadBack(json, '$json '),
      throwsA(isA<BackupVerifyException>()),
    );
  });

  test(
    'a backup that does not read back is not kept, the good ones stay',
    () async {
      final good = MemoryBackupStore();
      final backups = AutoBackups(env.db, good, () => env.now, keep: 2);
      final first = await backups.create(AutoBackupKind.weekly);
      expect(first!.series, 1);
      expect(first.name, endsWith('_3_1.json'));

      final bad = TruncatingStore()..files.addAll(good.files);
      final broken = AutoBackups(env.db, bad, () => env.now, keep: 1);
      env.now = env.now.add(const Duration(days: 8));
      await expectLater(
        broken.create(AutoBackupKind.weekly),
        throwsA(isA<BackupVerifyException>()),
      );
      // Neither the damaged copy nor a pruned good one.
      expect(bad.files.keys, [first.name]);
    },
  );

  test('older names (without series) still parse', () {
    final old = AutoBackup.parse('weekly_20261101T100000Z_12.json')!;
    expect(
      (old.kind, old.items, old.series),
      (AutoBackupKind.weekly, 12, null),
    );
    final now = AutoBackup.parse('beforeImport_20261101T100000Z_12_3.json')!;
    expect(
      (now.kind, now.items, now.series),
      (AutoBackupKind.beforeImport, 12, 3),
    );
  });

  group('full archive', () {
    Uint8List zip(Map<String, Object?> backup, List<String> photos) {
      final archive = Archive()
        ..addFile(
          ArchiveFile.bytes(
            FullArchive.backupEntry,
            utf8.encode(jsonEncode(backup)),
          ),
        );
      for (final name in photos) {
        archive.addFile(
          ArchiveFile.bytes('${FullArchive.photosDir}$name', [1, 2, 3]),
        );
      }
      return Uint8List.fromList(ZipEncoder().encode(archive));
    }

    final backup = <String, Object?>{
      'format': JsonBackup.format,
      'version': JsonBackup.version,
      'items': [
        {'id': 'a', 'cover_url': 'dupe-cover:a.jpg', 'deleted_at': null},
        {'id': 'b', 'cover_url': 'https://x/b.jpg', 'deleted_at': null},
        {'id': 'c', 'cover_url': 'dupe-cover:c.jpg', 'deleted_at': '2026'},
      ],
      'item_photos': [
        {'id': 'p', 'url': 'dupe-cover:sig.jpg', 'deleted_at': null},
      ],
    };

    test('photos referenced but missing from the zip are counted', () {
      final s = summarizeArchive(zip(backup, ['a.jpg']));
      expect((s.items, s.photos, s.missingPhotos), (2, 1, 1));
      final full = summarizeArchive(zip(backup, ['a.jpg', 'sig.jpg']));
      expect(full.missingPhotos, 0);
    });

    test('a mistyped table or column is no photo, not a crash', () {
      final odd = {
        ...backup,
        'items': [
          {'id': 'a', 'cover_url': 12, 'deleted_at': null},
        ],
        'item_photos': <String, Object?>{},
      };
      expect(summarizeArchive(zip(odd, [])).missingPhotos, 0);
    });

    test('a truncated zip is not a backup', () {
      final bytes = zip(backup, ['a.jpg', 'sig.jpg']);
      expect(
        () => summarizeArchive(
          Uint8List.sublistView(bytes, 0, bytes.length ~/ 2),
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });
  });
}
