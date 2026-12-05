import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:dupe/features/backup/data/full_archive.dart';
import 'package:dupe/features/backup/data/json_backup.dart';
import 'package:dupe/features/covers/data/cover_photos.dart';
import 'package:flutter/foundation.dart';

/// What a backup file holds (PLAN_V5 phase 40), read without restoring
/// anything: a backup is only worth something if it can be read back.
@immutable
class BackupSummary {
  const new({
    required this.exportedAt,
    required this.rows,
    required this.items,
    required this.series,
    required this.loans,
    this.photos,
    this.missingPhotos = 0,
  });

  final DateTime? exportedAt;

  /// Rows per table, deleted ones included.
  final Map<String, int> rows;

  /// Live (not deleted) items, series and loans.
  final int items;
  final int series;
  final int loans;

  /// Full archive only: photos in the zip, and photos referenced by the
  /// collection but missing from it.
  final int? photos;
  final int missingPhotos;

  BackupSummary withPhotos(int photos, int missing) => BackupSummary(
    exportedAt: exportedAt,
    rows: rows,
    items: items,
    series: series,
    loans: loans,
    photos: photos,
    missingPhotos: missing,
  );
}

/// A backup that does not read back as it was written: not kept.
class BackupVerifyException implements Exception {
  const new(this.reason);

  final String reason;

  @override
  String toString() => 'Backup verification failed: $reason';
}

/// Reads a JSON backup; throws [BackupFormatException] when it is not one
/// (truncated, damaged, other file).
BackupSummary summarizeBackup(String json) {
  final decoded = JsonBackup.decode(json);
  final rows = <String, int>{};
  int live(String table) {
    final list = decoded[table];
    if (list is! List) return 0;
    return list.where((r) => r is Map && r['deleted_at'] == null).length;
  }

  for (final MapEntry(:key, :value) in decoded.entries) {
    if (value is! List) continue;
    if (value.any((r) => r is! Map)) throw const BackupFormatException();
    rows[key] = value.length;
  }
  return BackupSummary(
    exportedAt: DateTime.tryParse('${decoded['exported_at']}')?.toLocal(),
    rows: rows,
    items: live('items'),
    series: live('series'),
    loans: live('loans'),
  );
}

/// Checks that [readBack] is exactly the backup [written], and readable.
BackupSummary verifyReadBack(String written, String readBack) {
  if (readBack != written) {
    throw BackupVerifyException(
      'read ${readBack.length} characters, wrote ${written.length}',
    );
  }
  return summarizeBackup(readBack);
}

/// Reads a full archive (zip): its backup, and the photos the collection
/// refers to that the zip lacks. Throws [BackupFormatException].
BackupSummary summarizeArchive(Uint8List zip) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(zip, verify: true);
  } on Object {
    throw const BackupFormatException();
  }
  final entry = archive.findFile(FullArchive.backupEntry);
  if (entry == null) throw const BackupFormatException();
  final String json;
  try {
    json = utf8.decode(entry.content);
  } on FormatException {
    throw const BackupFormatException();
  }
  final summary = summarizeBackup(json);
  final inZip = {
    for (final f in archive.files)
      if (f.isFile && f.name.startsWith(FullArchive.photosDir))
        f.name.substring(FullArchive.photosDir.length),
  };
  final decoded = JsonBackup.decode(json);
  // Tolerant like summarizeBackup: a mistyped table or column is no photo,
  // not a crash.
  Iterable<String> referenced(String table, String column) sync* {
    if (decoded[table] case final List<dynamic> rows) {
      for (final row in rows) {
        if (row case {'deleted_at': null}) {
          if (row[column] case final String? url) {
            if (CoverPhotos.nameOf(url) case final name?) yield name;
          }
        }
      }
    }
  }

  final wanted = {
    ...referenced('items', 'cover_url'),
    ...referenced('item_photos', 'url'),
  };
  return summary.withPhotos(inZip.length, wanted.difference(inZip).length);
}
