import 'dart:async';

import 'package:dupe/app/router.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/data/share_handling.dart';
import 'package:dupe/features/online/domain/chapter_share.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a shared [page] (Android share, PC clipboard): a known series at
/// its next chapter is updated at once, with "Annuler"; anything else opens
/// the confirmation screen.
Future<void> openSharedPage({
  required OnlineReadsRepository repo,
  required GoRouter router,
  required ScaffoldMessengerState? messenger,
  required AppLocalizations l10n,
  required SharedPage page,
}) async {
  switch (await handleSharedPage(repo, page)) {
    case ShareApplied(:final before, :final after):
      showReadUpdated(messenger, l10n, repo, before: before, after: after);
    case final ShareToConfirm request:
      router.go(AppRoutes.onlineShare, extra: request);
  }
}

/// "« Titre » : chapitre 106", undone by writing [before] back.
void showReadUpdated(
  ScaffoldMessengerState? messenger,
  AppLocalizations l10n,
  OnlineReadsRepository repo, {
  required OnlineRead before,
  required OnlineRead after,
}) => messenger
  ?..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(l10n.onlineUpdated(after.title, after.lastChapter ?? '')),
      duration: const Duration(seconds: 8),
      persist: false,
      action: SnackBarAction(
        key: const Key('undoOnlineUpdate'),
        label: l10n.undo,
        onPressed: () => unawaited(repo.save(before)),
      ),
    ),
  );
