import 'dart:async';

import 'package:dupe/app/error_text.dart';
import 'package:dupe/app/router.dart';
import 'package:dupe/app/widgets/form_helpers.dart';
import 'package:dupe/app/widgets/load_error_view.dart';
import 'package:dupe/app/widgets/placeholder_body.dart';
import 'package:dupe/features/online/data/chapter_source.dart';
import 'package:dupe/features/online/data/clipboard_offer.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:dupe/features/online/presentation/online_read_tile.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Series read online, last read first (PLAN_V6 phase 49); paused and
/// dropped ones below.
class OnlineReadsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.moreOnline),
        actions: const [_OnlineMenu()],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('addOnlineRead'),
        tooltip: l10n.onlineAdd,
        onPressed: () => context.go(AppRoutes.onlineReadNew),
        child: const Icon(Icons.add),
      ),
      body: switch (ref.watch(onlineReadsProvider)) {
        AsyncValue(:final error?) => LoadErrorView(error),
        AsyncValue(value: final reads?) when reads.isEmpty => PlaceholderBody(
          icon: Icons.chrome_reader_mode_outlined,
          title: l10n.onlineEmpty,
          message: l10n.onlineEmptyBody,
        ),
        AsyncValue(value: final reads?) => _ReadList(reads),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _ReadList extends StatelessWidget {
  const new(this.reads);

  final List<OnlineRead> reads;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    List<OnlineRead> only(Set<OnlineStatus> statuses) => [
      for (final r in reads)
        if (statuses.contains(r.status)) r,
    ];
    final paused = only({OnlineStatus.paused});
    final dropped = only({OnlineStatus.dropped});
    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final r in only({OnlineStatus.reading, OnlineStatus.caughtUp}))
          OnlineReadTile(r),
        if (paused.isNotEmpty) ListSectionHeader(l10n.onlineSectionPaused),
        for (final r in paused) OnlineReadTile(r),
        if (dropped.isNotEmpty) ListSectionHeader(l10n.onlineSectionDropped),
        for (final r in dropped) OnlineReadTile(r),
      ],
    );
  }
}

enum _Action { check, clipboard }

class _OnlineMenu extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final desktop = defaultTargetPlatform != TargetPlatform.android;
    final clipboard = ref.watch(clipboardOfferSettingProvider).value ?? false;
    return PopupMenuButton<_Action>(
      key: const Key('onlineMenu'),
      onSelected: (action) => switch (action) {
        _Action.check => unawaited(_check(context, ref)),
        _Action.clipboard => unawaited(
          ref
              .read(clipboardOfferSettingProvider.notifier)
              .set(value: !clipboard),
        ),
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _Action.check,
          child: Text(l10n.onlineCheckChapters),
        ),
        if (desktop)
          CheckedPopupMenuItem(
            value: _Action.clipboard,
            checked: clipboard,
            child: Text(l10n.onlineClipboardSetting),
          ),
      ],
    );
  }

  /// Chapters out, from MangaUpdates (asked only here, by the user).
  Future<void> _check(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final source = ref.read(chapterSourceProvider);
    if (source == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.onlineMangaUpdatesOff)),
      );
      return;
    }
    try {
      final checked = await checkLatestChapters(
        ref.read(onlineReadsRepositoryProvider),
        source,
      );
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.onlineCheckDone(checked))),
      );
    } on Object catch (e, stack) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.onlineCheckFailed(reportError(l10n, 'online', e, stack)),
          ),
        ),
      );
    }
  }
}
