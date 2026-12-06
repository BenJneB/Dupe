import 'package:dupe/core/logging/app_log.dart';
import 'package:dupe/core/sync/sync_providers.dart';
import 'package:dupe/core/sync/sync_remote.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_sync_auth.dart';
import '../../helpers/fake_sync_remote.dart';
import '../../helpers/scan_helpers.dart';
import '../../helpers/screen_helpers.dart';

void main() {
  testWidgets('sync failures: logged once, shown as a sentence', (
    tester,
  ) async {
    final remote = FakeSyncRemote()..offline = true;
    await appLog.clear();
    await pumpApp(
      tester,
      overrides: [
        syncAuthProvider.overrideWithValue(
          FakeSyncAuth(signedInAs: 'moi@exemple.be'),
        ),
        syncRemoteProvider.overrideWithValue(remote),
      ],
    );
    await tester.pumpAndSettle();
    // Two more periodic attempts while offline.
    await tester.pump(const Duration(seconds: 31));
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    List<LogEntry> syncLogs() =>
        appLog.entries.where((e) => e.source == 'sync').toList();
    expect(syncLogs(), hasLength(1));
    expect(syncLogs().single.level, LogLevel.warning);

    remote
      ..offline = false
      ..failure = const SyncException('new row violates row-level security');
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    await openSettings(tester);
    expect(
      find.text(
        'Erreur de synchronisation : Le serveur a refusé la demande '
        '(détails dans À propos → Journal).',
      ),
      findsOneWidget,
    );
    expect(syncLogs(), hasLength(2));
    expect(syncLogs().last.level, LogLevel.error);
    expect(syncLogs().last.message, contains('row-level security'));
  });

  testWidgets('server without this version migrations: clear, nothing lost', (
    tester,
  ) async {
    final remote = FakeSyncRemote()
      ..failure = const SyncException(
        "Could not find the 'refused_covers' column of 'items' in the schema "
        'cache',
        failure: SyncFailure.serverOutdated,
      );
    await appLog.clear();
    final db = await pumpApp(
      tester,
      seed: (db) => repoOf(db).saveItem(
        repoOf(db).newItem(CollectionType.livre).copyWith(title: 'Dune'),
      ),
      overrides: [
        syncAuthProvider.overrideWithValue(
          FakeSyncAuth(signedInAs: 'moi@exemple.be'),
        ),
        syncRemoteProvider.overrideWithValue(remote),
      ],
    );
    await tester.pumpAndSettle();
    await openSettings(tester);
    expect(
      find.textContaining('Le serveur de synchro n’est pas à jour'),
      findsOneWidget,
    );
    final log = appLog.entries.lastWhere((e) => e.source == 'sync');
    expect(log.message, contains("'refused_covers' column"));
    final item = await tester.runAsync(
      () => db.select(db.itemsTable).getSingle(),
    );
    expect(item!.syncPending, isTrue);
    expect(remote.tables, isEmpty);
  });
}
