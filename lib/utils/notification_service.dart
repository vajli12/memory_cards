import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

const NotificationDetails _details = NotificationDetails(
  android: AndroidNotificationDetails(
    'daily_reminder',
    'Daily reminder',
    channelDescription: 'Reminds you to add a memory every day',
    importance: Importance.high,
    priority: Priority.high,
  ),
);

class ReminderSettings {
  final bool enabled;
  final TimeOfDay time;
  const ReminderSettings(this.enabled, this.time);
}

Future<ReminderSettings> loadReminderSettings() async {
  final prefs = await SharedPreferences.getInstance();
  return ReminderSettings(
    prefs.getBool('reminder_enabled') ?? false,
    TimeOfDay(
      hour: prefs.getInt('reminder_hour') ?? 20,
      minute: prefs.getInt('reminder_minute') ?? 0,
    ),
  );
}

Future<void> saveReminderSettings(bool enabled, TimeOfDay time) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('reminder_enabled', enabled);
  await prefs.setInt('reminder_hour', time.hour);
  await prefs.setInt('reminder_minute', time.minute);
}

Future<void> initNotifications() async {
  tzdata.initializeTimeZones();
  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  await _plugin.initialize(const InitializationSettings(android: android));

  // Re-schedule on every app start (keeps the time right after daylight saving changes)
  final settings = await loadReminderSettings();
  if (settings.enabled) {
    await scheduleDailyReminder(settings.time);
  }
}

Future<bool> requestNotificationPermission() async {
  final android = _plugin.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();
  return await android?.requestNotificationsPermission() ?? true;
}

// Exact alarms fire on time even when the phone is idle.
// Falls back to inexact if the phone does not allow exact alarms.
Future<AndroidScheduleMode> _scheduleMode() async {
  final android = _plugin.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();
  final canExact = await android?.canScheduleExactNotifications() ?? false;
  return canExact
      ? AndroidScheduleMode.exactAllowWhileIdle
      : AndroidScheduleMode.inexactAllowWhileIdle;
}

Future<void> scheduleDailyReminder(TimeOfDay time) async {
  final now = DateTime.now();
  var local = DateTime(now.year, now.month, now.day, time.hour, time.minute);
  if (local.isBefore(now)) {
    local = local.add(const Duration(days: 1));
  }
  // The chosen local time, expressed as a UTC moment
  final when = tz.TZDateTime.from(local.toUtc(), tz.UTC);

  await _plugin.zonedSchedule(
    0,
    'Memory Cards',
    "Time to write down today's memory!",
    when,
    _details,
    androidScheduleMode: await _scheduleMode(),
    matchDateTimeComponents: DateTimeComponents.time, // repeat every day
  );
}

Future<void> cancelDailyReminder() async {
  await _plugin.cancel(0);
}

// --- Testing helpers ---

Future<void> showTestNotification() async {
  await _plugin.show(
    1,
    'Memory Cards',
    'Test notification: it works!',
    _details,
  );
}

// Schedules a notification for 1 minute from now (to test the scheduling itself)
Future<void> scheduleTestInOneMinute() async {
  final when = tz.TZDateTime.from(
    DateTime.now().add(const Duration(minutes: 1)).toUtc(),
    tz.UTC,
  );
  await _plugin.zonedSchedule(
    2,
    'Memory Cards',
    'Scheduled test: it works!',
    when,
    _details,
    androidScheduleMode: await _scheduleMode(),
  );
}

// How many notifications are waiting to fire
Future<int> pendingNotificationCount() async {
  final pending = await _plugin.pendingNotificationRequests();
  return pending.length;
}