import 'package:dupe/features/online/domain/online_read.dart';

/// Why a shared chapter is not applied without asking.
enum ShareIssue {
  /// No number in the address nor the title.
  noChapter,

  /// Before the last chapter read.
  backwards,

  /// More than [maxJump] chapters after the last one read.
  bigJump,
}

/// Beyond this jump, a shared chapter is checked with the user.
const maxJump = 20;

/// Null when [to] can follow [from] without a question.
ShareIssue? checkAdvance(String? from, String? to) {
  final next = chapterValue(to);
  if (next == null) return ShareIssue.noChapter;
  final last = chapterValue(from);
  if (last == null) return null;
  if (next < last) return ShareIssue.backwards;
  if (next - last > maxJump) return ShareIssue.bigJump;
  return null;
}

/// "105.5" → 105.5 (a comma is accepted); null when not a number.
double? chapterValue(String? chapter) =>
    double.tryParse((chapter ?? '').trim().replaceAll(',', '.'));

/// A typed chapter, normalized ("105,5" → "105.5"); null when blank.
String? chapterInput(String text) {
  final chapter = text.trim().replaceAll(',', '.');
  return chapter.isEmpty ? null : chapter;
}

/// The chapter after [chapter]: "105" and "105.5" → "106"; "1" with none.
String nextChapter(String? chapter) {
  final value = chapterValue(chapter);
  return value == null ? '1' : '${value.floor() + 1}';
}

/// Chapters out but not read yet (MangaUpdates), or null if unknown.
int? chaptersBehind(OnlineRead read) {
  final latest = chapterValue(read.latestChapter);
  if (latest == null) return null;
  final last = chapterValue(read.lastChapter) ?? 0;
  final behind = latest.floor() - last.floor();
  return behind > 0 ? behind : 0;
}

/// The read whose learnt pattern is [pattern], if any.
OnlineRead? readOfPattern(Iterable<OnlineRead> reads, String? pattern) {
  if (pattern == null) return null;
  for (final r in reads) {
    if (r.urlPattern == pattern) return r;
  }
  return null;
}
