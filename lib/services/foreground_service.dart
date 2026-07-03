import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../l10n/system_l10n.dart';

/// Keeps the app process alive while forwarding is on and shows the current
/// bpm in a persistent notification. All real work stays in the main
/// isolate; the task handler is a no-op heartbeat.
class ForegroundServiceManager {
  static void init() {
    if (!Platform.isAndroid) return;
    final l10n = systemL10n();
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'heart_rate_forwarding',
        channelName: l10n.appTitle,
        channelDescription: l10n.notifChannelDescription,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(showNotification: false, playSound: false),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  static Future<void> start({String? text}) async {
    if (!Platform.isAndroid) return;
    if (await FlutterForegroundTask.isRunningService) return;
    final l10n = systemL10n();
    await FlutterForegroundTask.startService(
      serviceId: 233,
      serviceTypes: [ForegroundServiceTypes.connectedDevice],
      notificationTitle: l10n.appTitle,
      notificationText: text ?? l10n.notifWaiting,
      callback: startForegroundCallback,
    );
  }

  static Future<void> updateText(String text) async {
    if (!Platform.isAndroid) return;
    if (!await FlutterForegroundTask.isRunningService) return;
    await FlutterForegroundTask.updateService(
      notificationTitle: systemL10n().appTitle,
      notificationText: text,
    );
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  }
}

@pragma('vm:entry-point')
void startForegroundCallback() {
  FlutterForegroundTask.setTaskHandler(_NoopTaskHandler());
}

class _NoopTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}
