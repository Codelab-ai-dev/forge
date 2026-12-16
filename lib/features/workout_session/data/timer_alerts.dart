import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Notifies the athlete when a rest or timed block ends, also with the
/// screen locked or the app in the background.
abstract interface class TimerAlerts {
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  });

  Future<void> cancel(int id);
}

/// Notification ids; one pending alert of each kind at a time.
abstract final class TimerAlertIds {
  static const rest = 1;
  static const cardio = 2;
}

/// Local notifications. Delivery is exact only when Android grants exact
/// alarms; otherwise the system may deliver it somewhat late.
class LocalNotificationAlerts implements TimerAlerts {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<AndroidFlutterLocalNotificationsPlugin?>? _ready;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'forge_timers',
      'Temporizadores',
      channelDescription: 'Fin de descansos y bloques de cardio',
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
    ),
  );

  Future<AndroidFlutterLocalNotificationsPlugin?> _init() async {
    try {
      tz_data.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      return android;
    } catch (e) {
      debugPrint('Timer alerts unavailable: $e');
      return null;
    }
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    final android = await (_ready ??= _init());
    if (android == null || !at.isAfter(DateTime.now())) return;
    try {
      final exact = await android.canScheduleExactNotifications() ?? false;
      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
      );
    } catch (e) {
      debugPrint('Could not schedule timer alert: $e');
    }
  }

  @override
  Future<void> cancel(int id) async {
    if (await (_ready ??= _init()) == null) return;
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      debugPrint('Could not cancel timer alert: $e');
    }
  }
}

/// Used in tests and where notifications are unavailable.
class NoTimerAlerts implements TimerAlerts {
  const NoTimerAlerts();

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancel(int id) async {}
}
