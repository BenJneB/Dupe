import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/enums.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/loans/data/loans_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../helpers/app_harness.dart';
import '../helpers/scan_helpers.dart';
import '../helpers/screen_helpers.dart';

late Series kaamelott;

/// Kaamelott 1 owned and read, 2 loaned and signed, 3 wished, 5 owned twice
/// (4 missing), total 6.
Future<void> seedStatuses(AppDatabase db) async {
  final repo = repoOf(db);
  kaamelott = repo
      .newSeries(CollectionType.bd)
      .copyWith(title: 'Kaamelott', totalVolumes: 6);
  await repo.saveSeries(kaamelott);
  final loans = LoansRepository(db, now: DateTime.now, newId: const Uuid().v7);
  for (final (n, ownership) in [
    ('1', Ownership.possede),
    ('2', Ownership.possede),
    ('3', Ownership.envie),
    ('5', Ownership.possede),
    ('5', Ownership.possede),
  ]) {
    final item = repo
        .newItem(CollectionType.bd, series: kaamelott, volumeNumber: n)
        .copyWith(
          title: 'Kaamelott',
          ownership: ownership,
          readingStatus: n == '1' ? ReadingStatus.lu : ReadingStatus.nonLu,
          isSigned: n == '2',
        );
    await repo.saveItem(item);
    if (n == '2') await loans.lend(item.id, borrower: 'Bob');
  }
}

void main() {
  testWidgets('pastilles: status told by an icon and to TalkBack', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, seed: seedStatuses);
    await goTo(tester, AppRoutes.series(CollectionType.bd, kaamelott.id));

    // Loaned and wished differ from owned by more than their color.
    expect(find.byKey(const ValueKey('loaned-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('wished-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('owned-1')), findsNothing);
    expect(find.byKey(const ValueKey('read-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('signed-2')), findsOneWidget);

    // Owned without ISBN: marked by default (quality setting).
    for (final label in [
      'Tome 1, Possédé, Lu, sans ISBN',
      'Tome 2, Prêté, Dédicacé, sans ISBN',
      'Tome 3, Envie',
      'Tome 5, Possédé, 2 exemplaires, sans ISBN',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    expect(find.bySemanticsLabel('Tome 4, Manquant'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('main screens: readable text contrast, labelled buttons', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, seed: seedStatuses);
    for (final route in [
      AppRoutes.base(CollectionType.bd),
      AppRoutes.series(CollectionType.bd, kaamelott.id),
      AppRoutes.more,
      AppRoutes.wishlist,
      AppRoutes.loans,
      AppRoutes.stats,
      AppRoutes.quality,
      AppRoutes.settings,
    ]) {
      await goTo(tester, route);
      await expectLater(
        tester,
        meetsGuideline(textContrastGuideline),
        reason: route,
      );
      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
        reason: route,
      );
    }
    semantics.dispose();
  });
}
