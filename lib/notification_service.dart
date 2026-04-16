import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import 'date_utils.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    String localTimezone = await FlutterTimezone.getLocalTimezone();
    if (localTimezone == 'Asia/Calcutta') localTimezone = 'Asia/Kolkata';
    tz.setLocalLocation(tz.getLocation(localTimezone));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _notifications.initialize(initSettings);

    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  static Future<NotificationDetails> _getNotificationDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final soundPath = prefs.getString('notification_sound_path');

    if (soundPath != null) {
      return NotificationDetails(
        android: AndroidNotificationDetails(
          'birthday_channel_custom',
          'Birthday Notifications',
          channelDescription: 'Birthday reminder notifications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: UriAndroidNotificationSound(soundPath),
        ),
      );
    }

    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'birthday_channel',
        'Birthday Notifications',
        channelDescription: 'Birthday reminder notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      ),
    );
  }

  // Main birthday notification at midnight on the birthday
  static Future<void> scheduleBirthdayNotification({
    required int id,
    required String name,
    required String date,
    required String customMessage,
  }) async {
    final tz.TZDateTime birthdayMidnight = getNextBirthdayDate(date);
    final int daysUntil = getDaysUntilBirthday(date);

    String title;
    String body;

    if (daysUntil == 0) {
      // Birthday is today
      title = "🎉 It's $name's birthday!";
      body = customMessage.isNotEmpty
          ? "📝 Your message: $customMessage"
          : "Wish them a wonderful day! 🎂";
    } else if (daysUntil == 1) {
      // Birthday is tomorrow
      title = "🎂 $name's birthday is tomorrow!";
      body = customMessage.isNotEmpty
          ? "📝 Your message: $customMessage\n⏰ Birthday starts at midnight!"
          : "Get ready to wish them at midnight! 🕛";
    } else {
      // Future birthday - no early notification
      title = "🎂 $name's birthday today!";
      body = customMessage.isNotEmpty
          ? "📝 Your message: $customMessage"
          : "Don't forget to wish them! 🎉";
    }

    await _notifications.zonedSchedule(
      id * 10,     // unique id for birthday notification
      title,
      body,
      birthdayMidnight,
      await _getNotificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime, // Repeats yearly
    );

    print("✅ Birthday notification scheduled for $name at $birthdayMidnight");
  }

  // Early reminder at 10:00 PM the night before (only if birthday is not today/tomorrow)
  static Future<void> scheduleEarlyReminder({
    required int id,
    required String name,
    required String date,
    required String customMessage,
  }) async {
    final int daysUntil = getDaysUntilBirthday(date);

    // Only schedule early reminder if birthday is at least 2 days away
    if (daysUntil <= 1) {
      print("ℹ️ Early reminder skipped for $name (birthday is today/tomorrow)");
      return;
    }

    final tz.TZDateTime birthdayMidnight = getNextBirthdayDate(date);
    final tz.TZDateTime earlyReminderTime = birthdayMidnight.subtract(
      const Duration(hours: 2), // 10:00 PM night before
    );

    // Don't schedule if the early reminder time has already passed
    final now = tz.TZDateTime.now(tz.local);
    if (earlyReminderTime.isBefore(now)) {
      print("ℹ️ Early reminder time passed for $name, skipping");
      return;
    }

    final String body = customMessage.isNotEmpty
        ? "📝 Your message: $customMessage\n🕛 Birthday starts in 2 hours!"
        : "🕛 Wish $name at midnight — their birthday starts in 2 hours!";

    await _notifications.zonedSchedule(
      id * 10 + 1,   // unique id for early reminder
      "🎂 $name's birthday is almost here!",
      body,
      earlyReminderTime,
      await _getNotificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
    );

    print("✅ Early reminder scheduled for $name at $earlyReminderTime");
  }

  // Call this once when saving a contact — schedules all notifications
  static Future<void> scheduleAllNotificationsForContact({
    required int id,
    required String name,
    required String date,
    required String customMessage,
  }) async {
    // Main notification at midnight on birthday (repeats yearly)
    await scheduleBirthdayNotification(
      id: id,
      name: name,
      date: date,
      customMessage: customMessage,
    );

    // Early reminder at 10 PM night before (only if applicable)
    await scheduleEarlyReminder(
      id: id,
      name: name,
      date: date,
      customMessage: customMessage,
    );
  }

  // Cancels both notifications for a contact
  static Future<void> cancelNotificationsForContact(int id) async {
    await _notifications.cancel(id * 10);
    await _notifications.cancel(id * 10 + 1);
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}