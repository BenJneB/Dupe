import 'package:drift/drift.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/database/database_provider.dart';
import 'package:dupe/core/database/tables/online_reads_table.drift.dart';
import 'package:dupe/core/database/upsert.dart';
import 'package:dupe/features/online/domain/chapter_rules.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'online_reads_repository.g.dart';

@Riverpod(keepAlive: true)
OnlineReadsRepository onlineReadsRepository(Ref ref) => OnlineReadsRepository(
  ref.watch(appDatabaseProvider),
  now: ref.watch(clockProvider),
  newId: ref.watch(idGeneratorProvider),
);

/// Every read, last read first.
@riverpod
Stream<List<OnlineRead>> onlineReads(Ref ref) =>
    ref.watch(onlineReadsRepositoryProvider).watchAll();

@riverpod
Stream<OnlineRead?> onlineRead(Ref ref, String id) =>
    ref.watch(onlineReadsRepositoryProvider).watch(id);

/// Reads linked to the collection series [seriesId] (its sheet shows them).
@riverpod
Stream<List<OnlineRead>> onlineReadsOfSeries(Ref ref, String seriesId) =>
    ref.watch(onlineReadsRepositoryProvider).watchOfSeries(seriesId);

/// Series read online (PLAN_V6 phase 49). Same write rules as the
/// collection: updated_at bumped, pending sync, soft delete.
class OnlineReadsRepository {
  new(this._db, {required this.now, required this.newId});

  final AppDatabase _db;
  final DateTime Function() now;
  final String Function() newId;

  SimpleSelectStatement<$OnlineReadsTableTable, OnlineRead> _alive() =>
      _db.select(_db.onlineReadsTable)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm(
            expression: t.readAt,
            mode: OrderingMode.desc,
            nulls: NullsOrder.last,
          ),
          (t) => OrderingTerm.desc(t.updatedAt),
        ]);

  Stream<List<OnlineRead>> watchAll() => _alive().watch();

  Future<List<OnlineRead>> getAll() => _alive().get();

  Stream<OnlineRead?> watch(String id) => (_db.select(
    _db.onlineReadsTable,
  )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).watchSingleOrNull();

  Future<OnlineRead?> get(String id) => (_db.select(
    _db.onlineReadsTable,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<OnlineRead>> watchOfSeries(String seriesId) =>
      (_alive()..where((t) => t.seriesId.equals(seriesId))).watch();

  /// A read not saved yet.
  OnlineRead newRead({String title = '', OnlineKind kind = OnlineKind.manga}) {
    final at = now();
    return OnlineRead(
      id: newId(),
      createdAt: at,
      updatedAt: at,
      title: title,
      kind: kind,
    );
  }

  /// Creates or updates [read]; returns what was written. Never revives a
  /// read deleted meanwhile (`upsertKeepingDeletion`).
  Future<OnlineRead> save(OnlineRead read) async {
    final saved = read.copyWith(updatedAt: now(), syncPending: true);
    await _db.upsertKeepingDeletion(_db.onlineReadsTable, saved.toInsertable());
    return saved;
  }

  /// [chapter] read now, at [url] (kept when null); [pattern] learnt when
  /// the read has none yet. A paused or dropped read is read again.
  Future<OnlineRead> advance(
    OnlineRead read, {
    required String? chapter,
    Uri? url,
    String? pattern,
  }) => save(
    read.copyWith(
      lastChapter: chapter ?? read.lastChapter,
      readAt: now(),
      lastUrl: url?.toString() ?? read.lastUrl,
      urlPattern: pattern ?? read.urlPattern,
      status: switch (read.status) {
        OnlineStatus.paused || OnlineStatus.dropped => OnlineStatus.reading,
        final s => s,
      },
    ),
  );

  /// "+1 chapitre".
  Future<OnlineRead> plusOne(OnlineRead read) =>
      advance(read, chapter: nextChapter(read.lastChapter));

  Future<void> delete(OnlineRead read) {
    final at = now();
    return _mark(read.id, deletedAt: at, at: at);
  }

  /// Undoes [delete].
  Future<void> restore(OnlineRead read) =>
      _mark(read.id, deletedAt: null, at: now());

  Future<void> _mark(
    String id, {
    required DateTime? deletedAt,
    required DateTime at,
  }) => (_db.update(_db.onlineReadsTable)..where((t) => t.id.equals(id))).write(
    OnlineReadsTableCompanion(
      deletedAt: Value(deletedAt),
      updatedAt: Value(at),
      syncPending: const Value(true),
    ),
  );
}
