import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_sources.dart';
import '../../helpers/scan_helpers.dart';
import '../../helpers/screen_helpers.dart';

// Missing ISBNs shown on the series and the item sheet.

late Series kaamelott;
late List<Item> volumes;
late Item duneBook;

/// Kaamelott 1-3 owned without ISBN, and Dune with one.
Future<void> seedGaps(AppDatabase db) async {
  final repo = repoOf(db);
  kaamelott = repo.newSeries(CollectionType.bd).copyWith(title: 'Kaamelott');
  await repo.saveSeries(kaamelott);
  volumes = [
    for (final n in ['1', '2', '3'])
      repo
          .newItem(CollectionType.bd, series: kaamelott, volumeNumber: n)
          .copyWith(title: 'Kaamelott'),
  ];
  for (final v in volumes) {
    await repo.saveItem(v);
  }
  duneBook = repo
      .newItem(CollectionType.livre)
      .copyWith(title: 'Dune', isbn13: duneIsbn);
  await repo.saveItem(duneBook);
}

void main() {
  testWidgets('item sheet: "ISBN manquant" opens the scan for that book', (
    tester,
  ) async {
    await pumpApp(tester, size: desktopSize, seed: seedGaps);
    await goTo(tester, AppRoutes.item(CollectionType.bd, volumes[2].id));
    expect(find.byKey(const Key('missingIsbnChip')), findsOneWidget);

    await tester.tap(find.byKey(const Key('missingIsbnChip')));
    await tester.pumpAndSettle();

    expect(find.text('Livre 1 sur 1'), findsOneWidget);
    expect(find.text('Kaamelott – tome 3'), findsOneWidget);
  }, variant: linux);

  testWidgets('missing ISBNs marked by default: dot on volumes, icon above', (
    tester,
  ) async {
    await pumpApp(tester, seed: seedGaps);
    // Series row: one icon for its 3 owned volumes without ISBN.
    await goTo(tester, AppRoutes.base(CollectionType.bd));
    expect(find.byKey(const Key('missingIsbnMark')), findsOneWidget);
    expect(find.byTooltip('3 livres possédés sans ISBN'), findsOneWidget);
    // Dune has its ISBN: no icon in Livres.
    await goTo(tester, AppRoutes.base(CollectionType.livre));
    expect(find.byKey(const Key('missingIsbnMark')), findsNothing);
    // Volumes: a dot on each pastille.
    await goTo(tester, AppRoutes.series(CollectionType.bd, kaamelott.id));
    expect(find.byKey(const ValueKey('noIsbn-1')), findsOneWidget);
    // List view of the volumes: an icon on each row too.
    await tester.tap(find.byKey(const Key('toggleVolumeView')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('missingIsbnMark')), findsNWidgets(3));
    await tester.tap(find.byKey(const Key('toggleVolumeView')));
    await tester.pumpAndSettle();

    // Turned off in Qualité: no marker anywhere.
    await goTo(tester, AppRoutes.quality);
    await tapTile(tester, 'missingIsbnGridSwitch');
    await goTo(tester, AppRoutes.series(CollectionType.bd, kaamelott.id));
    expect(find.byKey(const ValueKey('noIsbn-1')), findsNothing);
    await goTo(tester, AppRoutes.base(CollectionType.bd));
    expect(find.byKey(const Key('missingIsbnMark')), findsNothing);
  });
}
