import 'package:dupe/app/app_links.dart';
import 'package:dupe/app/router.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_notification_taps.dart';
import '../../helpers/screen_helpers.dart';

/// PLAN_V6 phase 48: touching a notification opened only the app.
void main() {
  final releasesTitle = find.widgetWithText(AppBar, 'Nouveautés');
  final loansTitle = find.widgetWithText(AppBar, 'Prêts');

  testWidgets('launched from the releases notification: Nouveautés', (
    tester,
  ) async {
    await pumpApp(
      tester,
      notificationTaps: FakeNotificationTaps(launchedWith: AppLinks.releases),
    );
    expect(releasesTitle, findsOneWidget);
    // "Back" returns to Plus, not out of the app.
    await goBack(tester);
    expect(releasesTitle, findsNothing);
    expect(find.text('Statistiques'), findsOneWidget);
  });

  testWidgets('launched from a loan reminder: Prêts', (tester) async {
    await pumpApp(
      tester,
      notificationTaps: FakeNotificationTaps(launchedWith: AppLinks.loans),
    );
    expect(loansTitle, findsOneWidget);
  });

  testWidgets('touched while the app runs: its screen, once', (tester) async {
    final notifications = FakeNotificationTaps();
    await pumpApp(tester, notificationTaps: notifications);
    await goTo(tester, AppRoutes.base(CollectionType.manga));
    expect(releasesTitle, findsNothing);

    notifications.tap(AppLinks.releases);
    await tester.pumpAndSettle();
    expect(releasesTitle, findsOneWidget);
    // Touched again: still one screen, not a second one on top.
    notifications.tap(AppLinks.releases);
    await tester.pumpAndSettle();
    expect(releasesTitle, findsOneWidget);

    notifications.tap(AppLinks.loans);
    await tester.pumpAndSettle();
    expect(loansTitle, findsOneWidget);
    expect(releasesTitle, findsNothing);
  });

  testWidgets('a notification without a known link changes nothing', (
    tester,
  ) async {
    final notifications = FakeNotificationTaps();
    await pumpApp(tester, notificationTaps: notifications);
    await goTo(tester, AppRoutes.base(CollectionType.bd));
    notifications.tap(Uri.parse('dupe://home'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('collectionTab-bd')), findsOneWidget);
  });
}
