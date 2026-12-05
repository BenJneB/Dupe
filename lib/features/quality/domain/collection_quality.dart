import 'package:dupe/core/metadata/metadata_merge.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/item_checks.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/collection/domain/series_matching.dart';
import 'package:dupe/features/quality/domain/duplicates.dart';

/// Gaps of the collection shown in "Qualité de la collection" (phase 22).
enum QualityIssue {
  /// Owned book without ISBN: not recognised by a store scan.
  noIsbn,
  noCover,

  /// Volume filed in a series but without number: not in the grid order.
  noVolumeNumber,

  /// Standalone book that looks like a volume ("Tome 3", or a series title).
  looksLikeVolume,
  seriesWithoutTotal,

  /// The same book entered twice (PLAN_V5 phase 41): counted in groups.
  probableDuplicate,
}

/// Counts and lists of [QualityIssue] for the live collection.
class CollectionQuality {
  const new({
    required this.items,
    required this.series,
    this.duplicates = const [],
  });

  /// Items per issue (but [QualityIssue.seriesWithoutTotal] and
  /// [QualityIssue.probableDuplicate]).
  final Map<QualityIssue, List<Item>> items;
  final List<Series> series;
  final List<DuplicateGroup> duplicates;

  int count(QualityIssue issue) => switch (issue) {
    QualityIssue.seriesWithoutTotal => series.length,
    QualityIssue.probableDuplicate => duplicates.length,
    _ => items[issue]?.length ?? 0,
  };
}

bool _blank(String? v) => v == null || v.trim().isEmpty;

/// Gaps among the live [items] and [allSeries] (deleted rows excluded);
/// duplicate groups in [ignoredDuplicates] are wanted copies.
CollectionQuality computeQuality(
  List<Item> items,
  List<Series> allSeries, {
  Set<String> ignoredDuplicates = const {},
}) {
  final seriesTitles = {
    for (final s in allSeries) (s.type, normalizeTitle(s.title)),
  };
  final byIssue = {
    for (final issue in QualityIssue.values)
      if (issue != QualityIssue.seriesWithoutTotal &&
          issue != QualityIssue.probableDuplicate)
        issue: <Item>[],
  };
  for (final item in items) {
    if (item.lacksIsbn) {
      byIssue[QualityIssue.noIsbn]!.add(item);
    }
    if (_blank(item.coverUrl)) byIssue[QualityIssue.noCover]!.add(item);
    if (item.seriesId != null && _blank(item.volumeNumber)) {
      byIssue[QualityIssue.noVolumeNumber]!.add(item);
    }
    if (item.seriesId == null &&
        (titleHasVolume(item.title) ||
            seriesTitles.contains((item.type, normalizeTitle(item.title))))) {
      byIssue[QualityIssue.looksLikeVolume]!.add(item);
    }
  }
  return CollectionQuality(
    items: byIssue,
    series: [
      for (final s in allSeries)
        if (s.totalVolumes == null) s,
    ],
    duplicates: findDuplicates(items, ignored: ignoredDuplicates),
  );
}
