import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/enums.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/scan_helpers.dart';
import '../../../helpers/screen_helpers.dart';

// Volumes of a series: list view, volumes without number, volume titles.

const cover = 'https://example.com/kaamelott-1.jpg';

late Series kaamelott;

/// A series created while scanning: no cover of its own, volume 1 has one.
Future<void> seedKaamelott(AppDatabase db) async {
  final repo = repoOf(db);
  kaamelott = repo.newSeries(CollectionType.bd).copyWith(title: 'Kaamelott');
  await repo.saveSeries(kaamelott);
  for (final n in ['2', '1']) {
    await repo.saveItem(
      repo
          .newItem(CollectionType.bd, series: kaamelott, volumeNumber: n)
          .copyWith(title: 'Kaamelott', coverUrl: n == '1' ? cover : null),
    );
  }
}

void main() {
  testWidgets('volumes as a list: own titles and status, choice remembered', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: (db) async {
        await seedKaamelott(db);
        final repo = repoOf(db);
        await repo.saveItem(
          repo
              .newItem(CollectionType.bd, series: kaamelott, volumeNumber: '9')
              .copyWith(
                title: 'Les renforts maléfiques',
                readingStatus: ReadingStatus.lu,
              ),
        );
      },
    );
    await goTo(tester, AppRoutes.series(CollectionType.bd, kaamelott.id));
    await tester.tap(find.byKey(const Key('toggleVolumeView')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('volumeList')), findsOneWidget);
    // Same title as the series: not repeated.
    expect(find.text('Possédé'), findsNWidgets(2));
    expect(find.text('Manquant'), findsWidgets);
    // Rows are built as they scroll into view (phase 44).
    await tester.scrollUntilVisible(
      find.text('Tome 9'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Les renforts maléfiques · Possédé · Lu'), findsOneWidget);

    // Leaving and coming back keeps the list.
    await goBack(tester);
    await goTo(tester, AppRoutes.series(CollectionType.bd, kaamelott.id));
    expect(find.byKey(const Key('volumeList')), findsOneWidget);
  });

  testWidgets('volumes without number listed side by side', (tester) async {
    await pumpApp(
      tester,
      seed: (db) async {
        await seedKaamelott(db);
        final repo = repoOf(db);
        for (final title in ['Sans numéro A', 'Sans numéro B']) {
          await repo.saveItem(
            repo
                .newItem(CollectionType.bd, series: kaamelott)
                .copyWith(title: title),
          );
        }
      },
    );
    await goTo(tester, AppRoutes.series(CollectionType.bd, kaamelott.id));
    await tester.tap(find.byKey(const Key('toggleVolumeView')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('volumeList')), findsOneWidget);
  });

  testWidgets('volume titles under the pastilles and on the sheet', (
    tester,
  ) async {
    late Item volume9;
    await pumpApp(
      tester,
      seed: (db) async {
        await seedKaamelott(db);
        final repo = repoOf(db);
        volume9 = repo
            .newItem(CollectionType.bd, series: kaamelott, volumeNumber: '9')
            .copyWith(
              title: 'Kaamelott',
              volumeTitle: 'Les renforts maléfiques',
            );
        await repo.saveItem(volume9);
      },
    );
    await goTo(tester, AppRoutes.series(CollectionType.bd, kaamelott.id));

    // Grid (default view): the title under its pastille.
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('volumeTitle-9'))).data,
      'Les renforts maléfiques',
    );
    expect(find.byKey(const ValueKey('volumeTitle-1')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('slot-9')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('itemVolumeTitle'))).data,
      'Les renforts maléfiques',
    );
  });
}
