import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/scan_helpers.dart';
import '../../helpers/screen_helpers.dart';

/// PLAN_V5 phase 41: probable duplicates in Quality.
void main() {
  late Item imported;
  late Item scanned;

  Future<void> seed(AppDatabase db) async {
    final repo = repoOf(db);
    imported = repo
        .newItem(CollectionType.livre)
        .copyWith(title: 'Dune', isbn13: '9782266320481');
    scanned = repo
        .newItem(CollectionType.livre)
        .copyWith(title: 'Dune (scan)', isbn13: '9782266320481');
    final blast = repo.newSeries(CollectionType.bd).copyWith(title: 'Blast');
    await repo.saveSeries(blast);
    for (final i in [
      imported,
      scanned,
      repo.newItem(CollectionType.bd, series: blast, volumeNumber: '2'),
      repo.newItem(CollectionType.bd, series: blast, volumeNumber: '02'),
    ]) {
      await repo.saveItem(i);
    }
  }

  testWidgets('delete one copy (undoable), or keep both as wanted', (
    tester,
  ) async {
    await pumpApp(tester, seed: seed);
    await goTo(tester, AppRoutes.quality);
    await tapTile(tester, 'quality-probableDuplicate');
    expect(find.byType(Card), findsNWidgets(2));
    expect(find.text('Même ISBN 9782266320481'), findsOneWidget);
    expect(find.text('Même tome'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('duplicateDelete-${scanned.id}')));
    await tester.pumpAndSettle();
    expect(find.text('« Dune (scan) » supprimé'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);

    // "Annuler": the group comes back.
    await tester.tap(find.byKey(const Key('undoDelete')));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNWidgets(2));

    final wanted = find.text('Ce sont des exemplaires voulus');
    await tester.ensureVisible(wanted.last);
    await tester.pumpAndSettle();
    await tester.tap(wanted.last);
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsOneWidget);
    await tester.ensureVisible(wanted);
    await tester.pumpAndSettle();
    await tester.tap(wanted);
    await tester.pumpAndSettle();
    expect(find.text('Aucun doublon probable.'), findsOneWidget);
  });
}
