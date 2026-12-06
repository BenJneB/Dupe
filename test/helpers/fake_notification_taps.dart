import 'dart:async';

import 'package:dupe/core/notifications/notification_taps.dart';

/// Simulates a launch from a notification and touches while the app runs.
class FakeNotificationTaps implements NotificationTaps {
  new({this.launchedWith});

  final Uri? launchedWith;
  final _taps = StreamController<Uri>.broadcast();

  void tap(Uri link) => _taps.add(link);

  @override
  Future<Uri?> initialLaunch() async => launchedWith;

  @override
  Stream<Uri> get taps => _taps.stream;
}
