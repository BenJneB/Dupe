import 'dart:async';

import 'package:dupe/app/router.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/quality/data/quality_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/app_harness.dart';
import '../../../../helpers/large_collection.dart';
import '../../../../helpers/screen_helpers.dart';

/// A series of 170 copies (PLAN_V5 phase 44): its volumes are built as they
/// scroll into view, not all at once when it opens.
void main() {
  Finder slot(int n) => find.byKey(ValueKey('slot-$n'));
  final noIsbn = keyPrefix('noIsbn-');
  final list = verticalScrollable;

  /// Starts opening the big series; [settle]: waits until it has opened,
  /// else until its first pastilles are on screen.
  Future<void> openBigSeries(WidgetTester tester, {bool settle = true}) async {
    await pumpApp(
      tester,
      seed: (db) => seedLargeCollection(db, largeCollection()),
    );
    containerOf(tester)
        .read(appRouterProvider)
        .go(AppRoutes.series(CollectionType.manga, 'series-0'));
    if (settle) {
      await tester.pumpAndSettle();
      return;
    }
    for (var i = 0; i < 20 && slot(1).evaluate().isEmpty; i++) {
      await tester.pump();
    }
  }

  testWidgets('the grid builds only the rows on screen', (tester) async {
    await openBigSeries(tester);
    expect(tester.takeException(), isNull);
    expect(slot(1), findsOneWidget);
    expect(slot(130), findsNothing);

    await tester.scrollUntilVisible(slot(130), 300, scrollable: list.first);
    expect(slot(130), findsOneWidget);
    expect(slot(1), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the grid opens seven pastilles per frame', (tester) async {
    await openBigSeries(tester, settle: false);
    final pastilles = keyPrefix('slot-');
    // First frame of the grid: seven pastilles, the others in the next ones.
    expect(pastilles.evaluate().length, 7);
    await tester.pumpAndSettle();
    expect(pastilles.evaluate().length, greaterThan(7));
    expect(slot(40), findsOneWidget);
  });

  testWidgets('a setting changed while the grid opens reaches every pastille', (
    tester,
  ) async {
    await openBigSeries(tester, settle: false);
    expect(noIsbn, findsWidgets); // On by default.
    // The first cells are cached while the grid grows: they follow anyway.
    unawaited(
      containerOf(tester)
          .read(missingIsbnInGridProvider.notifier)
          .set(on: false),
    );
    await tester.pumpAndSettle();
    expect(noIsbn, findsNothing);
  });

  testWidgets('so does the list of volumes', (tester) async {
    await openBigSeries(tester);
    await tester.tap(find.byKey(const Key('toggleVolumeView')));
    await tester.pumpAndSettle();
    expect(find.text('Tome 1'), findsOneWidget);
    expect(find.text('Tome 130'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Tome 130'),
      300,
      scrollable: list.first,
    );
    expect(find.text('Tome 130'), findsOneWidget);
  });
}
