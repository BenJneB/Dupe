@Tags(['supabase'])
library;

import 'package:dupe/core/sync/sync_remote.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:flutter_test/flutter_test.dart';

import 'local_supabase.dart';

/// A version newer than the server's migrations (phase 46): the real
/// PostgREST answer to an unknown column / table becomes
/// [SyncFailure.serverOutdated]. The schema is not altered (other test files
/// run at the same time): the device sends what a newer version would, a
/// column or a table the server does not have.
void main() {
  late Account account;
  late RealDevice phone;

  setUp(() async {
    if (LocalSupabase.skip != false) return;
    account = await LocalSupabase.newAccount();
    phone = RealDevice(account.client);
  });
  tearDown(() async {
    if (LocalSupabase.skip != false) return;
    await phone.dispose();
  });

  Matcher outdated(String detail) => throwsA(
    isA<SyncException>()
        .having((e) => e.failure, 'failure', SyncFailure.serverOutdated)
        .having((e) => e.message, 'message', contains(detail)),
  );

  test('an unknown column: server not up to date, column named', () async {
    final item = phone.repo
        .newItem(CollectionType.livre)
        .copyWith(title: 'Dune');
    await phone.repo.saveItem(item);
    await phone.sync(account.userId);
    final row = await LocalSupabase.sql(
      "select count(*) from public.items where id = '${item.id}'",
    );
    expect(row, '1');

    await expectLater(
      phone.remote.upsert('items', [
        {
          'id': item.id,
          'user_id': account.userId,
          'title': 'Dune',
          'column_of_next_version': 'x',
        },
      ]),
      outdated('column_of_next_version'),
    );
  }, skip: LocalSupabase.skip);

  test('an unknown table: server not up to date', () async {
    await expectLater(
      phone.remote.changesSince('table_of_next_version', null, limit: 10),
      outdated('table_of_next_version'),
    );
  }, skip: LocalSupabase.skip);
}
