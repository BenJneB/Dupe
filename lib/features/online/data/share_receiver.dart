import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'share_receiver.g.dart';

/// Text shared to Dupe (Android "Partager"): the address, and the page
/// title when the browser gives it.
typedef SharedText = ({String text, String? subject});

/// Pages shared to Dupe from another app (PLAN_V6 phase 49).
abstract interface class ShareReceiver {
  /// Share that launched the app (it was closed), or null.
  Future<SharedText?> initialShare();

  /// Shares received while the app runs.
  Stream<SharedText> get shares;
}

/// Android: `MainActivity` keeps the last share and says when one comes;
/// it is then taken over the channel `dev.dupe.dupe/share`.
class AndroidShareReceiver implements ShareReceiver {
  new() {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'shared') return;
      if (await _take() case final shared?) _shares.add(shared);
    });
  }

  static const _channel = MethodChannel('dev.dupe.dupe/share');
  final _shares = StreamController<SharedText>.broadcast();

  Future<SharedText?> _take() async {
    final raw = await _channel.invokeMapMethod<String, String?>('take');
    final text = raw?['text'];
    if (text == null || text.trim().isEmpty) return null;
    return (text: text, subject: raw?['subject']);
  }

  @override
  Future<SharedText?> initialShare() => _take();

  @override
  Stream<SharedText> get shares => _shares.stream;
}

/// Linux and Windows: no share target.
class NoShareReceiver implements ShareReceiver {
  const new();

  @override
  Future<SharedText?> initialShare() async => null;

  @override
  Stream<SharedText> get shares => const Stream.empty();
}

/// Overridden in tests (no platform channel).
@Riverpod(keepAlive: true)
ShareReceiver shareReceiver(Ref ref) =>
    defaultTargetPlatform == TargetPlatform.android
    ? AndroidShareReceiver()
    : const NoShareReceiver();
