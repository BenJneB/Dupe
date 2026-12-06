import 'dart:async';

import 'package:dupe/app/router.dart';
import 'package:dupe/core/utils/formatters.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/domain/chapter_rules.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:dupe/features/online/presentation/online_labels.dart';
import 'package:dupe/features/online/presentation/share_routing.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// One read: chapter, date, late chapters; "Reprendre" and "+1 chapitre".
class OnlineReadTile extends ConsumerWidget {
  const new(this.read, {super.key});

  final OnlineRead read;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final behind = chaptersBehind(read) ?? 0;
    final url = resumeUri(read);
    return ListTile(
      key: ValueKey('online-${read.id}'),
      title: Text(read.title),
      subtitle: Text(
        [
          read.kind.label(l10n),
          chapterLabel(l10n, read.lastChapter),
          if (read.readAt case final at?)
            l10n.onlineReadOn(Formatters.date(at.toLocal(), l10n.localeName)),
          if (behind > 0) l10n.onlineBehind(behind),
          if (read.status == OnlineStatus.caughtUp) read.status.label(l10n),
        ].join(' · '),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (url != null)
            IconButton(
              key: ValueKey('resume-${read.id}'),
              tooltip: l10n.onlineResume,
              icon: const Icon(Icons.open_in_new),
              onPressed: () => unawaited(_resume(context, url)),
            ),
          IconButton(
            key: ValueKey('plusOne-${read.id}'),
            tooltip: l10n.onlinePlusOne,
            icon: const Icon(Icons.exposure_plus_1),
            onPressed: () => unawaited(_plusOne(context, ref)),
          ),
        ],
      ),
      onTap: () => context.go(AppRoutes.onlineRead(read.id)),
    );
  }

  Future<void> _plusOne(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(onlineReadsRepositoryProvider);
    final after = await repo.plusOne(read);
    showReadUpdated(messenger, l10n, repo, before: read, after: after);
  }

  Future<void> _resume(BuildContext context, Uri url) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.onlineResumeFailed)));
    }
  }
}

/// The last address shared, if it is a web page (it may come from another
/// device through the sync: nothing else is opened).
Uri? resumeUri(OnlineRead read) {
  final url = Uri.tryParse(read.lastUrl ?? '');
  return url != null && (url.isScheme('http') || url.isScheme('https'))
      ? url
      : null;
}
