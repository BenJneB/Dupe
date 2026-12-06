import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/database/local_stores.dart';
import 'package:dupe/core/metadata/series_metadata.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_online.dart';
import '../../../helpers/scan_helpers.dart';
import '../../../helpers/screen_helpers.dart';

OnlineReadsRepository _repo(AppDatabase db) => OnlineReadsRepository(
  db,
  now: () => DateTime.utc(2026, 12, 6),
  newId: () => 'orv',
);

Future<void> _seedOrv(AppDatabase db) => _repo(db).save(
  _repo(db)
      .newRead(title: 'Omniscient Reader', kind: OnlineKind.manhwa)
      .copyWith(
        lastChapter: '300',
        lastUrl: 'https://s.example/orv/chapter-300',
        urlPattern: 's.example/orv',
        mangaUpdatesId: '50369844984',
      ),
);

Future<OnlineRead> _stored(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => db.select(db.onlineReadsTable).getSingle()))!;

Finder _field(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

void main() {
  testWidgets('Plus → Lectures en ligne, +1 with Annuler', (tester) async {
    final db = await pumpApp(tester, seed: _seedOrv);
    await goTo(tester, AppRoutes.more);
    await tester.tap(find.byKey(const Key('moreOnline')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chapitre 300'), findsOneWidget);
    // Its own "+" button: no scan button over it.
    expect(find.byKey(const Key('scanFab')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('plusOne-orv')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chapitre 301'), findsOneWidget);
    expect((await _stored(tester, db)).lastChapter, '301');

    await tester.tap(find.byKey(const Key('undoOnlineUpdate')));
    await tester.pumpAndSettle();
    expect((await _stored(tester, db)).lastChapter, '300');
  });

  testWidgets('chapters out from MangaUpdates: chapters behind', (
    tester,
  ) async {
    final source = FakeChapterSource(latest: {'50369844984': '318'});
    await pumpApp(tester, seed: _seedOrv, chapterSource: source);
    await goTo(tester, AppRoutes.onlineReads);

    await tester.tap(find.byKey(const Key('onlineMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vérifier les chapitres parus'));
    await tester.pumpAndSettle();
    expect(find.text('1 lecture vérifiée'), findsOneWidget);
    expect(find.textContaining('18 chapitres de retard'), findsOneWidget);
  });

  testWidgets('new read linked to MangaUpdates and to a collection series', (
    tester,
  ) async {
    late String seriesId;
    final db = await pumpApp(
      tester,
      chapterSource: FakeChapterSource(
        series: [
          const SeriesMetadata(
            source: SeriesSource.mangaUpdates,
            sourceId: '42',
            title: 'Dandadan',
          ),
        ],
      ),
      seed: (db) async {
        final repo = repoOf(db);
        final series = repo
            .newSeries(CollectionType.manga)
            .copyWith(title: 'Dandadan');
        seriesId = series.id;
        await repo.saveSeries(series);
      },
    );
    await goTo(tester, AppRoutes.onlineReads);
    expect(find.text('Aucune lecture en ligne'), findsOneWidget);
    await tester.tap(find.byKey(const Key('addOnlineRead')));
    await tester.pumpAndSettle();
    await tester.enterText(_field('onlineTitle'), 'Dandadan');
    await tester.enterText(_field('onlineChapter'), '12,5');

    await tester.tap(find.byKey(const Key('onlineMangaUpdates')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Dandadan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onlineSeries')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Dandadan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveOnlineRead')));
    await tester.pumpAndSettle();

    final read = await _stored(tester, db);
    expect(
      (read.title, read.lastChapter, read.mangaUpdatesId, read.seriesId),
      ('Dandadan', '12.5', '42', seriesId),
    );
    // The series sheet shows how far it is read online.
    await goTo(tester, AppRoutes.series(CollectionType.manga, seriesId));
    expect(find.text('Lu en ligne : chapitre 12.5'), findsOneWidget);
  });

  testWidgets('deleted with Annuler', (tester) async {
    final db = await pumpApp(tester, seed: _seedOrv);
    await goTo(tester, AppRoutes.onlineRead('orv'));
    await tester.tap(find.byKey(const Key('deleteOnlineRead')));
    await tester.pumpAndSettle();
    expect(find.text('Aucune lecture en ligne'), findsOneWidget);
    expect((await _stored(tester, db)).deletedAt, isNotNull);

    await tester.tap(find.byKey(const Key('undoDelete')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chapitre 300'), findsOneWidget);
  });

  testWidgets('PC: back to the foreground, the copied address is offered', (
    tester,
  ) async {
    final db = await pumpApp(
      tester,
      seed: (db) async {
        await _seedOrv(db);
        await AppSettingsStore(db)
            .setBool('online_clipboard_offer', value: true);
      },
      clipboard: 'https://s.example/orv/chapter-301',
    );
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(
      find.text('Presse-papiers : « Omniscient Reader », chapitre 301'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('clipboardApply')));
    await tester.pumpAndSettle();
    expect((await _stored(tester, db)).lastChapter, '301');
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('PC: nothing offered while the setting is off (default)', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: _seedOrv,
      clipboard: 'https://s.example/orv/chapter-301',
    );
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.textContaining('Presse-papiers'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}
