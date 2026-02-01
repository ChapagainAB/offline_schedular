import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tzdata.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(initSettings);

    // Request permission (Android 13+)
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> cancelForEvent(String eventId) async {
    // Use hashCode as notification id mapping
    await _plugin.cancel(eventId.hashCode);
  }

  static Future<void> scheduleReminder({
    required String eventId,
    required String title,
    required DateTime start,
    required int reminderMinutes,
  }) async {
    if (reminderMinutes <= 0) return;

    final reminderTime = start.subtract(Duration(minutes: reminderMinutes));
    if (reminderTime.isBefore(DateTime.now())) return;

    const androidDetails = AndroidNotificationDetails(
      'schedule_reminders',
      'Schedule Reminders',
      channelDescription: 'Reminders for scheduled events',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        eventId.hashCode,
        title,
        'Reminder for your event',
        tz.TZDateTime.from(reminderTime, tz.local),
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    } catch (e) {
      // Fallback to inexact scheduling if exact alarms not permitted
      await _plugin.zonedSchedule(
        eventId.hashCode,
        title,
        'Reminder for your event',
        tz.TZDateTime.from(reminderTime, tz.local),
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
        androidScheduleMode: AndroidScheduleMode.inexact,
      );
    }
  }
}
