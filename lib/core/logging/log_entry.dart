import 'dart:convert';

import 'package:flutter/foundation.dart';

enum LogLevel { info, warning, error }

@immutable
class LogEntry {
  const new(
    this.at,
    this.level,
    this.source,
    this.message, {
    this.background = false,
  });

  final DateTime at;
  final LogLevel level;

  /// Written by the Android background task (its own file), not the app.
  final bool background;

  /// Short area name: `sync`, `bnf`, `backup`…
  final String source;
  final String message;

  String toJsonLine() => jsonEncode({
    't': at.toUtc().toIso8601String(),
    'l': level.name,
    's': source,
    'm': message,
  });

  LogEntry asBackground() =>
      LogEntry(at, level, source, message, background: true);

  static LogEntry? tryParse(String line) {
    try {
      final m = jsonDecode(line) as Map<String, dynamic>;
      return LogEntry(
        DateTime.parse(m['t'] as String).toLocal(),
        LogLevel.values.byName(m['l'] as String),
        m['s'] as String,
        m['m'] as String,
      );
    } on Object {
      return null;
    }
  }

  @override
  String toString() =>
      '${at.toIso8601String()} ${level.name.toUpperCase()} '
      '[$source${background ? ', background' : ''}] $message';
}
