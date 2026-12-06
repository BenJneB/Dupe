import 'package:drift/drift.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/database/database_provider.dart';
import 'package:dupe/core/database/tables/items_table.drift.dart';
import 'package:dupe/core/database/tables/series_table.drift.dart';
import 'package:dupe/core/database/upsert.dart';
import 'package:dupe/features/collection/data/collection_reads.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/enums.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/collection/domain/volume_number.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'collection_repository.g.dart';

@Riverpod(keepAlive: true)
CollectionRepository collectionRepository(Ref ref) => CollectionRepository(
  ref.watch(appDatabaseProvider),
  now: ref.watch(clockProvider),
  newId: ref.watch(idGeneratorProvider),
);

/// Local CRUD for series and items. Every write bumps `updated_at` and marks
/// the row as pending sync; deletions are soft (`deleted_at`).
class CollectionRepository with CollectionReads {
  new(this.database, {required this._now, required this._newId});

  @override
  final AppDatabase database;

  final DateTime Function() _now;
  final String Function() _newId;

  // ---- Drafts -------------------------------------------------------------

  Series newSeries(CollectionType type) {
    final now = _now();
    return Series(
      id: _newId(),
      createdAt: now,
      updatedAt: now,
      type: type,
      title: '',
    );
  }

  Item newItem(CollectionType type, {Series? series, String? volumeNumber}) {
    final now = _now();
    return Item(
      id: _newId(),
      createdAt: now,
      updatedAt: now,
      type: series?.type ?? type,
      seriesId: series?.id,
      title: series?.title ?? '',
      volumeNumber: volumeNumber,
      authors: series?.authors ?? const [],
      publisher: series?.publisher,
    );
  }

  // ---- Writes -------------------------------------------------------------

  /// Runs several writes in one transaction: all or nothing, and the open
  /// lists (collection, stats, sync) are refreshed once instead of per row.
  Future<T> inTransaction<T>(Future<T> Function() writes) =>
      database.transaction(writes);

  /// Saves [series]; a new title also goes to the volumes that had the old
  /// one (copied from the series when they were created).
  Future<void> saveSeries(Series series) => database.transaction(() async {
    final now = _now();
    final before = await getSeries(series.id);
    await database.upsertKeepingDeletion(
      database.seriesTable,
      series.copyWith(updatedAt: now, syncPending: true).toInsertable(),
    );
    if (before == null || before.title == series.title) return;
    await (database.update(database.itemsTable)..where(
          (t) =>
              t.seriesId.equals(series.id) &
              t.title.equals(before.title) &
              t.deletedAt.isNull(),
        ))
        .write(_itemChange(now).copyWith(title: Value(series.title)));
  });

  Future<void> saveItem(Item item) => database.upsertKeepingDeletion(
    database.itemsTable,
    item.copyWith(updatedAt: _now(), syncPending: true).toInsertable(),
  );

  /// Creates owned/wished volumes [from]..[to] of [series], skipping numbers
  /// that already exist. Returns the number of created items.
  Future<int> addVolumeRange(
    Series series, {
    required int from,
    required int to,
    Ownership ownership = Ownership.possede,
  }) => database.transaction(() async {
    final existing = await activeItemsOfSeries(series.id).get();
    final taken = {
      for (final i in existing) ?VolumeNumber.asInt(i.volumeNumber),
    };
    var created = 0;
    for (var n = from; n <= to; n++) {
      if (taken.contains(n)) continue;
      await saveItem(
        newItem(
          series.type,
          series: series,
          volumeNumber: '$n',
        ).copyWith(ownership: ownership),
      );
      created++;
    }
    return created;
  });

  /// Soft-deletes a series and all its items.
  Future<void> deleteSeries(String id) => database.transaction(() async {
    final now = _now();
    await (database.update(
      database.seriesTable,
    )..where((t) => t.id.equals(id))).write(_seriesChange(now, deletedAt: now));
    await (database.update(database.itemsTable)
          ..where((t) => t.seriesId.equals(id) & t.deletedAt.isNull()))
        .write(_itemChange(now, deletedAt: Value(now)));
  });

  Future<void> deleteItem(String id) {
    final now = _now();
    return _markItem(id, deletedAt: now, now: now);
  }

  /// Undoes [deleteSeries]: the series and the items deleted with it.
  Future<void> restoreSeries(String id) => database.transaction(() async {
    final series = await (database.select(
      database.seriesTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    final deletedAt = series?.deletedAt;
    if (deletedAt == null) return;
    final now = _now();
    await (database.update(database.seriesTable)..where((t) => t.id.equals(id)))
        .write(_seriesChange(now, deletedAt: null));
    final items = await (database.select(
      database.itemsTable,
    )..where((t) => t.seriesId.equals(id) & t.deletedAt.isNotNull())).get();
    for (final i in items.where(
      (i) => i.deletedAt!.isAtSameMomentAs(deletedAt),
    )) {
      await _markItem(i.id, deletedAt: null, now: now);
    }
  });

  /// Undoes [deleteItem].
  Future<void> restoreItem(String id) =>
      _markItem(id, deletedAt: null, now: _now());

  Future<void> _markItem(
    String id, {
    required DateTime? deletedAt,
    required DateTime now,
  }) => (database.update(database.itemsTable)..where((t) => t.id.equals(id)))
      .write(_itemChange(now, deletedAt: Value(deletedAt)));

  /// A synced write at [now], with [deletedAt] when given.
  static ItemsTableCompanion _itemChange(
    DateTime now, {
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ItemsTableCompanion(
    updatedAt: Value(now),
    syncPending: const Value(true),
    deletedAt: deletedAt,
  );

  static SeriesTableCompanion _seriesChange(
    DateTime now, {
    required DateTime? deletedAt,
  }) => SeriesTableCompanion(
    deletedAt: Value(deletedAt),
    updatedAt: Value(now),
    syncPending: const Value(true),
  );
}
