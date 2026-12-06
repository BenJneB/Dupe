import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/domain/chapter_rules.dart';
import 'package:dupe/features/online/domain/chapter_share.dart';
import 'package:dupe/features/online/domain/online_read.dart';

/// What a shared page did.
sealed class ShareOutcome;

/// A known address, next chapter: the read was updated ([before]: undo).
final class ShareApplied implements ShareOutcome {
  const new({required this.before, required this.after});

  final OnlineRead before;
  final OnlineRead after;
}

/// The user must choose: unknown address ([match] null: new read or
/// existing one), or a chapter to check ([issue]).
final class ShareToConfirm implements ShareOutcome {
  const new({required this.page, this.match, this.issue});

  final SharedPage page;
  final OnlineRead? match;
  final ShareIssue? issue;
}

/// Applies [page] at once when its address is known and its chapter
/// follows the last one read (PLAN_V6 phase 49).
Future<ShareOutcome> handleSharedPage(
  OnlineReadsRepository repo,
  SharedPage page,
) async {
  final match = readOfPattern(await repo.getAll(), page.pattern);
  if (match == null) {
    return ShareToConfirm(
      page: page,
      issue: page.chapter == null ? ShareIssue.noChapter : null,
    );
  }
  final issue = checkAdvance(match.lastChapter, page.chapter);
  if (issue != null) {
    return ShareToConfirm(page: page, match: match, issue: issue);
  }
  final after = await repo.advance(match, chapter: page.chapter, url: page.url);
  return ShareApplied(before: match, after: after);
}

/// The user's choice on the confirmation screen: [read] (an existing read,
/// or a new one not saved yet) at [chapter]; the address pattern is learnt.
Future<OnlineRead> applySharedPage(
  OnlineReadsRepository repo,
  SharedPage page,
  OnlineRead read, {
  required String? chapter,
}) =>
    repo.advance(read, chapter: chapter, url: page.url, pattern: page.pattern);
