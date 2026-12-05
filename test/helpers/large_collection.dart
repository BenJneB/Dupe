import 'dart:math' as math;

import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/database/tables/items_table.drift.dart';
import 'package:dupe/core/database/tables/series_table.drift.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/enums.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';

/// A generated collection (PLAN_V5 phase 44): never the user's data.
typedef LargeCollection = ({List<Series> series, List<Item> items});

/// A big, varied, deterministic collection: [seriesCount] series sharing
/// [volumeCount] items (a few long ones, many short ones, copies, wishes,
/// every reading status), plus [standaloneCount] books without series.
LargeCollection largeCollection({
  int seriesCount = 400,
  int volumeCount = 5000,
  int standaloneCount = 300,
  bool covers = true,
  int seed = 44,
}) {
  final random = math.Random(seed);
  final start = DateTime.utc(2024);
  DateTime at(int i) => start.add(Duration(hours: i * 3));
  const types = [
    CollectionType.manga,
    CollectionType.manga,
    CollectionType.manga,
    CollectionType.bd,
    CollectionType.bd,
    CollectionType.comic,
    CollectionType.livre,
  ];
  const publishers = ['Glénat', 'Kana', 'Dargaud', 'Urban', 'Pika', 'Folio'];
  const authors = ['A. Martin', 'B. Durand', 'C. Petit', 'D. Leroy', 'E. Roux'];
  var isbn = 9782000000000;
  var n = 0;

  ReadingStatus reading() => switch (random.nextInt(10)) {
    < 5 => ReadingStatus.lu,
    < 8 => ReadingStatus.nonLu,
    8 => ReadingStatus.enCours,
    _ => ReadingStatus.abandonne,
  };
  Item book(CollectionType type, String title, {Series? series, int? vol}) {
    final i = n++;
    final wished = random.nextInt(10) == 0;
    return Item(
      id: 'item-$i',
      createdAt: at(i),
      updatedAt: at(i),
      type: type,
      title: title,
      seriesId: series?.id,
      volumeNumber: vol == null ? null : '$vol',
      isbn13: random.nextInt(10) == 0 ? null : '${isbn++}',
      authors: [authors[random.nextInt(authors.length)]],
      publisher: series?.publisher ?? publishers[i % publishers.length],
      coverUrl: covers && random.nextInt(5) > 0
          ? 'https://covers.invalid/$i.jpg'
          : null,
      ownership: wished ? Ownership.envie : Ownership.possede,
      readingStatus: wished ? ReadingStatus.nonLu : reading(),
      purchasePrice: !wished && random.nextBool() ? 6.9 + i % 10 : null,
      purchaseDate: wished ? null : at(i),
      coverPrice: random.nextBool() ? 7.5 : null,
      isSigned: random.nextInt(50) == 0,
    );
  }

  final series = <Series>[
    for (var s = 0; s < seriesCount; s++)
      Series(
        id: 'series-$s',
        createdAt: at(s),
        updatedAt: at(s),
        type: types[s % types.length],
        // The biggest one, first in its tab (before the "Livre …").
        title: s == 0 ? 'Grande série' : 'Série $s',
        publisher: publishers[s % publishers.length],
        authors: [authors[s % authors.length]],
        totalVolumes: s % 3 == 0 ? null : 5 + s % 40,
        statusPublication: s.isEven
            ? PublicationStatus.enCours
            : PublicationStatus.terminee,
      ),
  ];
  // Long-tailed sizes: the first series are long (the first one ~170
  // items), the others short; scaled to [volumeCount].
  final weights = [for (var s = 0; s < seriesCount; s++) 1 / (1 + s / 8)];
  final sum = weights.fold<double>(0, (a, b) => a + b);
  final items = <Item>[];
  for (final (s, serie) in series.indexed) {
    final size = math.max(1, (weights[s] / sum * volumeCount).round());
    for (var v = 1; v <= size && items.length < volumeCount; v++) {
      // One volume in 15 has a second copy (another edition).
      final copies = random.nextInt(15) == 0 ? 2 : 1;
      for (var c = 0; c < copies; c++) {
        items.add(book(serie.type, serie.title, series: serie, vol: v));
      }
    }
  }
  for (var b = 0; b < standaloneCount; b++) {
    items.add(book(types[b % types.length], 'Livre $b'));
  }
  return (series: series, items: items);
}

/// Writes [collection] to [db] in one batch, as already synced rows.
Future<void> seedLargeCollection(AppDatabase db, LargeCollection collection) =>
    db.batch((b) {
      b
        ..insertAll(db.seriesTable, [
          for (final s in collection.series)
            s.copyWith(syncPending: false).toInsertable(),
        ])
        ..insertAll(db.itemsTable, [
          for (final i in collection.items)
            i.copyWith(syncPending: false).toInsertable(),
        ]);
    });
