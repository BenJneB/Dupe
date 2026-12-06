import 'dart:convert';

import 'package:dupe/core/database/database_provider.dart';
import 'package:dupe/core/logging/app_log.dart';
import 'package:dupe/core/metadata/metadata_providers.dart';
import 'package:dupe/features/collection/data/collection_repository.dart';
import 'package:dupe/features/covers/data/cover_cache.dart';
import 'package:dupe/features/covers/data/cover_proposals.dart';
import 'package:dupe/features/covers/data/cover_search.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'missing_covers.g.dart';

/// Progress of "Compléter les couvertures manquantes".
@immutable
class CoverFillState {
  const new({
    this.running = false,
    this.done = 0,
    this.total = 0,
    this.found = 0,
  });

  final bool running;
  final int done;
  final int total;

  /// Covers found and saved so far.
  final int found;

  bool get finished => !running && total > 0 && done == total;
}

/// Looks up, one by one, a cover for every item that has none or whose
/// cover does not download.
@Riverpod(keepAlive: true)
class MissingCoversFill extends _$MissingCoversFill {
  @override
  CoverFillState build() => const CoverFillState();

  Future<void> run() async {
    if (state.running) return;
    // Running from the first await on: a second tap meanwhile is ignored.
    state = const CoverFillState(running: true);
    try {
      await _run();
    } on Object catch (e) {
      // A failed read must not leave the tile spinning (keepAlive).
      appLog.warning('covers', e);
      state = const CoverFillState();
    }
  }

  Future<void> _run() async {
    final repo = ref.read(collectionRepositoryProvider);
    final sources = ref.read(metadataAggregatorProvider);
    final cache = ref.read(coverCacheProvider);
    final mangaDex = ref.read(mangaDexCoversProvider);
    final settings = ref.read(appSettingsStoreProvider);
    final now = ref.read(clockProvider)();
    final searched = {
      for (final MapEntry(:key, :value) in (jsonDecode(
        await settings.get(notFoundKey) ?? '{}',
      ) as Map<String, dynamic>).entries)
        if (DateTime.tryParse('$value') case final day?
            when now.difference(day) < notFoundDelay)
          key: '$value',
    };
    final proposals = ref.read(coverProposalsProvider.notifier);
    final pending = {
      for (final p in ref.read(coverProposalsProvider)) p.item.id,
    };
    final items = [
      for (final item in await coverCandidates(
        cache,
        await itemsWithIsbn(ref.read(appDatabaseProvider)),
      ))
        // Searched lately for nothing, or a proposal already waiting.
        if (!searched.containsKey(item.isbn13) && !pending.contains(item.id))
          item,
    ];
    final refused = await proposals.refusedKeys();
    final seriesTitles = {
      for (final s in await repo.listSeries()) s.id: s.title,
    };
    state = CoverFillState(running: items.isNotEmpty, total: items.length);
    var found = 0;
    var proposed = 0;
    final notFound = <String>[];
    for (final (i, item) in items.indexed) {
      try {
        if (!await needsCover(cache, item)) continue;
        var (:url, :why) = await findCover(sources, cache, item);
        // A manga volume: its French cover on MangaDex (phase 32), same
        // edition, applied like an ISBN cover.
        final seriesTitle = seriesTitles[item.seriesId];
        if (url == null && mangaDex != null && seriesTitle != null) {
          url = await mangaDexCover(mangaDex, cache, item, seriesTitle);
          if (url == null) why = '$why ; MangaDex : aucune';
        }
        if (url == null) {
          // Another edition's cover, by text search: proposed, not applied
          // (phase 25).
          final proposal = await proposeCover(
            sources,
            cache,
            item,
            refused: refused,
            seriesTitle: seriesTitles[item.seriesId],
          );
          if (proposal != null) {
            proposals.add(proposal);
            proposed++;
            continue;
          }
        }
        if (url == null) {
          searched[item.isbn13!] = now.toIso8601String().substring(0, 10);
          if (notFound.length < 30) {
            notFound.add(
              '${item.title} ${item.volumeNumber ?? ''} [${item.isbn13}] $why',
            );
          }
        }
        if (url != null) {
          // Re-read: the item may have changed during the lookup.
          final fresh = await repo.getItem(item.id);
          if (fresh != null && fresh.coverUrl == item.coverUrl) {
            await repo.saveItem(fresh.copyWith(coverUrl: url));
            found++;
          }
        }
      } on Object catch (e) {
        appLog.warning('covers', e);
      } finally {
        state = CoverFillState(
          running: i + 1 < items.length,
          done: i + 1,
          total: items.length,
          found: found,
        );
      }
    }
    await settings.set(notFoundKey, jsonEncode(searched));
    final summary =
        '$found couverture(s) ajoutée(s) ou remplacée(s), '
        "$proposed proposée(s) d'une autre édition, "
        '${items.length} livres vérifiés';
    appLog.info(
      'covers',
      [
        summary,
        if (notFound.isNotEmpty) 'Sans couverture trouvée :',
        ...notFound,
      ].join('\n'),
    );
  }
}
