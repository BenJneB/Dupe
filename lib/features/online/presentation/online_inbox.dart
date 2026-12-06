import 'dart:async';

import 'package:dupe/app/router.dart';
import 'package:dupe/core/logging/app_log.dart';
import 'package:dupe/features/online/data/clipboard_offer.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/data/share_receiver.dart';
import 'package:dupe/features/online/domain/chapter_share.dart';
import 'package:dupe/features/online/presentation/share_routing.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Chapters coming from outside (PLAN_V6 phase 49): pages shared to Dupe
/// (Android), and on PC the address copied in the clipboard, read only
/// when the app comes back to the foreground and the setting is on.
class OnlineInbox {
  new(this._ref, {required this.messenger, required this.l10n});

  final WidgetRef _ref;
  final ScaffoldMessengerState? Function() messenger;
  final AppLocalizations l10n;
  StreamSubscription<SharedText>? _shares;
  AppLifecycleListener? _lifecycle;

  /// The clipboard text already looked at: offered once only.
  String? _lastClipboard;

  Future<void> start() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      _lifecycle = AppLifecycleListener(
        onResume: () => unawaited(_clipboard()),
      );
    }
    final receiver = _ref.read(shareReceiverProvider);
    _shares = receiver.shares.listen((s) => unawaited(_open(s)));
    if (await receiver.initialShare() case final shared?) await _open(shared);
  }

  void dispose() {
    unawaited(_shares?.cancel());
    _lifecycle?.dispose();
  }

  Future<void> _open(SharedText shared) =>
      _openPage(parseChapterFromShare(shared.text, subject: shared.subject));

  Future<void> _openPage(SharedPage page) async {
    try {
      await openSharedPage(
        repo: _ref.read(onlineReadsRepositoryProvider),
        router: _ref.read(appRouterProvider),
        messenger: messenger(),
        l10n: l10n,
        page: page,
      );
    } on Object catch (e, stack) {
      appLog.error('online', e, stack);
    }
  }

  Future<void> _clipboard() async {
    try {
      if (!await _ref.read(clipboardOfferSettingProvider.future)) return;
      final text = await _ref.read(clipboardTextProvider)();
      if (text == null || text == _lastClipboard) return;
      _lastClipboard = text;
      final reads = await _ref.read(onlineReadsRepositoryProvider).getAll();
      final offer = clipboardOfferOf(text, reads);
      if (offer == null) return;
      messenger()
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              l10n.onlineClipboardOffer(offer.read.title, offer.page.chapter!),
            ),
            duration: const Duration(seconds: 10),
            persist: false,
            action: SnackBarAction(
              key: const Key('clipboardApply'),
              label: l10n.onlineClipboardApply,
              onPressed: () => unawaited(_openPage(offer.page)),
            ),
          ),
        );
    } on Object catch (e) {
      appLog.warning('online', e);
    }
  }
}
