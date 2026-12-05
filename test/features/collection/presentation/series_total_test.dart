import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/metadata/series_lookup.dart';
import 'package:dupe/core/metadata/series_metadata.dart';
import 'package:dupe/features/collection/data/volume_count_check.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/collection/domain/volume_count.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/scan_helpers.dart';
import '../../../helpers/screen_helpers.dart';

/// AniList answering "One Piece" with 107 volumes (Japanese edition).
class FakeAniList implements SeriesMetadataProvider {
  int calls = 0;

  @override
  SeriesSource get seriesSource => SeriesSource.anilist;

  @override
  Future<List<SeriesMetadata>> searchSeries(String query) async {
    calls++;
    return const [
      SeriesMetadata(
        source: SeriesSource.anilist,
        sourceId: '1',
        title: 'One Piece Film',
        totalVolumes: 1,
      ),
      SeriesMetadata(
        source: SeriesSource.anilist,
        sourceId: '30013',
        title: 'ONE PIECE',
        totalVolumes: 107,
      ),
    ];
  }
}

late Series onePiece;
late Series kaamelott;

Future<void> seedSeries(AppDatabase db) async {
  final repo = repoOf(db);
  onePiece = repo.newSeries(CollectionType.manga).copyWith(title: 'One Piece');
  kaamelott = repo.newSeries(CollectionType.bd).copyWith(title: 'Kaamelott');
  await repo.saveSeries(onePiece);
  await repo.saveSeries(kaamelott);
}

Series series(String title, {String? original}) => Series(
  id: 's',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  type: CollectionType.manga,
  title: title,
  originalTitle: original,
);

SeriesMetadata result(String title, int? total) => SeriesMetadata(
  source: SeriesSource.anilist,
  sourceId: title,
  title: title,
  totalVolumes: total,
);

void main() {
  test('only an exact title with a total is proposed', () {
    final results = [result('One Piece Film', 1), result('One Piece', 107)];
    expect(matchSeriesTotal(series('One piece'), results)?.totalVolumes, 107);
    expect(matchSeriesTotal(series('Naruto'), results), isNull);
    expect(
      matchSeriesTotal(series('One Piece'), [result('One Piece', null)]),
      isNull,
    );
  });

  // Recette U-07 (2026-12-05): Everdark proposed with 6 volumes, 7 owned.
  test('a total below a volume already in the series is not proposed', () {
    final results = [result('One Piece', 107)];
    expect(
      matchSeriesTotal(series('One Piece'), results, atLeast: 107),
      isNotNull,
    );
    expect(
      matchSeriesTotal(series('One Piece'), results, atLeast: 108),
      isNull,
    );
  });

  test('checkVolumeCount skips a total below the highest volume', () async {
    final lookup = SeriesLookup(anilist: FakeAniList());
    Item volume(String number) => Item(
      id: number,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      type: CollectionType.manga,
      title: 'One Piece',
      volumeNumber: number,
    );
    final onePiece = series('One Piece');
    expect(
      (await checkVolumeCount(lookup, onePiece, items: [volume('107')]))?.total,
      107,
    );
    expect(
      await checkVolumeCount(
        lookup,
        onePiece,
        items: [volume('2'), volume('108'), volume('HS 200')],
      ),
      isNull,
    );
  });

  testWidgets('series menu: check the total, confirm, missing volumes shown', (
    tester,
  ) async {
    final anilist = FakeAniList();
    final db = await pumpApp(
      tester,
      seed: seedSeries,
      seriesLookup: SeriesLookup(anilist: anilist),
    );
    await goTo(tester, AppRoutes.series(CollectionType.manga, onePiece.id));

    await tester.tap(find.byKey(const Key('seriesMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkTotalAction')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'AniList : « ONE PIECE », 107 tomes (nombre de l’édition japonaise)',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('saveSeriesTotal')));
    await tester.pumpAndSettle();

    final saved = await tester.runAsync(
      () => (db.select(
        db.seriesTable,
      )..where((t) => t.id.equals(onePiece.id))).getSingle(),
    );
    expect(saved!.totalVolumes, 107);
    expect(find.text('One Piece : 107 tomes'), findsOneWidget);
  });

  testWidgets('BD (no source): the total is typed by hand', (tester) async {
    final db = await pumpApp(
      tester,
      seed: seedSeries,
      seriesLookup: SeriesLookup(anilist: FakeAniList()),
    );
    await goTo(tester, AppRoutes.series(CollectionType.bd, kaamelott.id));
    await tester.tap(find.byKey(const Key('seriesMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkTotalAction')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Aucune source ne donne le nombre de tomes des BD et des livres : '
        'saisis-le.',
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('seriesTotalField')), '10');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveSeriesTotal')));
    await tester.pumpAndSettle();

    final saved = await tester.runAsync(
      () => (db.select(
        db.seriesTable,
      )..where((t) => t.id.equals(kaamelott.id))).getSingle(),
    );
    expect(saved!.totalVolumes, 10);
  });

  testWidgets('manga unknown to AniList: asked by hand, with the reason', (
    tester,
  ) async {
    final anilist = FakeAniList();
    await pumpApp(
      tester,
      seed: (db) async {
        final repo = repoOf(db);
        onePiece = repo
            .newSeries(CollectionType.manga)
            .copyWith(title: 'Free Quest');
        await repo.saveSeries(onePiece);
      },
      seriesLookup: SeriesLookup(anilist: anilist),
    );
    await goTo(tester, AppRoutes.series(CollectionType.manga, onePiece.id));
    await tester.tap(find.byKey(const Key('seriesMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkTotalAction')));
    await tester.pumpAndSettle();

    expect(anilist.calls, 1);
    expect(
      find.text(
        'Aucun nombre de tomes trouvé en ligne pour « Free Quest » : '
        'saisis-le.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('seriesTotalField')), findsOneWidget);
  });

  testWidgets('first volume: the total is asked, prefilled by AniList', (
    tester,
  ) async {
    final db = await pumpApp(
      tester,
      seed: seedSeries,
      seriesLookup: SeriesLookup(anilist: FakeAniList()),
    );
    await goTo(
      tester,
      AppRoutes.newItem(
        CollectionType.manga,
        seriesId: onePiece.id,
        volume: '1',
      ),
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Combien de tomes compte la série ?'), findsOneWidget);
    expect(find.widgetWithText(TextField, '107'), findsOneWidget);
    await tester.tap(find.byKey(const Key('saveSeriesTotal')));
    await tester.pumpAndSettle();

    final saved = await tester.runAsync(
      () => (db.select(
        db.seriesTable,
      )..where((t) => t.id.equals(onePiece.id))).getSingle(),
    );
    expect(saved!.totalVolumes, 107);
  });

  testWidgets('"Plus tard" keeps the total unknown', (tester) async {
    final db = await pumpApp(tester, seed: seedSeries);
    await goTo(
      tester,
      AppRoutes.newItem(CollectionType.bd, seriesId: kaamelott.id, volume: '1'),
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    // No source for BD: asked without suggestion.
    final field = tester.widget<TextField>(
      find.byKey(const Key('seriesTotalField')),
    );
    expect(field.controller!.text, isEmpty);
    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();

    final saved = await tester.runAsync(
      () => (db.select(
        db.seriesTable,
      )..where((t) => t.id.equals(kaamelott.id))).getSingle(),
    );
    expect(saved!.totalVolumes, isNull);
    expect(find.text('Combien de tomes compte la série ?'), findsNothing);
  });

  testWidgets('quality: checked in the tile, approved in the proposals', (
    tester,
  ) async {
    final db = await pumpApp(
      tester,
      seed: (db) async {
        await seedSeries(db);
        final repo = repoOf(db);
        await repo.saveSeries(
          repo.newSeries(CollectionType.manga).copyWith(title: 'Inconnue'),
        );
        await repo.saveSeries(
          repo
              .newSeries(CollectionType.manga)
              .copyWith(title: 'one piece', totalVolumes: 3),
        );
        // Already has volume 108: AniList's 107 is another edition.
        final beyond = repo
            .newSeries(CollectionType.manga)
            .copyWith(title: 'ONE PIECE');
        await repo.saveSeries(beyond);
        await repo.saveItem(
          repo.newItem(
            CollectionType.manga,
            series: beyond,
            volumeNumber: '108',
          ),
        );
      },
      seriesLookup: SeriesLookup(anilist: FakeAniList()),
    );
    await goTo(tester, AppRoutes.quality);
    expect(find.byKey(const Key('qualityVolumeCountProposals')), findsNothing);
    // Runs in place, like the other automatic actions (no page).
    await tapTile(tester, 'volumeCountsTile');
    await tester.pumpAndSettle();

    // 3 manga series without total (Kaamelott is a BD: no source; the
    // series with a total is not checked); only One Piece matches.
    expect(
      find.text('3 séries vérifiées · 1 nombre(s) de tomes trouvé(s)'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('qualityVolumeCountProposals')),
      -200,
    );
    await tester.tap(find.byKey(const Key('qualityVolumeCountProposals')));
    await tester.pumpAndSettle();
    expect(find.text('One Piece : 107 tomes'), findsOneWidget);
    await tester.tap(find.byKey(const Key('volumeCountsApply')));
    await tester.pumpAndSettle();

    expect(find.text('1 série mise à jour'), findsOneWidget);
    // Back in Quality: nothing left to approve.
    expect(find.byKey(const Key('qualityVolumeCountProposals')), findsNothing);
    final totals = await tester.runAsync(
      () => db.select(db.seriesTable).map((s) => s.totalVolumes).get(),
    );
    expect(totals, unorderedEquals([107, null, null, 3, null]));
  });
}
