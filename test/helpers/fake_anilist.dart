import 'package:dupe/core/metadata/series_metadata.dart';

/// AniList answering "One Piece" with 107 volumes (Japanese edition).
class FakeAniList implements SeriesMetadataProvider {
  int calls = 0;

  @override
  SeriesSource get seriesSource => SeriesSource.anilist;

  @override
  Future<List<SeriesMetadata>> searchSeries(String query) async {
    calls++;
    return const [
      SeriesMetadata(
        source: SeriesSource.anilist,
        sourceId: '1',
        title: 'One Piece Film',
        totalVolumes: 1,
      ),
      SeriesMetadata(
        source: SeriesSource.anilist,
        sourceId: '30013',
        title: 'ONE PIECE',
        totalVolumes: 107,
      ),
    ];
  }
}
