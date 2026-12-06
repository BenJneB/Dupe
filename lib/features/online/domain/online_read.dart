import 'package:dupe/core/utils/db_enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'online_read.freezed.dart';

/// What is read online (PLAN_V6 phase 49).
enum OnlineKind implements DbEnum {
  manga('manga'),
  manhwa('manhwa'),
  manhua('manhua'),
  webtoon('webtoon');

  new(this.dbValue);

  @override
  final String dbValue;
}

enum OnlineStatus implements DbEnum {
  reading('reading'),

  /// Read up to the last chapter out.
  caughtUp('caught_up'),
  paused('paused'),
  dropped('dropped');

  new(this.dbValue);

  @override
  final String dbValue;
}

/// A series read online, outside the collection (no ISBN, price, loan or
/// volume), synced. Only the addresses the user shared are kept.
@freezed
abstract class OnlineRead with _$OnlineRead {
  const factory({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String title,
    @Default(OnlineKind.manga) OnlineKind kind,

    /// Last chapter read, as a decimal text ("105", "105.5").
    String? lastChapter,

    /// When [lastChapter] was read.
    DateTime? readAt,
    @Default(OnlineStatus.reading) OnlineStatus status,

    /// Address of the last chapter shared: "Reprendre" opens it.
    String? lastUrl,

    /// Series part of the shared addresses (`seriesPatternOf`): a page
    /// shared later with the same pattern updates this read.
    String? urlPattern,
    String? anilistId,
    String? mangaUpdatesId,

    /// Last chapter out according to MangaUpdates (when checked).
    String? latestChapter,

    /// Same series in the collection, if any.
    String? seriesId,
    String? notes,
    String? userId,
    DateTime? deletedAt,
    @Default(true) bool syncPending,
  }) = _OnlineRead;
}
