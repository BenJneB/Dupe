// Load test (PLAN_V5 phase 44): the computations over the whole collection
// on 5 000 items and 400 series. The limits are generous: they catch a
// regression of an order of magnitude (a quadratic loop), not a few ms.
// Run alone to read the timings:
//   flutter test test/features/collection/large_collection_test.dart -r expanded
import 'dart:async';
import 'dart:math' as math;

import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/database/tables/items_table.drift.dart';
import 'package:dupe/features/collection/data/collection_entries_query.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/next_read.dart';
import 'package:dupe/features/collection/domain/volume_grid.dart';
import 'package:dupe/features/quality/domain/collection_quality.dart';
import 'package:dupe/features/stats/domain/collection_stats.dart';
import 'package:dupe/features/stats/domain/reading_stats.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/large_collection.dart';

/// Best time of [runs] runs of [body], after one warm-up run (JIT).
Future<Duration> measure(
  String label,
  FutureOr<void> Function() body, {
  int runs = 5,
}) async {
  await body();
  var best = const Duration(days: 1);
  for (var r = 0; r < runs; r++) {
    final watch = Stopwatch()..start();
    await body();
    watch.stop();
    if (watch.elapsed < best) best = watch.elapsed;
  }
  // Printed on purpose: the phase report quotes these timings.
  // ignore: avoid_print
  print('$label: ${best.inMicroseconds / 1000} ms');
  return best;
}

Matcher under(int ms) => lessThan(Duration(milliseconds: ms));

void main() {
  final c = largeCollection();
  final now = DateTime.utc(2026, 12, 5);

  test('the generated collection has the expected size', () {
    expect(c.series, hasLength(400));
    expect(c.items, hasLength(5300));
    final bySeries = <String, int>{};
    for (final i in c.items) {
      if (i.seriesId case final id?) bySeries[id] = (bySeries[id] ?? 0) + 1;
    }
    expect(bySeries.values.reduce(math.max), greaterThan(100));
  });

  test('tab entries, quality, statistics and next read stay fast', () async {
    final entries = await measure('tab entries (all tabs, Dart only)', () {
      for (final type in CollectionType.values) {
        collectionEntries(c.series, c.items, type);
      }
    });
    final quality = await measure(
      'quality',
      () => computeQuality(c.items, c.series),
    );
    final stats = await measure('statistics', () {
      computeCollectionStats(c.items, c.series, now: now);
      computeReadingStats(c.items, c.series, now: now);
    });
    final next = await measure('next read', () => nextReadCandidates(c.items));
    final biggest = c.items.where((i) => i.seriesId == 'series-0').toList();
    final grid = await measure(
      'grid of the biggest series (${biggest.length} items)',
      () => VolumeGrid.compute(
        items: biggest,
        totalVolumes: null,
        followed: true,
      ),
    );
    expect(entries, under(250));
    expect(quality, under(250));
    expect(stats, under(250));
    expect(next, under(250));
    expect(grid, under(20));
  });

  group('on the database', () {
    late AppDatabase db;
    setUp(() async {
      db = AppDatabase.memory();
      await seedLargeCollection(db, c);
    });
    tearDown(() => db.close());

    test('a tab is read and computed fast, again after a write', () async {
      final first = await measure(
        'manga tab (query + counts)',
        () => watchCollectionEntries(db, CollectionType.manga).first,
      );
      expect(first, under(1000));

      // After a write the tab is recomputed from scratch: time from the
      // write to the new entries.
      final updates = StreamIterator(
        watchCollectionEntries(db, CollectionType.manga),
      );
      await updates.moveNext();
      var n = 0;
      final again = await measure('manga tab after a write', () async {
        final volume = c.items.first.copyWith(notes: 'note ${n++}');
        await db.update(db.itemsTable).replace(volume.toInsertable());
        await updates.moveNext();
      });
      expect(updates.current, isNotEmpty);
      await updates.cancel();
      expect(again, under(1000));
    });
  });
}
