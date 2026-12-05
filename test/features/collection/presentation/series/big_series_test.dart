import 'package:dupe/app/router.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/app_harness.dart';
import '../../../../helpers/large_collection.dart';
import '../../../../helpers/screen_helpers.dart';

/// A series of 170 copies (PLAN_V5 phase 44): its volumes are built as they
/// scroll into view, not all at once when it opens.
void main() {
  Finder slot(int n) => find.byKey(ValueKey('slot-$n'));
  final list = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );

  Future<void> openBigSeries(WidgetTester tester) async {
    await pumpApp(
      tester,
      seed: (db) => seedLargeCollection(db, largeCollection()),
    );
    await goTo(tester, AppRoutes.series(CollectionType.manga, 'series-0'));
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
