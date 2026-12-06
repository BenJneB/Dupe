import 'package:dupe/features/online/domain/chapter_rules.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';

extension OnlineKindLabel on OnlineKind {
  String label(AppLocalizations l10n) => switch (this) {
    OnlineKind.manga => l10n.onlineKindManga,
    OnlineKind.manhwa => l10n.onlineKindManhwa,
    OnlineKind.manhua => l10n.onlineKindManhua,
    OnlineKind.webtoon => l10n.onlineKindWebtoon,
  };
}

extension OnlineStatusLabel on OnlineStatus {
  String label(AppLocalizations l10n) => switch (this) {
    OnlineStatus.reading => l10n.onlineStatusReading,
    OnlineStatus.caughtUp => l10n.onlineStatusCaughtUp,
    OnlineStatus.paused => l10n.onlineStatusPaused,
    OnlineStatus.dropped => l10n.onlineStatusDropped,
  };
}

/// "Chapitre 105" or "Aucun chapitre lu".
String chapterLabel(AppLocalizations l10n, String? chapter) =>
    chapter == null ? l10n.onlineNoChapter : l10n.onlineChapter(chapter);

/// Why the shared chapter is asked about.
String shareIssueText(
  AppLocalizations l10n,
  ShareIssue issue, {
  required String? chapter,
  required String? last,
}) => switch (issue) {
  ShareIssue.noChapter => l10n.onlineShareNoChapter,
  ShareIssue.backwards => l10n.onlineShareBackwards(chapter ?? '', last ?? ''),
  ShareIssue.bigJump => l10n.onlineShareBigJump(chapter ?? '', last ?? ''),
};

/// A read's title is required.
String? readTitleError(AppLocalizations l10n, String? title) =>
    (title ?? '').trim().isEmpty ? l10n.onlineTitleRequired : null;

/// A chapter is blank or a number.
String? chapterError(AppLocalizations l10n, String? chapter) {
  final input = chapterInput(chapter ?? '');
  return input == null || chapterValue(input) != null
      ? null
      : l10n.onlineChapterInvalid;
}
