import 'package:dupe/features/collection/data/type_move.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/releases/data/releases_repository.dart';
import 'package:dupe/features/releases/domain/release_alert.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_repositories.dart';

/// "Changer d'onglet": a BD filed as a manga by the sources.
void main() {
  late TestEnv env;
  late ReleasesRepository releases;
  setUp(() {
    env = TestEnv();
    releases = ReleasesRepository(env.db, now: () => env.now, newId: () => 'a');
  });
  tearDown(() => env.dispose());

  Future<Series> seriesWithVolumes(CollectionType type, String title) async {
    final repo = env.repo;
    final series = repo.newSeries(type).copyWith(title: title);
    await repo.saveSeries(series);
    await repo.addVolumeRange(series, from: 1, to: 2);
    return series;
  }

  test('a series moves with its volumes and its release alerts', () async {
    final series = await seriesWithVolumes(CollectionType.manga, 'Blacksad');
    await releases.addIfNew(
      ReleaseAlert(
        id: '',
        createdAt: DateTime(0),
        updatedAt: DateTime(0),
        key: 'k',
        kind: AlertKind.serie,
        type: CollectionType.manga,
        title: 'Blacksad',
        seriesId: series.id,
        volumeNumber: '3',
      ),
    );

    final moved = await env.repo.moveSeries(
      series,
      CollectionType.bd,
      releases,
    );

    expect(moved.id, series.id);
    expect((await env.repo.getSeries(series.id))!.type, CollectionType.bd);
    final items = await env.repo.listSeriesItems(series.id);
    expect(items.map((i) => i.type), [CollectionType.bd, CollectionType.bd]);
    expect(items.every((i) => i.syncPending), isTrue);
    final alert = (await env.db.select(env.db.releaseAlertsTable).get()).single;
    expect(alert.type, CollectionType.bd);
  });

  test('it joins the series of the same title in the new tab', () async {
    final manga = await seriesWithVolumes(CollectionType.manga, 'Blacksad');
    final bd = env.repo
        .newSeries(CollectionType.bd)
        .copyWith(title: 'blacksad');
    await env.repo.saveSeries(bd);

    final moved = await env.repo.moveSeries(manga, CollectionType.bd, releases);

    expect(moved.id, bd.id);
    expect(await env.repo.isSeriesDeleted(manga.id), isTrue);
    final items = await env.repo.listSeriesItems(bd.id);
    expect(items, hasLength(2));
    // The volumes take the title of the series they joined.
    expect(items.map((i) => i.title).toSet(), {'blacksad'});
  });

  test('a standalone book changes tab alone', () async {
    final item = env.repo.newItem(CollectionType.livre).copyWith(title: 'Maus');
    await env.repo.saveItem(item);

    await env.repo.moveItem(item, CollectionType.bd);

    expect((await env.repo.getItem(item.id))!.type, CollectionType.bd);
  });
}
