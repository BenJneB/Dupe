import 'package:dupe/app/router.dart';
import 'package:dupe/core/sync/sync_controller.dart';
import 'package:dupe/core/sync/sync_providers.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_sync_auth.dart';
import '../../helpers/fake_sync_remote.dart';
import '../../helpers/scan_helpers.dart';
import '../../helpers/screen_helpers.dart';

/// PLAN_V5 phase 43: keyboard shortcuts on computers.
final desktop = TargetPlatformVariant.only(TargetPlatform.linux);

Future<void> ctrl(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

String location(WidgetTester tester) =>
    containerOf(tester).read(appRouterProvider).state.uri.path;

late Item dune;

bool fieldFocused() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<TextField>()
        ?.key ==
    const Key('codeEntryField');

void main() {
  testWidgets('tabs, search, back, new book, help', (tester) async {
    await pumpApp(tester, size: desktopSize);

    await ctrl(tester, LogicalKeyboardKey.digit3);
    expect(location(tester), AppRoutes.base(CollectionType.comic));
    await ctrl(tester, LogicalKeyboardKey.digit5);
    expect(location(tester), AppRoutes.more);
    // "Plus" has no collection type: Ctrl+N does nothing.
    await ctrl(tester, LogicalKeyboardKey.keyN);
    expect(location(tester), AppRoutes.more);

    await ctrl(tester, LogicalKeyboardKey.digit2);
    await ctrl(tester, LogicalKeyboardKey.keyN);
    expect(
      location(tester),
      '${AppRoutes.base(CollectionType.bd)}/nouvel-ouvrage',
    );
    await press(tester, LogicalKeyboardKey.escape);
    expect(location(tester), AppRoutes.base(CollectionType.bd));
    // On a tab's root, Escape does not leave the tab.
    await press(tester, LogicalKeyboardKey.escape);
    expect(location(tester), AppRoutes.base(CollectionType.bd));

    await ctrl(tester, LogicalKeyboardKey.keyF);
    expect(location(tester), AppRoutes.search);
    // Typing in the search field: Ctrl+N and the tabs are left to the text.
    await ctrl(tester, LogicalKeyboardKey.keyN);
    await ctrl(tester, LogicalKeyboardKey.digit1);
    expect(location(tester), AppRoutes.search);
    // Escape still works while typing.
    await press(tester, LogicalKeyboardKey.escape);
    expect(location(tester), AppRoutes.base(CollectionType.bd));

    await press(tester, LogicalKeyboardKey.f1);
    expect(find.byKey(const Key('shortcutsHelp')), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byKey(const Key('shortcutsHelp')), findsNothing);
    expect(location(tester), AppRoutes.base(CollectionType.bd));
  }, variant: desktop);

  testWidgets('item sheet: Ctrl+E edits, Delete asks before deleting', (
    tester,
  ) async {
    await pumpApp(
      tester,
      size: desktopSize,
      seed: (db) async {
        final repo = repoOf(db);
        dune = repo.newItem(CollectionType.livre).copyWith(title: 'Dune');
        await repo.saveItem(dune);
      },
    );
    await goTo(tester, AppRoutes.item(CollectionType.livre, dune.id));

    await ctrl(tester, LogicalKeyboardKey.keyE);
    expect(location(tester), AppRoutes.itemEdit(CollectionType.livre, dune.id));
    await press(tester, LogicalKeyboardKey.escape);
    expect(location(tester), AppRoutes.item(CollectionType.livre, dune.id));

    // Back on the sheet, its keys work again without a click.
    await press(tester, LogicalKeyboardKey.delete);
    expect(find.byType(AlertDialog), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(AlertDialog), findsNothing);
    expect(location(tester), AppRoutes.item(CollectionType.livre, dune.id));
  }, variant: desktop);

  testWidgets('scan with a USB reader: the field stays ready', (tester) async {
    await pumpApp(tester, size: desktopSize);
    await openScan(tester);
    expect(fieldFocused(), isTrue, reason: 'focused when opened');
    await tester.tap(find.text('Rafale'));
    await tester.pumpAndSettle();
    expect(fieldFocused(), isTrue, reason: 'back in the field after the mode');

    for (final code in ['9782203001343', '9782070612758']) {
      await typeCode(tester, code);
      expect(fieldFocused(), isTrue, reason: code);
    }
    expect(find.text('Ajouté à la file (2)'), findsOneWidget);
  }, variant: desktop);

  testWidgets('F5 synchronises when signed in', (tester) async {
    final remote = FakeSyncRemote();
    await pumpApp(
      tester,
      size: desktopSize,
      overrides: [
        syncAuthProvider.overrideWithValue(
          FakeSyncAuth(signedInAs: 'moi@exemple.be'),
        ),
        syncRemoteProvider.overrideWithValue(remote),
      ],
    );
    await tester.pumpAndSettle();
    final container = containerOf(tester);
    expect(container.read(syncControllerProvider).error, isNull);

    remote.offline = true;
    await press(tester, LogicalKeyboardKey.f5);
    expect(container.read(syncControllerProvider).error, isNotNull);
  }, variant: desktop);

  testWidgets('À propos lists the shortcuts', (tester) async {
    await pumpApp(tester, size: desktopSize);
    await goTo(tester, AppRoutes.about);
    await tester.tap(find.byKey(const Key('shortcutsTile')));
    await tester.pumpAndSettle();
    expect(find.text('Ctrl+N'), findsOneWidget);
  }, variant: desktop);

  testWidgets('no shortcut on Android', (tester) async {
    await pumpApp(tester);
    await ctrl(tester, LogicalKeyboardKey.keyF);
    expect(location(tester), AppRoutes.base(CollectionType.manga));
    await goTo(tester, AppRoutes.about);
    expect(find.byKey(const Key('shortcutsTile')), findsNothing);
  });
}
