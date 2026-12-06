import 'package:dupe/core/metadata/series_lookup.dart';
import 'package:dupe/core/metadata/series_metadata.dart';
import 'package:dupe/features/collection/data/volume_count_check.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/collection/domain/volume_count.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_anilist.dart';

// Choice of a series total among the AniList answers (no widget).

Series series(String title, {String? original}) => Series(
  id: 's',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  type: CollectionType.manga,
  title: title,
  originalTitle: original,
);

SeriesMetadata result(String title, int? total) => SeriesMetadata(
  source: SeriesSource.anilist,
  sourceId: title,
  title: title,
  totalVolumes: total,
);

void main() {
  test('only an exact title with a total is proposed', () {
    final results = [result('One Piece Film', 1), result('One Piece', 107)];
    expect(matchSeriesTotal(series('One piece'), results)?.totalVolumes, 107);
    expect(matchSeriesTotal(series('Naruto'), results), isNull);
    expect(
      matchSeriesTotal(series('One Piece'), [result('One Piece', null)]),
      isNull,
    );
  });

  // Recette U-07 (2026-12-05): Everdark proposed with 6 volumes, 7 owned.
  test('a total below a volume already in the series is not proposed', () {
    final results = [result('One Piece', 107)];
    expect(
      matchSeriesTotal(series('One Piece'), results, atLeast: 107),
      isNotNull,
    );
    expect(
      matchSeriesTotal(series('One Piece'), results, atLeast: 108),
      isNull,
    );
  });

  test('checkVolumeCount skips a total below the highest volume', () async {
    final lookup = SeriesLookup(anilist: FakeAniList());
    Item volume(String number) => Item(
      id: number,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      type: CollectionType.manga,
      title: 'One Piece',
      volumeNumber: number,
    );
    final onePiece = series('One Piece');
    expect(
      (await checkVolumeCount(lookup, onePiece, items: [volume('107')]))?.total,
      107,
    );
    expect(
      await checkVolumeCount(
        lookup,
        onePiece,
        items: [volume('2'), volume('108'), volume('HS 200')],
      ),
      isNull,
    );
  });
}
