import 'dart:async';

import 'package:dupe/app/app_links.dart';
import 'package:dupe/app/keyboard/keyboard_shortcuts.dart';
import 'package:dupe/app/router.dart';
import 'package:dupe/app/theme.dart';
import 'package:dupe/core/logging/app_log.dart';
import 'package:dupe/core/notifications/notification_taps.dart';
import 'package:dupe/core/sync/sync_controller.dart';
import 'package:dupe/features/backup/data/auto_backups.dart';
import 'package:dupe/features/backup/data/backup_check.dart';
import 'package:dupe/features/collection/data/completed_series.dart';
import 'package:dupe/features/covers/data/cover_prefetch.dart';
import 'package:dupe/features/home_widget/data/home_screen_widget.dart';
import 'package:dupe/features/home_widget/data/home_widget_updater.dart';
import 'package:dupe/features/loans/data/loan_actions.dart';
import 'package:dupe/features/online/presentation/online_inbox.dart';
import 'package:dupe/features/releases/data/release_checker.dart';
import 'package:dupe/features/releases/data/release_settings.dart';
import 'package:dupe/features/scan/data/app_shortcuts.dart';
import 'package:dupe/features/settings/data/theme_mode_provider.dart';
import 'package:dupe/features/updates/data/update_checker.dart';
import 'package:dupe/features/updates/presentation/update_notice.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Messages shown outside a screen (new version at start-up).
final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

class DupeApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DupeApp> createState() => _DupeAppState();
}

class _DupeAppState extends ConsumerState<DupeApp> {
  @override
  void initState() {
    super.initState();
    // Starts the sync (restores the session, then syncs if signed in).
    ref.read(syncControllerProvider);
    // Overdue loans, once a day (on Android, for those no reminder covers).
    _inBackground(
      'loans',
      ref.read(loanActionsProvider).notifyOverdueOnStartup,
    );
    // Android: loan reminders scheduled again (reinstall, other device).
    _inBackground('loans', ref.read(loanActionsProvider).syncReminders);
    _inBackground('backup', _weeklyBackup);
    _inBackground('update', _checkForUpdate);
    // New releases of the followed series and authors, once a day.
    _inBackground(
      'releases',
      ref.read(releaseCheckerProvider.notifier).runIfDue,
    );
    // Android: the same check in the background, app closed (WorkManager).
    _inBackground(
      'releases',
      ref.read(releaseSettingsProvider.notifier).scheduleBackground,
    );
    // "Série complète !" when an addition here completes a series.
    ref.listenManual(completedSeriesNewsProvider, (_, next) {
      final messenger = rootMessengerKey.currentState;
      if (next.value case final titles? when messenger != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              titles.length == 1
                  ? _l10n.seriesCompleted(titles.single)
                  : _l10n.seriesCompletedMany(titles.length),
            ),
          ),
        );
      }
    });
    // Covers downloaded for offline use (Wi-Fi only by default).
    _inBackground('covers', ref.read(coverPrefetchProvider.notifier).start);
    // Long press on the icon → store-mode scan (Android).
    _inBackground(
      'shortcuts',
      () => ref
          .read(appShortcutsProvider)
          .setUp(scanTitle: _l10n.scan, onScan: () => _open(AppLinks.scan)),
    );
    // Home-screen widget (Android): its "Scanner" button, and its counters.
    _inBackground('widget', _listenToHomeWidget);
    // Touched notification (new releases, loans): opens its screen.
    _inBackground('notifications', _listenToNotifications);
    // Chapter read online: shared page (Android), clipboard (PC, opt-in).
    _inBackground('online', _inbox.start);
    if (defaultTargetPlatform == TargetPlatform.android) {
      ref.read(homeWidgetUpdaterProvider);
    }
  }

  StreamSubscription<Uri?>? _widgetTaps;
  StreamSubscription<Uri>? _notificationTaps;
  late final _inbox = OnlineInbox(
    ref,
    messenger: () => rootMessengerKey.currentState,
    l10n: _l10n,
  );

  @override
  void dispose() {
    unawaited(_widgetTaps?.cancel());
    unawaited(_notificationTaps?.cancel());
    _inbox.dispose();
    super.dispose();
  }

  /// Same routing for the widget, the shortcut and the notifications.
  void _open(Uri? link) => openAppLink(ref.read(appRouterProvider), link);

  Future<void> _listenToHomeWidget() async {
    final widget = ref.read(homeScreenWidgetProvider);
    _open(await widget.initialLaunch());
    _widgetTaps = widget.taps.listen(_open);
  }

  Future<void> _listenToNotifications() async {
    final notifications = ref.read(notificationTapsProvider);
    _notificationTaps = notifications.taps.listen(_open);
    _open(await notifications.initialLaunch());
  }

  /// No context needed: the app is French only.
  AppLocalizations get _l10n => lookupAppLocalizations(const Locale('fr'));

  /// Start-up task that must neither delay nor break the app: a failure is
  /// only recorded in the journal.
  void _inBackground(String source, Future<Object?> Function() task) =>
      unawaited(
        task().then<void>(
          (_) {},
          onError: (Object e, StackTrace _) => appLog.warning(source, e),
        ),
      );

  /// A weekly backup that cannot be read back is not kept: said once, the
  /// previous backups stay (PLAN_V5 phase 40).
  Future<void> _weeklyBackup() async {
    try {
      await ref.read(autoBackupsProvider).weeklyIfDue();
    } on BackupVerifyException {
      rootMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(_l10n.weeklyBackupFailed)),
      );
      rethrow;
    }
  }

  /// Release builds only: debug runs are always "older" than the release.
  Future<void> _checkForUpdate() async {
    if (!kReleaseMode) return;
    final update = await ref.read(updateCheckerProvider).check();
    final messenger = rootMessengerKey.currentState;
    if (update != null && messenger != null) {
      showUpdateNotice(messenger, _l10n, update);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      scaffoldMessengerKey: rootMessengerKey,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(appThemeModeProvider),
      locale: const Locale('fr'),
      // gen-l10n still emits legacy flutter_localizations delegates, which do
      // not provide material_ui's MaterialLocalizations: use material_ui's.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) =>
          KeyboardShortcuts(child: child ?? const SizedBox.shrink()),
    );
  }
}
