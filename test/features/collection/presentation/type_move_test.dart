import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/scan_helpers.dart';
import '../../../helpers/screen_helpers.dart';

/// "Changer d'onglet": a BD the sources filed as a manga.
void main() {
  late Series blacksad;
  late Item volume1;
  late Item maus;

  Future<void> seed(AppDatabase db) async {
    final repo = repoOf(db);
    blacksad = repo.newSeries(CollectionType.manga).copyWith(title: 'Blacksad');
    await repo.saveSeries(blacksad);
    volume1 = repo.newItem(
      CollectionType.manga,
      series: blacksad,
      volumeNumber: '1',
    );
    await repo.saveItem(volume1);
    maus = repo.newItem(CollectionType.livre).copyWith(title: 'Maus');
    await repo.saveItem(maus);
  }

  String location(WidgetTester tester) =>
      containerOf(tester)
          .read(appRouterProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .toString();

  Future<void> moveTo(WidgetTester tester, CollectionType type) async {
    await tester.tap(find.byKey(ValueKey('moveTo-${type.dbValue}')));
    await tester.pumpAndSettle();
  }

  testWidgets('from a volume: its whole series goes to the BD tab', (
    tester,
  ) async {
    final db = await pumpApp(tester, seed: seed);
    await goTo(tester, AppRoutes.item(CollectionType.manga, volume1.id));

    await tester.tap(find.byKey(const Key('moveTab')));
    await tester.pumpAndSettle();
    expect(
      find.text("Toute la série « Blacksad » change d'onglet, avec ses tomes."),
      findsOneWidget,
    );
    // The current tab is not offered.
    expect(find.byKey(const ValueKey('moveTo-manga')), findsNothing);
    await moveTo(tester, CollectionType.bd);

    expect(find.text('Déplacé dans BD'), findsOneWidget);
    expect(location(tester), AppRoutes.item(CollectionType.bd, volume1.id));
    final series = await tester.runAsync(
      () => repoOf(db).getSeries(blacksad.id),
    );
    expect(series!.type, CollectionType.bd);
  });

  testWidgets('from the series menu', (tester) async {
    await pumpApp(tester, seed: seed);
    await goTo(tester, AppRoutes.series(CollectionType.manga, blacksad.id));

    await tester.tap(find.byKey(const Key('seriesMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('moveTabAction')));
    await tester.pumpAndSettle();
    await moveTo(tester, CollectionType.comic);

    expect(
      location(tester),
      AppRoutes.series(CollectionType.comic, blacksad.id),
    );
    expect(find.text('Blacksad'), findsWidgets);
  });

  testWidgets('a standalone book moves alone', (tester) async {
    final db = await pumpApp(tester, seed: seed);
    await goTo(tester, AppRoutes.item(CollectionType.livre, maus.id));

    await tester.tap(find.byKey(const Key('moveTab')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Toute la série'), findsNothing);
    await moveTo(tester, CollectionType.bd);

    expect(location(tester), AppRoutes.item(CollectionType.bd, maus.id));
    final item = await tester.runAsync(() => repoOf(db).getItem(maus.id));
    expect(item!.type, CollectionType.bd);
  });
}
