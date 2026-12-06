import 'package:dupe/core/database/database_provider.dart';
import 'package:dupe/features/online/domain/chapter_rules.dart';
import 'package:dupe/features/online/domain/chapter_share.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clipboard_offer.g.dart';

/// PC: offer the address copied in the clipboard when the app comes back
/// to the foreground (PLAN_V6 phase 49). Off by default; the clipboard is
/// never read in the background.
@Riverpod(keepAlive: true)
class ClipboardOfferSetting extends _$ClipboardOfferSetting {
  static const key = 'online_clipboard_offer';

  @override
  Future<bool> build() =>
      ref.watch(appSettingsStoreProvider).getBool(key, orElse: false);

  Future<void> set({required bool value}) async {
    await ref.read(appSettingsStoreProvider).setBool(key, value: value);
    state = AsyncData(value);
  }
}

/// Text of the clipboard. Overridden in tests.
@Riverpod(keepAlive: true)
Future<String?> Function() clipboardText(Ref ref) =>
    () async => (await Clipboard.getData(Clipboard.kTextPlain))?.text;

/// The read [text] would update: an address of a known series whose
/// chapter is not the last one read. Null otherwise.
({OnlineRead read, SharedPage page})? clipboardOfferOf(
  String? text,
  List<OnlineRead> reads,
) {
  if (text == null || text.length > 2000) return null;
  final page = parseChapterFromShare(text.trim());
  if (page.url == null || page.chapter == null) return null;
  final read = readOfPattern(reads, page.pattern);
  if (read == null) return null;
  if (chapterValue(page.chapter) == chapterValue(read.lastChapter)) {
    return null;
  }
  return (read: read, page: page);
}
