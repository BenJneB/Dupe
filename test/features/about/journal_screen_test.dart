import 'dart:io';

import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/local_stores.dart';
import 'package:dupe/core/logging/app_log.dart';
import 'package:dupe/features/backup/data/file_io.dart';
import 'package:dupe/features/releases/data/release_background.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_file_io.dart';
import '../../helpers/screen_helpers.dart';

void main() {
  testWidgets('the journal lists, copies, shares and clears entries', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final files = FakeFileIo();
    await pumpApp(tester, overrides: [fileIoProvider.overrideWithValue(files)]);
    await appLog.clear();
    appLog
      ..info('sync', 'sent 2, received 0')
      ..error('backup', const FormatException('ligne 3'));

    await goTo(tester, AppRoutes.about);
    await tester.scrollUntilVisible(find.byKey(const Key('journalTile')), 200);
    await tester.tap(find.byKey(const Key('journalTile')));
    await tester.pumpAndSettle();

    // Newest first.
    final tiles = find.byType(ListTile);
    expect(tiles, findsNWidgets(2));
    expect(
      find.descendant(of: tiles.first, matching: find.textContaining('backup')),
      findsOneWidget,
    );
    expect(find.text('FormatException: ligne 3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('journalCopy')));
    await tester.pumpAndSettle();
    expect(find.text('Journal copié'), findsOneWidget);
    expect(copied, contains('[sync] sent 2, received 0'));

    await tester.tap(find.byKey(const Key('journalShare')));
    await tester.pumpAndSettle();
    expect(files.saved.keys.single, startsWith('dupe-journal-'));
    expect(files.text(files.saved.keys.single), contains('ligne 3'));

    await tester.tap(find.byKey(const Key('journalClear')));
    await tester.pumpAndSettle();
    expect(find.text('Rien à signaler'), findsOneWidget);
  });

  testWidgets('the background task entries are shown and marked', (
    tester,
  ) async {
    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('dupe_journal'),
    ))!;
    final bgFile = File('${dir.path}/bg.jsonl');
    await tester.runAsync(() async {
      final task = AppLog();
      await task.attach(bgFile);
      task.warning('releases', 'BnF unreachable');
      await task.flush();
    });
    addTearDown(
      () => tester.runAsync(() async {
        await appLog.watchBackground(null);
        await dir.delete(recursive: true);
      }),
    );
    await pumpApp(tester);
    // Before watching: clearing would empty the file.
    await appLog.clear();
    await tester.runAsync(() => appLog.watchBackground(bgFile));

    await goTo(tester, AppRoutes.about);
    await tester.scrollUntilVisible(find.byKey(const Key('journalTile')), 200);
    await tester.tap(find.byKey(const Key('journalTile')));
    // The screen reads the file again on opening (real I/O).
    await tester.runAsync(appLog.reloadBackground);
    await tester.pumpAndSettle();

    expect(find.textContaining('releases · tâche de fond'), findsOneWidget);
    expect(find.text('BnF unreachable'), findsOneWidget);
  });

  testWidgets('Settings show the last background check (Android)', (
    tester,
  ) async {
    final run = BackgroundRun(
      DateTime(2026, 12, 2, 14, 3),
      BackgroundOutcome.checked,
      2,
    );
    await pumpApp(
      tester,
      seed: (db) => AppSettingsStore(db).set(BackgroundRun.key, '$run'),
    );
    await openSettings(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('releasesBackgroundTile')),
      300,
    );
    expect(find.textContaining('2 nouveautés'), findsOneWidget);
    expect(find.textContaining('2 déc. 2026'), findsOneWidget);
  });
}
