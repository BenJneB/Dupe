import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_online.dart';

const _base = 'https://www.lecture.example/manga/solo-leveling';

Future<List<OnlineRead>> readsOf(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => db.select(db.onlineReadsTable).get()))!
        .where((r) => r.deletedAt == null)
        .toList();

OnlineReadsRepository seedRepo(AppDatabase db) => OnlineReadsRepository(
  db,
  now: () => DateTime.utc(2026, 12, 6),
  newId: () => 'seeded',
);

/// PLAN_V6 phase 49: reading in a browser, "Partager" → Dupe.
void main() {
  testWidgets(
    'three chapters shared in a row: only the first one asks (criterion)',
    (tester) async {
      final shares = FakeShareReceiver();
      final db = await pumpApp(tester, shareReceiver: shares);

      shares.share(
        '$_base/chapitre-105/',
        subject: 'Solo Leveling - Chapitre 105 | Lecture',
      );
      await tester.pumpAndSettle();
      // Unknown address: a new read, its title guessed from the page.
      expect(find.text('Chapitre partagé'), findsOneWidget);
      final title = find.byKey(const Key('shareTitle'));
      expect(
        tester
            .widget<TextField>(
              find.descendant(of: title, matching: find.byType(TextField)),
            )
            .controller!
            .text,
        'Solo Leveling',
      );
      await tester.tap(find.byKey(const Key('shareCreate')));
      await tester.pumpAndSettle();
      expect(find.text('Lectures en ligne'), findsOneWidget);
      expect(find.textContaining('Chapitre 105'), findsOneWidget);

      for (final chapter in ['106', '106-5']) {
        shares.share('$_base/chapitre-$chapter/');
        await tester.pumpAndSettle();
        expect(find.text('Chapitre partagé'), findsNothing);
      }
      expect(find.text('« Solo Leveling » : chapitre 106.5'), findsOneWidget);
      final read = (await readsOf(tester, db)).single;
      expect(read.lastChapter, '106.5');
      expect(read.lastUrl, '$_base/chapitre-106-5/');

      // "Annuler" puts chapter 106 back.
      await tester.tap(find.byKey(const Key('undoOnlineUpdate')));
      await tester.pumpAndSettle();
      expect((await readsOf(tester, db)).single.lastChapter, '106');
    },
  );

  testWidgets('a jump of more than 20 chapters is asked, then applied', (
    tester,
  ) async {
    final shares = FakeShareReceiver(
      initial: (text: '$_base/chapitre-140', subject: null),
    );
    final db = await pumpApp(
      tester,
      shareReceiver: shares,
      seed: (db) => seedRepo(db).save(
        seedRepo(db)
            .newRead(title: 'Solo Leveling')
            .copyWith(
              lastChapter: '105',
              urlPattern: 'lecture.example/manga/solo-leveling',
            ),
      ),
    );
    // Launched by the share: the question is on screen.
    expect(find.byKey(const Key('shareIssue')), findsOneWidget);
    expect(find.textContaining('plus de 20 chapitres'), findsOneWidget);
    expect((await readsOf(tester, db)).single.lastChapter, '105');

    await tester.tap(find.byKey(const Key('shareUpdate')));
    await tester.pumpAndSettle();
    expect((await readsOf(tester, db)).single.lastChapter, '140');
  });

  testWidgets('another site associated with an existing read is learnt', (
    tester,
  ) async {
    final shares = FakeShareReceiver();
    final db = await pumpApp(
      tester,
      shareReceiver: shares,
      seed: (db) => seedRepo(db).save(
        seedRepo(db).newRead(title: 'Solo Leveling').copyWith(lastChapter: '7'),
      ),
    );

    shares.share('https://autre.example/sl/ch-8');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shareTo-seeded')));
    await tester.pumpAndSettle();
    expect((await readsOf(tester, db)).single.urlPattern, 'autre.example/sl');

    shares.share('https://autre.example/sl/ch-9');
    await tester.pumpAndSettle();
    expect(find.text('Chapitre partagé'), findsNothing);
    expect((await readsOf(tester, db)).single.lastChapter, '9');
  });

  testWidgets('no number found: typed on the confirmation screen', (
    tester,
  ) async {
    final shares = FakeShareReceiver();
    final db = await pumpApp(tester, shareReceiver: shares);

    shares.share('https://s.example/lire/abc', subject: 'Tower of God');
    await tester.pumpAndSettle();
    expect(find.text('Numéro de chapitre introuvable : saisis-le.'), findsOne);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('shareChapter')),
        matching: find.byType(TextField),
      ),
      '12',
    );
    await tester.tap(find.byKey(const Key('shareCreate')));
    await tester.pumpAndSettle();
    final read = (await readsOf(tester, db)).single;
    expect(
      (read.title, read.lastChapter, read.urlPattern),
      ('Tower of God', '12', null),
    );
  });
}
