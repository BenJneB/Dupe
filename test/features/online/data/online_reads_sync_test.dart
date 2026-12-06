import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import '../../../helpers/fake_sync_remote.dart';
import '../../../helpers/sync_device.dart';

void main() {
  late FakeSyncRemote remote;
  late Device phone;
  late Device pc;

  setUp(() {
    remote = FakeSyncRemote();
    phone = Device(remote);
    pc = Device(remote);
  });
  tearDown(() async {
    await phone.dispose();
    await pc.dispose();
  });

  OnlineReadsRepository reads(Device d) {
    var ticks = 0;
    return OnlineReadsRepository(
      d.db,
      now: () => d.now.add(Duration(milliseconds: ++ticks)),
      newId: const Uuid().v7,
    );
  }

  test(
    'a read shared on the phone reaches the PC, +1 on the PC comes back',
    () async {
      final onPhone = reads(phone);
      final read = await onPhone.save(
        onPhone
            .newRead(title: 'Omniscient Reader', kind: OnlineKind.manhwa)
            .copyWith(
              lastChapter: '105.5',
              lastUrl: 'https://s.com/orv/chapter-105-5',
              urlPattern: 's.com/orv',
              mangaUpdatesId: '50369844984',
            ),
      );

      expect(await phone.sync(), (pushed: 1, pulled: 1));
      await pc.sync();
      final onPc = reads(pc);
      final copy = (await onPc.get(read.id))!;
      expect(copy.copyWith(syncPending: true, userId: null), read);

      pc.now = pc.now.add(const Duration(hours: 1));
      await onPc.plusOne(copy);
      await pc.sync();
      await phone.sync();
      expect((await onPhone.get(read.id))!.lastChapter, '106');
    },
  );
}
