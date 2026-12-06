import 'package:dupe/features/collection/data/collection_repository.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/releases/data/releases_repository.dart';

/// Moving a work to another tab: the sources cannot tell a manga from a BD
/// or a comic, the user puts it right.
extension TypeMove on CollectionRepository {
  /// Moves [series] and its volumes to tab [to]. When that tab already has
  /// a series of the same title, the volumes join it and [series] goes
  /// away. Returns the series they end in.
  Future<Series> moveSeries(
    Series series,
    CollectionType to,
    ReleasesRepository releases,
  ) => inTransaction(() async {
    final target = await findSeries(to, series.title);
    final into = target ?? series.copyWith(type: to);
    if (target == null) await saveSeries(into);
    for (final item in await listSeriesItems(series.id)) {
      await saveItem(
        item.copyWith(
          type: to,
          seriesId: into.id,
          title: item.title == series.title ? into.title : item.title,
        ),
      );
    }
    if (target != null) await deleteSeries(series.id);
    await releases.moveSeries(series.id, toId: into.id, type: to);
    return into;
  });

  /// Moves a standalone [item] (one-shot, novel) to tab [to].
  Future<void> moveItem(Item item, CollectionType to) =>
      saveItem(item.copyWith(type: to));
}
