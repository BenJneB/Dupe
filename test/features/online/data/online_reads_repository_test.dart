import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/online/data/chapter_source.dart';
import 'package:dupe/features/online/data/clipboard_offer.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/data/share_handling.dart';
import 'package:dupe/features/online/domain/chapter_rules.dart';
import 'package:dupe/features/online/domain/chapter_share.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_online.dart';

void main() {
  late AppDatabase db;
  late OnlineReadsRepository repo;
  var now = DateTime.utc(2026, 12, 6, 10);
  var ids = 0;

  setUp(() {
    db = AppDatabase.memory();
    now = DateTime.utc(2026, 12, 6, 10);
    repo = OnlineReadsRepository(
      db,
      now: () => now = now.add(const Duration(minutes: 1)),
      newId: () => 'r${++ids}',
    );
  });
  tearDown(() => db.close());

  SharedPage page(String url) => parseChapterFromShare(url);

  Future<OnlineRead> known(String chapter) async {
    final first = page('https://s.com/manga/solo/chapter-$chapter');
    return await repo.advance(
      repo.newRead(title: 'Solo'),
      chapter: first.chapter,
      url: first.url,
      pattern: first.pattern,
    );
  }

  test('first share learns the pattern, the next ones apply alone', () async {
    final read = await known('10');
    expect(read.urlPattern, 's.com/manga/solo');
    expect(read.syncPending, isTrue);

    final outcome = await handleSharedPage(
      repo,
      page('https://www.s.com/manga/solo/chapter-11/'),
    );
    final applied = outcome as ShareApplied;
    expect(applied.before.lastChapter, '10');
    expect(applied.after.lastChapter, '11');
    expect(applied.after.lastUrl, 'https://www.s.com/manga/solo/chapter-11/');
    expect((await repo.get(read.id))!.lastChapter, '11');
  });

  test('unknown address, missing number, backwards, big jump: asked', () async {
    await known('10');
    Future<ShareToConfirm> ask(String url) async =>
        await handleSharedPage(repo, page(url)) as ShareToConfirm;

    final unknown = await ask('https://other.com/x/chapter-3');
    expect((unknown.match, unknown.issue), (null, null));
    expect((await ask('https://other.com/x/y')).issue, ShareIssue.noChapter);
    final back = await ask('https://s.com/manga/solo/chapter-9');
    expect((back.match?.title, back.issue), ('Solo', ShareIssue.backwards));
    expect(
      (await ask('https://s.com/manga/solo/chapter-31')).issue,
      ShareIssue.bigJump,
    );
    // Nothing written while asking.
    expect((await repo.getAll()).single.lastChapter, '10');
  });

  test('+1, a paused read is read again, undo by saving back', () async {
    final read = await repo.save(
      (await known('105.5')).copyWith(status: OnlineStatus.paused),
    );
    final after = await repo.plusOne(read);
    expect((after.lastChapter, after.status), ('106', OnlineStatus.reading));
    expect(after.lastUrl, read.lastUrl);

    await repo.save(read);
    expect((await repo.get(read.id))!.lastChapter, '105.5');
  });

  test('last read first, deleted ones gone, restored', () async {
    final a = await repo.save(repo.newRead(title: 'A'));
    final b = await known('1');
    await repo.plusOne(a);
    expect([for (final r in await repo.getAll()) r.title], ['A', 'Solo']);

    await repo.delete(b);
    expect([for (final r in await repo.getAll()) r.title], ['A']);
    expect((await repo.get(b.id))!.syncPending, isTrue);
    await repo.restore(b);
    expect(await repo.getAll(), hasLength(2));
  });

  test('chapters out checked for linked reads only, not dropped', () async {
    final linked = await repo.save(
      repo.newRead(title: 'ORV').copyWith(mangaUpdatesId: '503'),
    );
    await repo.save(
      repo
          .newRead(title: 'Old')
          .copyWith(mangaUpdatesId: '7', status: OnlineStatus.dropped),
    );
    await repo.save(repo.newRead(title: 'None'));
    final source = FakeChapterSource(latest: {'503': '318', '7': '9'});

    expect(await checkLatestChapters(repo, source), 1);
    expect(source.asked, ['503']);
    expect((await repo.get(linked.id))!.latestChapter, '318');
  });

  test('clipboard: a known address at another chapter only', () async {
    final read = await known('10');
    final reads = await repo.getAll();
    expect(
      clipboardOfferOf('https://s.com/manga/solo/chapter-11', reads)?.read.id,
      read.id,
    );
    expect(
      clipboardOfferOf('https://s.com/manga/solo/chapter-10', reads),
      isNull,
    );
    expect(clipboardOfferOf('https://x.com/a/chapter-11', reads), isNull);
    expect(clipboardOfferOf('du texte', reads), isNull);
    expect(clipboardOfferOf(null, reads), isNull);
  });

  test('saving a copy read before a deletion does not revive it', () async {
    final read = await known('10');
    await repo.delete(read);
    await repo.save(read.copyWith(lastChapter: '11'));
    expect((await repo.get(read.id))!.deletedAt, isNotNull);
    await repo.restore(read);
    expect((await repo.get(read.id))!.deletedAt, isNull);
  });
}
