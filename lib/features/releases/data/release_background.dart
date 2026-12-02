import 'dart:io';

import 'package:dupe/core/database/database_provider.dart';
import 'package:dupe/core/logging/app_log.dart';
import 'package:dupe/core/logging/log_observer.dart';
import 'package:dupe/features/releases/data/release_checker.dart';
import 'package:dupe/features/releases/data/release_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:workmanager/workmanager.dart';

part 'release_background.g.dart';

/// New releases checked in the background on Android (WorkManager), even
/// with the app closed: the same `ReleaseChecker.runIfDue` as at start-up
/// (at most once every 20 hours, Wi-Fi when asked). Elsewhere: start-up only.
abstract interface class ReleaseBackground {
  /// Schedules the periodic check with [options], or cancels it when off.
  Future<void> schedule(ReleaseOptions options);
}

@Riverpod(keepAlive: true)
ReleaseBackground releaseBackground(Ref ref) =>
    defaultTargetPlatform == TargetPlatform.android
    ? WorkManagerReleaseBackground()
    : const NoReleaseBackground();

class NoReleaseBackground implements ReleaseBackground {
  const new();

  @override
  Future<void> schedule(ReleaseOptions options) async {}
}

class WorkManagerReleaseBackground implements ReleaseBackground {
  static const taskName = 'dupe-releases';
  bool _initialized = false;

  @override
  Future<void> schedule(ReleaseOptions options) async {
    final manager = Workmanager();
    if (!_initialized) {
      await manager.initialize(releaseTaskDispatcher);
      _initialized = true;
    }
    if (!options.enabled) return await manager.cancelByUniqueName(taskName);
    await manager.registerPeriodicTask(
      taskName,
      taskName,
      // Twice the daily check: one run skipped by the 20 h guard, the next
      // one checks (WorkManager may delay a run).
      frequency: const Duration(hours: 12),
      constraints: Constraints(
        networkType: options.wifiOnly
            ? NetworkType.unmetered
            : NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }
}

/// Entry point of the background engine started by WorkManager.
@pragma('vm:entry-point')
void releaseTaskDispatcher() {
  Workmanager().executeTask((_, _) async {
    File? log;
    try {
      final dir = await getApplicationSupportDirectory();
      log = File(p.join(dir.path, AppLog.backgroundFileName));
    } on Object catch (e) {
      appLog.warning('log', e);
    }
    return await runReleaseTask(logFile: log);
  });
}

/// The background check, with its own providers and database connection
/// (closed when done). Never fails the task: a failure is retried at the
/// next period. Its journal goes to [logFile] (never the app's file: two
/// engines would write it at once), shown by the app's Journal screen; the
/// outcome is kept for Settings ([BackgroundRun]). [overrides]: for tests.
Future<bool> runReleaseTask({
  List<Override> overrides = const [],
  File? logFile,
}) async {
  if (logFile != null) await appLog.attach(logFile);
  final container = ProviderContainer(
    overrides: overrides,
    observers: const [LogObserver()],
  );
  var outcome = BackgroundOutcome.failed;
  var found = 0;
  try {
    final checker = container.read(releaseCheckerProvider.notifier);
    final result = await checker.runIfDue();
    found = result ?? 0;
    outcome = switch (result) {
      null => BackgroundOutcome.skipped,
      _ when checker.lastFailed => BackgroundOutcome.failed,
      _ => BackgroundOutcome.checked,
    };
    if (result != null) appLog.info('releases', 'Background check: $found new');
  } on Object catch (e, stack) {
    appLog.error('releases', e, stack);
  }
  try {
    final run = BackgroundRun(container.read(clockProvider)(), outcome, found);
    await container
        .read(appSettingsStoreProvider)
        .set(BackgroundRun.key, '$run');
  } on Object catch (e) {
    appLog.warning('releases', e);
  } finally {
    container.dispose();
  }
  await appLog.flush();
  return true;
}

enum BackgroundOutcome {
  /// Checked: `found` new alerts.
  checked,

  /// Nothing to do: already checked today, off, or no allowed network.
  skipped,

  /// The check hit an error (in the journal).
  failed,
}

/// The last background run, shown in Settings → New releases.
@immutable
class BackgroundRun {
  const new(this.at, this.outcome, this.found);

  static const key = 'releases_background_last';

  final DateTime at;
  final BackgroundOutcome outcome;
  final int found;

  static BackgroundRun? tryParse(String? value) {
    final parts = value?.split('|');
    if (parts == null || parts.length != 3) return null;
    final at = DateTime.tryParse(parts[0]);
    final outcome = BackgroundOutcome.values.asNameMap()[parts[1]];
    final found = int.tryParse(parts[2]);
    if (at == null || outcome == null || found == null) return null;
    return BackgroundRun(at.toLocal(), outcome, found);
  }

  @override
  String toString() => '${at.toUtc().toIso8601String()}|${outcome.name}|$found';
}

@riverpod
Future<BackgroundRun?> releaseBackgroundLastRun(Ref ref) async =>
    BackgroundRun.tryParse(
      await ref.watch(appSettingsStoreProvider).get(BackgroundRun.key),
    );
