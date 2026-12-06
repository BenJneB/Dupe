@Tags(['supabase'])
library;

import 'package:dupe/core/sync/sync_remote.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import 'local_supabase.dart';

/// Online reads (PLAN_V6 phase 49) on the real schema: migration
/// `20261206120000_online_reads.sql`, enums checked, RLS.
void main() {
  test('a read goes from the phone to the PC, private to its owner', () async {
    final account = await LocalSupabase.newAccount();
    final phone = RealDevice(account.client);
    final pc = RealDevice(await LocalSupabase.signIn(account));
    addTearDown(phone.dispose);
    addTearDown(pc.dispose);
    OnlineReadsRepository reads(RealDevice d) =>
        OnlineReadsRepository(d.db, now: DateTime.now, newId: const Uuid().v7);

    final read = await reads(phone).save(
      reads(phone)
          .newRead(title: 'Omniscient Reader', kind: OnlineKind.manhwa)
          .copyWith(
            lastChapter: '105.5',
            readAt: DateTime(2026, 12, 6, 9),
            status: OnlineStatus.caughtUp,
            lastUrl: 'https://s.example/orv/chapter-105-5',
            urlPattern: 's.example/orv',
            mangaUpdatesId: '50369844984',
            latestChapter: '318',
            seriesId: const Uuid().v7(),
          ),
    );
    await phone.sync(account.userId);
    await pc.sync(account.userId);
    final copy = (await reads(pc).get(read.id))!;
    expect(
      copy.copyWith(syncPending: true, userId: null),
      read.copyWith(userId: null),
    );

    final other = await LocalSupabase.newAccount();
    final intruder = RealDevice(other.client);
    addTearDown(intruder.dispose);
    expect(
      await intruder.remote.changesSince('online_reads', null, limit: 10),
      isEmpty,
    );
    // An unknown status is refused by the server.
    final row = (await phone.remote.changesSince(
      'online_reads',
      null,
      limit: 10,
    )).single;
    await expectLater(
      phone.remote.upsert('online_reads', [
        {...row, 'status': 'lu'}..remove('server_updated_at'),
      ]),
      throwsA(isA<SyncException>()),
    );
  }, skip: LocalSupabase.skip);
}
