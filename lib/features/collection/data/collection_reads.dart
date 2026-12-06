import 'package:drift/drift.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/database/tables/items_table.drift.dart';
import 'package:dupe/core/database/tables/series_table.drift.dart';
import 'package:dupe/features/collection/data/collection_entries_query.dart';
import 'package:dupe/features/collection/domain/collection_entry.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/collection/domain/series_matching.dart';
import 'package:dupe/features/collection/domain/volume_number.dart';
import 'package:flutter/foundation.dart' show protected;

/// Reads of `CollectionRepository` (non-deleted rows only, unless said).
mixin CollectionReads {
  @protected
  AppDatabase get database;

  Future<Series?> getSeries(String id) => _activeSeries(id).getSingleOrNull();

  /// Whether series [id] exists locally but was deleted.
  Future<bool> isSeriesDeleted(String id) async =>
      await (database.select(database.seriesTable)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNotNull()))
          .getSingleOrNull() !=
      null;

  /// All non-deleted series (optionally of one [type]).
  Future<List<Series>> listSeries({CollectionType? type}) =>
      (database.select(database.seriesTable)..where(
            (t) =>
                t.deletedAt.isNull() &
                (type == null
                    ? const Constant(true)
                    : t.type.equalsValue(type)),
          ))
          .get();

  /// The series of [type] titled [title], by normalized title ("Blue lock"
  /// is "Blue Lock", "Batman (DC Renaissance)" is "Batman"): the rule of the
  /// scan, for the CSV import, the catalog and the suggestions.
  Future<Series?> findSeries(CollectionType type, String title) async {
    final wanted = normalizeTitle(title);
    return (await listSeries(type: type))
        .where((s) => normalizeTitle(s.title) == wanted)
        .firstOrNull;
  }

  /// Non-deleted standalone item (no series) of [type] with this [title].
  Future<Item?> findStandaloneItem(CollectionType type, String title) =>
      (database.select(database.itemsTable)
            ..where(
              (t) =>
                  t.type.equalsValue(type) &
                  t.title.equals(title) &
                  t.seriesId.isNull() &
                  t.deletedAt.isNull(),
            )
            ..limit(1))
          .getSingleOrNull();

  /// Every non-deleted item (owned and wished), every type.
  Future<List<Item>> listItems() => (database.select(
    database.itemsTable,
  )..where((t) => t.deletedAt.isNull())).get();

  /// Non-deleted standalone items (no series), every type.
  Future<List<Item>> listStandaloneItems() => (database.select(
    database.itemsTable,
  )..where((t) => t.seriesId.isNull() & t.deletedAt.isNull())).get();

  /// First non-deleted item with this ISBN-13 (any ownership).
  Future<Item?> findItemByIsbn(String isbn13) =>
      (database.select(database.itemsTable)
            ..where((t) => t.isbn13.equals(isbn13) & t.deletedAt.isNull())
            ..limit(1))
          .getSingleOrNull();

  Future<Item?> getItem(String id) => _activeItem(id).getSingleOrNull();

  Stream<Series?> watchSeries(String id) =>
      _activeSeries(id).watchSingleOrNull();

  Stream<Item?> watchItem(String id) => _activeItem(id).watchSingleOrNull();

  Future<List<Item>> listSeriesItems(String seriesId) =>
      activeItemsOfSeries(seriesId).get();

  Stream<List<Item>> watchSeriesItems(String seriesId) =>
      activeItemsOfSeries(seriesId).watch().map(
        (items) => items
          ..sort(
            (a, b) => VolumeNumber.compare(a.volumeNumber, b.volumeNumber),
          ),
      );

  SimpleSelectStatement<$SeriesTableTable, Series> _activeSeries(String id) =>
      database.select(database.seriesTable)
        ..where((t) => t.id.equals(id) & t.deletedAt.isNull());

  SimpleSelectStatement<$ItemsTableTable, Item> _activeItem(String id) =>
      database.select(database.itemsTable)
        ..where((t) => t.id.equals(id) & t.deletedAt.isNull());

  /// Non-deleted items of series [seriesId], unsorted.
  @protected
  SimpleSelectStatement<$ItemsTableTable, Item> activeItemsOfSeries(
    String seriesId,
  ) =>
      database.select(database.itemsTable)
        ..where((t) => t.seriesId.equals(seriesId) & t.deletedAt.isNull());

  /// Series of [type] with their counts, plus standalone items.
  Stream<List<CollectionEntry>> watchEntries(CollectionType type) =>
      watchCollectionEntries(database, type);
}
