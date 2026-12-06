import 'package:dupe/core/metadata/metadata_providers.dart';
import 'package:dupe/core/metadata/providers/mangaupdates/mangaupdates_provider.dart';
import 'package:dupe/core/metadata/series_metadata.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chapter_source.g.dart';

/// Where the chapters out come from: MangaUpdates (its `latest_chapter`,
/// checked on a real record: 318 for Omniscient Reader). Never a reading
/// site.
abstract interface class ChapterSource {
  Future<List<SeriesMetadata>> search(String query);

  /// Last chapter out of the MangaUpdates series [id], or null.
  Future<String?> latestChapter(String id);
}

class MangaUpdatesChapters implements ChapterSource {
  const new(this._source);

  final MangaUpdatesProvider _source;

  @override
  Future<List<SeriesMetadata>> search(String query) =>
      _source.searchSeries(query);

  @override
  Future<String?> latestChapter(String id) => _source.latestChapter(id);
}

/// Null when MangaUpdates is turned off. Overridden in tests.
@Riverpod(keepAlive: true)
ChapterSource? chapterSource(Ref ref) =>
    switch (ref.watch(mangaUpdatesSourceProvider)) {
      final source? => MangaUpdatesChapters(source),
      null => null,
    };

/// Asks [source] the chapters out of every read linked to MangaUpdates
/// (dropped ones aside) and keeps them; returns how many were checked.
Future<int> checkLatestChapters(
  OnlineReadsRepository repo,
  ChapterSource source,
) async {
  var checked = 0;
  for (final read in await repo.getAll()) {
    final id = read.mangaUpdatesId;
    if (id == null || read.status == OnlineStatus.dropped) continue;
    final latest = await source.latestChapter(id);
    checked++;
    if (latest != null && latest != read.latestChapter) {
      await repo.save(read.copyWith(latestChapter: latest));
    }
  }
  return checked;
}
