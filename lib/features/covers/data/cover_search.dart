import 'package:drift/drift.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/metadata/metadata_aggregator.dart';
import 'package:dupe/core/metadata/metadata_result.dart';
import 'package:dupe/core/metadata/providers/mangadex/mangadex_covers.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/covers/data/cover_cache.dart';
import 'package:dupe/features/covers/data/cover_photos.dart';

// Searches of "Compléter les couvertures manquantes" (`MissingCoversFill`).

/// Live items with an ISBN (only they can be looked up).
Future<List<Item>> itemsWithIsbn(AppDatabase db) => (db.select(
  db.itemsTable,
)..where((t) => t.deletedAt.isNull() & t.isbn13.isNotNull())).get();

/// The item needs a cover: none, or an address that does not download
/// (Open Library guess saved at scan time). Photos taken by the user are
/// never replaced.
Future<bool> needsCover(CoverCache cache, Item item) async {
  final url = item.coverUrl;
  if (url == null || url.isEmpty) return true;
  if (CoverPhotos.isUserCover(url) || await cache.has(url)) return false;
  try {
    await cache.fetch(url);
    return false;
  } on Object {
    return true;
  }
}

/// Items worth checking: no cover, or one not on the device yet (a local
/// lookup, no network). Covers already downloaded and photos are skipped
/// at once: on a large collection, most books.
Future<List<Item>> coverCandidates(CoverCache cache, List<Item> items) async =>
    [
      for (final item in items)
        if (switch (item.coverUrl) {
          null || '' => true,
          final url => !CoverPhotos.isUserCover(url) && !await cache.has(url),
        })
          item,
    ];

/// Books searched without result recently (ISBN → day), skipped for
/// [notFoundDelay]: sources rarely get a cover within days.
const notFoundKey = 'covers_not_found';
const notFoundDelay = Duration(days: 30);

/// First cover of the sources that really downloads (kept in the cache for
/// offline use), or why none was found (for the journal). The Open Library
/// cover-by-ISBN guess comes last: it is often missing for French editions.
Future<({String? url, String why})> findCover(
  MetadataAggregator sources,
  CoverCache cache,
  Item item,
) async {
  // The BnF never has images: not queried (faster on a large collection).
  final lookup = await sources.lookupIsbn(
    item.isbn13!,
    item.type,
    except: const {MetadataSource.bnf},
  );
  final broken = item.coverUrl;
  final candidates = <String>{
    for (final r in lookup.results)
      if (r.coverUrl case final url? when url.isNotEmpty) url,
    if (lookup.merged?.coverUrl case final url? when url.isNotEmpty) url,
  };
  final tried = <String>[];
  for (final url in candidates) {
    if (url == broken) continue;
    try {
      await cache.fetch(url);
      return (url: url, why: '');
    } on Object catch (e) {
      tried.add('${Uri.tryParse(url)?.host ?? url} ${coverError(e)}');
    }
  }
  final answered = [for (final r in lookup.results) r.source.name];
  final failed = [for (final s in lookup.failed) s.name];
  return (
    url: null,
    why: [
      'réponses : ${answered.isEmpty ? 'aucune' : answered.join(', ')}',
      if (failed.isNotEmpty) 'en échec : ${failed.join(', ')}',
      if (tried.isNotEmpty) 'images : ${tried.join(', ')}',
    ].join(' ; '),
  );
}

/// The French cover of manga volume [item] on MangaDex, when it downloads.
Future<String?> mangaDexCover(
  MangaDexCovers mangaDex,
  CoverCache cache,
  Item item,
  String seriesTitle,
) async {
  final volume = item.volumeNumber;
  if (item.type != CollectionType.manga || volume == null) return null;
  final url = await mangaDex.frenchCover(seriesTitle, volume);
  if (url == null || url == item.coverUrl) return null;
  try {
    await cache.fetch(url);
    return url;
  } on Object {
    return null; // Image refused: the text search proposal still runs.
  }
}
