import 'dart:async';

import 'package:dupe/core/metadata/series_metadata.dart';
import 'package:dupe/features/online/data/chapter_source.dart';
import 'package:dupe/features/online/data/share_receiver.dart';

/// Pages shared to Dupe, without the Android channel.
class FakeShareReceiver implements ShareReceiver {
  new({this.initial});

  /// Share that "launched" the app.
  final SharedText? initial;
  final _shares = StreamController<SharedText>.broadcast();

  /// A page shared while the app runs.
  void share(String text, {String? subject}) =>
      _shares.add((text: text, subject: subject));

  @override
  Future<SharedText?> initialShare() async => initial;

  @override
  Stream<SharedText> get shares => _shares.stream;
}

/// MangaUpdates without the network: [series] found by any search,
/// [latest] chapters out by id.
class FakeChapterSource implements ChapterSource {
  new({this.series = const [], this.latest = const {}});

  final List<SeriesMetadata> series;
  final Map<String, String> latest;
  final asked = <String>[];

  @override
  Future<List<SeriesMetadata>> search(String query) async => series;

  @override
  Future<String?> latestChapter(String id) async {
    asked.add(id);
    return latest[id];
  }
}
