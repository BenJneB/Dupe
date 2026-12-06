import 'package:dupe/core/logging/app_log.dart';
import 'package:dupe/core/notifications/local_notifications.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_taps.g.dart';

/// Touches on Dupe's notifications: each one carries a `dupe://` link
/// (`AppLinks`), opened like the home-screen widget's (PLAN_V6 phase 48).
abstract interface class NotificationTaps {
  /// Link of the notification that launched the app (it was closed), or null.
  Future<Uri?> initialLaunch();

  /// Links of the notifications touched while the app runs.
  Stream<Uri> get taps;
}

/// flutter_local_notifications. A platform that does not report the touch
/// only opens the app.
class PluginNotificationTaps implements NotificationTaps {
  const new();

  @override
  Future<Uri?> initialLaunch() async {
    if (!await initNotificationsPlugin()) return null;
    try {
      final details = await localNotifications
          .getNotificationAppLaunchDetails();
      if (details == null || !details.didNotificationLaunchApp) return null;
      return linkOfPayload(details.notificationResponse?.payload);
    } on Object catch (e) {
      appLog.warning('notifications', e);
      return null;
    }
  }

  @override
  Stream<Uri> get taps => touchedNotifications;
}

/// Overridden in tests (no platform channel).
@Riverpod(keepAlive: true)
NotificationTaps notificationTaps(Ref ref) => const PluginNotificationTaps();
