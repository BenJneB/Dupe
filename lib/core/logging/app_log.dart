import 'dart:async';
import 'dart:io';

import 'package:dupe/core/logging/log_entry.dart';
import 'package:flutter/foundation.dart';

export 'package:dupe/core/logging/log_entry.dart';

/// Error journal kept on the device (PLAN_V2 phase 9): the last [capacity]
/// entries, in memory and, once [attach]ed, in a JSON-lines file. Shown in
/// About → Journal so problems can be copied and reported.
///
/// The Android background task (another engine) keeps its own file
/// ([backgroundFileName]): two engines never write the same file. The app
/// only reads it ([watchBackground]) and shows both, merged by date.
///
/// Never log secrets (passwords, tokens, API keys).
class AppLog {
  new({this.capacity = 500, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const fileName = 'dupe_log.jsonl';
  static const backgroundFileName = 'dupe_log_bg.jsonl';

  final int capacity;
  final DateTime Function() _now;
  final _entries = <LogEntry>[];
  final _secrets = <String>{};
  final _changes = StreamController<void>.broadcast();
  File? _file;
  var _fileLines = 0;
  Future<void> _writes = Future.value();
  File? _backgroundFile;
  var _background = const <LogEntry>[];

  /// Oldest first, background task entries included (last [capacity]).
  List<LogEntry> get entries {
    if (_background.isEmpty) return List.unmodifiable(_entries);
    final all = _mergeByDate(_entries, _background);
    return List.unmodifiable(
      all.length > capacity ? all.sublist(all.length - capacity) : all,
    );
  }

  Stream<void> get changes => _changes.stream;

  /// Never write [secret] (an API key…) in the journal: it is replaced by
  /// `***` in every later entry. Too short values are ignored (they would
  /// mask ordinary words).
  void hideSecret(String secret) {
    if (secret.length >= 8) _secrets.add(secret);
  }

  /// URL parameters that carry keys, whatever their value.
  static final _keyParameter = RegExp(
    r'((?:api_key|apikey|key|token|access_token)=)[^&\s"]+',
    caseSensitive: false,
  );

  String _redact(String message) {
    var text = message;
    for (final secret in _secrets) {
      text = text.replaceAll(secret, '***');
    }
    return text.replaceAllMapped(_keyParameter, (m) => '${m[1]}***');
  }

  void info(String source, String message) =>
      _add(LogLevel.info, source, message);

  void warning(String source, Object error) =>
      _add(LogLevel.warning, source, '$error');

  void error(String source, Object error, [StackTrace? stack]) {
    final trace = stack == null
        ? ''
        : '\n${stack.toString().split('\n').take(8).join('\n')}';
    _add(LogLevel.error, source, '$error$trace');
  }

  void _add(LogLevel level, String source, String message) {
    final entry = LogEntry(_now(), level, source, _redact(message));
    if (_echo) debugPrint('$entry');
    _entries.add(entry);
    if (_entries.length > capacity) _entries.removeAt(0);
    _changes.add(null);
    final file = _file;
    if (file == null) return;
    _queue(() async {
      if (++_fileLines > capacity * 2) {
        await _rewrite(file);
      } else {
        await file.writeAsString(
          '${entry.toJsonLine()}\n',
          mode: FileMode.append,
          flush: true,
        );
      }
    });
  }

  /// Loads the previous entries from [file] and appends new ones to it.
  Future<void> attach(File file) async {
    try {
      if (file.existsSync()) {
        final previous = [
          for (final line in await file.readAsLines()) ?LogEntry.tryParse(line),
        ];
        _entries.insertAll(0, previous);
        if (_entries.length > capacity) {
          _entries.removeRange(0, _entries.length - capacity);
        }
        _changes.add(null);
      }
      await _rewrite(file);
      _file = file;
    } on Object catch (e) {
      // The journal must never break the app: memory only.
      if (_echo) debugPrint('Log file unavailable: $e');
    }
  }

  /// Shows the entries the background task wrote in [file] (null: stops).
  /// Read again by [reloadBackground]; never written here, except emptied
  /// by [clear].
  Future<void> watchBackground(File? file) async {
    _backgroundFile = file;
    _background = const [];
    await reloadBackground();
  }

  /// Reads the background task's file again (it may have run meanwhile).
  Future<void> reloadBackground() async {
    final file = _backgroundFile;
    try {
      _background = file != null && file.existsSync()
          ? [
              for (final line in await file.readAsLines())
                ?LogEntry.tryParse(line)?.asBackground(),
            ]
          : const [];
    } on Object catch (e) {
      if (_echo) debugPrint('Background log unavailable: $e');
    }
    _changes.add(null);
  }

  Future<void> clear() async {
    _entries.clear();
    _background = const [];
    _changes.add(null);
    var queued = false;
    if (_file case final file?) {
      _queue(() => _rewrite(file));
      queued = true;
    }
    if (_backgroundFile case final file? when file.existsSync()) {
      _queue(() => file.writeAsString('', flush: true));
      queued = true;
    }
    // Only when written: [_writes] may come from another zone (tests).
    if (queued) await _writes;
  }

  /// Waits for pending file writes (the background task, before it ends).
  Future<void> flush() => _writes;

  /// Plain text, oldest first, for copying or sharing.
  String export() => entries.join('\n');

  Future<void> _rewrite(File file) async {
    await file.parent.create(recursive: true);
    await file.writeAsString(
      _entries.map((e) => '${e.toJsonLine()}\n').join(),
      flush: true,
    );
    _fileLines = _entries.length;
  }

  void _queue(Future<void> Function() write) {
    _writes = _writes.then((_) => write()).catchError((Object e) {
      if (_echo) debugPrint('Log write failed: $e');
    });
  }
}

/// Merges two lists sorted oldest first, keeping each one's order.
List<LogEntry> _mergeByDate(List<LogEntry> a, List<LogEntry> b) {
  final merged = <LogEntry>[];
  var i = 0;
  var j = 0;
  while (i < a.length || j < b.length) {
    final takeA = j >= b.length || (i < a.length && !b[j].at.isBefore(a[i].at));
    merged.add(takeA ? a[i++] : b[j++]);
  }
  return merged;
}

/// Debug runs print the journal to the console; tests don't (noise).
final bool _echo =
    kDebugMode && !Platform.environment.containsKey('FLUTTER_TEST');

/// The app's journal. A global (not a provider) so that any layer can log,
/// including code running before Riverpod or outside it.
final appLog = AppLog();
