import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers/app_harness.dart';
import '../test/helpers/large_collection.dart';

/// Frame timings on a generated collection (5 000 volumes, 400 series,
/// PLAN_V5 phase 44), on an in-memory database: never the user's data.
/// Profile mode on the phone (the app goes in "Dupe profil"):
///   flutter drive --profile --driver test_driver/integration_test.dart \
///     --target integration_test/large_collection_perf_test.dart \
///     --dart-define-from-file=env.example.json -d DEVICE_ID
/// The summaries (build / raster times, missed frames) are written to
/// build/integration_response_data.json. Skipped in debug (CI): debug frame
/// timings mean nothing, and the run nears the test timeout.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'scrolling a tab and a big series of a large collection',
    skip: !kProfileMode,
    (tester) async {
      // The device's logical size: as many tiles as on its screen.
      final view = tester.view;
      await pumpApp(
        tester,
        size: view.physicalSize / view.devicePixelRatio,
        seed: (db) => seedLargeCollection(db, largeCollection()),
      );
      // The vertical list (the filter chips scroll horizontally).
      Finder vertical() => find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      final list = vertical().first;

      await binding.watchPerformance(() async {
        for (var i = 0; i < 4; i++) {
          await tester.fling(list, const Offset(0, -600), 3000);
          await tester.pumpAndSettle();
        }
        for (var i = 0; i < 4; i++) {
          await tester.fling(list, const Offset(0, 600), 3000);
          await tester.pumpAndSettle();
        }
      }, reportKey: 'tab_scrolling');

      // "Grande série" (~170 volumes) comes first in the tab.
      tester.state<ScrollableState>(list).position.jumpTo(0);
      await tester.pumpAndSettle();
      await binding.watchPerformance(() async {
        await tester.tap(find.text('Grande série'));
        await tester.pumpAndSettle();
        final grid = vertical().last;
        for (var i = 0; i < 3; i++) {
          await tester.fling(grid, const Offset(0, -600), 3000);
          await tester.pumpAndSettle();
        }
      }, reportKey: 'big_series');
    },
  );
}
