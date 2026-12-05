import 'package:dupe/core/metadata/series_lookup.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/collection/domain/volume_count.dart';
import 'package:dupe/features/collection/domain/volume_number.dart';

/// Looks the total number of volumes of [series] up (AniList / MangaUpdates
/// for manga, Comic Vine for comics). Null when the type has no source,
/// nothing matches, or the known total is already the same. A total below
/// the highest numbered volume of [items] (the series' books) is not that
/// edition's: ignored. Source errors are thrown (`SeriesLookupException`).
Future<VolumeCountProposal?> checkVolumeCount(
  SeriesLookup lookup,
  Series series, {
  Iterable<Item> items = const [],
}) async {
  if (lookup.providerFor(series.type) == null) return null;
  final highest = items
      .map((i) => VolumeNumber.asInt(i.volumeNumber) ?? 0)
      .fold(0, (a, b) => a > b ? a : b);
  final match = matchSeriesTotal(
    series,
    await lookup.search(series.title, series.type),
    atLeast: highest,
  );
  if (match == null || match.totalVolumes == series.totalVolumes) return null;
  return VolumeCountProposal(series: series, match: match);
}
