import 'dart:io';

import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/database/database_provider.dart';
import 'package:dupe/core/logging/app_log.dart';
import 'package:dupe/features/backup/data/backup_check.dart';
import 'package:dupe/features/backup/data/backup_store.dart';
import 'package:dupe/features/backup/data/json_backup.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auto_backups.g.dart';

enum AutoBackupKind { weekly, beforeImport, beforeRestore }

/// One automatic backup; its metadata is in its file name
/// (`<kind>_<UTC instant>_<item count>_<series count>.json`; no series count
/// before PLAN_V5 phase 40).
@immutable
class AutoBackup {
  const new(this.name, this.kind, this.at, this.items, [this.series]);

  final String name;
  final AutoBackupKind kind;
  final DateTime at;

  /// Items and series (not deleted) in the collection when it was taken.
  final int items;
  final int? series;

  static final _pattern = RegExp(
    r'^(\w+?)_(\d{8}T\d{6}Z)_(\d+)(?:_(\d+))?\.json$',
  );

  static AutoBackup? parse(String name) {
    final m = _pattern.firstMatch(name);
    if (m == null) return null;
    final kind = AutoBackupKind.values.asNameMap()[m[1]];
    final at = DateTime.tryParse(m[2]!);
    if (kind == null || at == null) return null;
    final series = m[4] == null ? null : int.parse(m[4]!);
    return AutoBackup(name, kind, at, int.parse(m[3]!), series);
  }

  static String nameFor(
    AutoBackupKind kind,
    DateTime at,
    int items, [
    int? series,
  ]) {
    final stamp = at
        .toUtc()
        .toIso8601String()
        .replaceAll(RegExp('[-:]'), '')
        .split('.')
        .first;
    return '${kind.name}_${stamp}Z_$items${series == null ? '' : '_$series'}'
        '.json';
  }
}

/// Automatic JSON backups (PLAN_V2 phase 11): weekly, and before a CSV
/// import or a restore. The last [keep] of each kind are kept.
class AutoBackups {
  new(this._db, this._store, this._now, {this.keep = 8});

  final AppDatabase _db;
  final BackupStore _store;
  final DateTime Function() _now;
  final int keep;

  static const weeklyEvery = Duration(days: 7);

  /// Newest first.
  Future<List<AutoBackup>> list() async =>
      [for (final n in await _store.names()) ?AutoBackup.parse(n)]
        ..sort((a, b) => b.at.compareTo(a.at));

  Future<String> read(AutoBackup backup) => _store.read(backup.name);

  /// Reads [backup] back without restoring it; throws
  /// `BackupFormatException` when it is damaged.
  Future<BackupSummary> check(AutoBackup backup) async =>
      summarizeBackup(await read(backup));

  /// Takes a backup now; none when the collection is empty (nothing to
  /// protect). The file is read back: a copy that differs is deleted and
  /// [BackupVerifyException] thrown, before pruning (the previous good
  /// backups are kept).
  Future<AutoBackup?> create(AutoBackupKind kind) async {
    final now = _now();
    final json = await JsonBackup(_db).export(now: now);
    final summary = summarizeBackup(json);
    if (summary.items == 0) return null;
    final backup = AutoBackup(
      AutoBackup.nameFor(kind, now, summary.items, summary.series),
      kind,
      now,
      summary.items,
      summary.series,
    );
    await _store.write(backup.name, json);
    try {
      verifyReadBack(json, await _store.read(backup.name));
    } on Object catch (e, stack) {
      appLog.error('backup', e, stack);
      await _store.delete(backup.name);
      throw e is BackupVerifyException
          ? e
          : BackupVerifyException('unreadable copy ($e)');
    }
    await _prune(kind);
    return backup;
  }

  /// The weekly backup, when the last one is older than [weeklyEvery].
  Future<AutoBackup?> weeklyIfDue() async {
    final last = (await list())
        .where((b) => b.kind == AutoBackupKind.weekly)
        .firstOrNull;
    if (last != null && _now().difference(last.at) < weeklyEvery) return null;
    return await create(AutoBackupKind.weekly);
  }

  Future<void> _prune(AutoBackupKind kind) async {
    final old = (await list()).where((b) => b.kind == kind).skip(keep);
    for (final b in old) {
      await _store.delete(b.name);
    }
  }
}

/// Overridden in tests (memory).
@Riverpod(keepAlive: true)
BackupStore backupStore(Ref ref) => DirectoryBackupStore(
  () async => Directory(
    p.join((await getApplicationSupportDirectory()).path, 'backups'),
  ),
);

@riverpod
AutoBackups autoBackups(Ref ref) => AutoBackups(
  ref.watch(appDatabaseProvider),
  ref.watch(backupStoreProvider),
  ref.watch(clockProvider),
);

@riverpod
Future<List<AutoBackup>> autoBackupList(Ref ref) =>
    ref.watch(autoBackupsProvider).list();
