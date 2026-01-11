import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz_data.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<void> showWaterReminder() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'water_reminder_channel',
      'Water Reminders',
      channelDescription: 'Reminders to drink water throughout the day',
      importance: Importance.high,
      priority: Priority.high,
      // No explicit icon specified — the system will use the app's default launcher icon.
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notificationsPlugin.show(
      0,
      'Stay Hydrated! 💧',
      'Time to drink some water. Your body needs hydration to function properly.',
      platformDetails,
      payload: 'water_reminder',
    );
  }

  Future<void> showWaterGoalAchieved() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'water_goal_channel',
      'Water Goal Achievements',
      channelDescription: 'Notifications when water intake goals are reached',
      importance: Importance.max,
      priority: Priority.high,
      // No explicit icon specified — the system will use the app's default launcher icon.
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notificationsPlugin.show(
      1,
      'Congratulations! 🎉',
      'You\'ve reached your daily water intake goal! Keep up the great work!',
      platformDetails,
      payload: 'water_goal_achieved',
    );
  }

  Future<void> scheduleWaterReminders() async {
    // Cancel existing reminders
    await _notificationsPlugin.cancel(100);
    await _notificationsPlugin.cancel(101);
    await _notificationsPlugin.cancel(102);
    await _notificationsPlugin.cancel(103);

    final now = DateTime.now();
    final reminderTimes = [
      DateTime(now.year, now.month, now.day, 9, 0), // 9 AM
      DateTime(now.year, now.month, now.day, 12, 0), // 12 PM
      DateTime(now.year, now.month, now.day, 15, 0), // 3 PM
      DateTime(now.year, now.month, now.day, 18, 0), // 6 PM
    ];

    for (int i = 0; i < reminderTimes.length; i++) {
      final reminderTime = reminderTimes[i];
      if (reminderTime.isAfter(now)) {
        await _scheduleWaterReminderAt(100 + i, reminderTime);
      }
    }
  }

  Future<void> _scheduleWaterReminderAt(int id, DateTime scheduledTime) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'water_reminder_channel',
      'Water Reminders',
      channelDescription: 'Reminders to drink water throughout the day',
      importance: Importance.high,
      priority: Priority.high,
      // No explicit icon specified — the system will use the app's default launcher icon.
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        'Hydration Reminder 💧',
        'Time for a water break! Stay healthy and hydrated.',
        tz.TZDateTime.from(scheduledTime, tz.local),
        platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'scheduled_water_reminder',
      );
    } on PlatformException catch (e) {
      // Some devices or Android versions may not allow exact alarms.
      // Fall back to a less strict scheduling mode to avoid crashing.
      debugPrint(
          'Exact alarms not permitted (id=$id): ${e.code} — falling back to inexact scheduling');
      await _notificationsPlugin.zonedSchedule(
        id,
        'Hydration Reminder 💧',
        'Time for a water break! Stay healthy and hydrated.',
        tz.TZDateTime.from(scheduledTime, tz.local),
        platformDetails,
        // Use inexact scheduling when exact alarms are not permitted.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'scheduled_water_reminder_fallback',
      );
    }
  }

  Future<bool> enableNotifications(
      {bool scheduleRemindersAfterGrant = true}) async {
    print("enableNotifications called");
    final iosImpl = _notificationsPlugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final macImpl = _notificationsPlugin.resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin>();

    bool granted = true;
    if (iosImpl != null) {
      granted = await iosImpl.requestPermissions(
              alert: true, badge: true, sound: true) ??
          false;
    } else if (macImpl != null) {
      granted = await macImpl.requestPermissions(
              alert: true, badge: true, sound: true) ??
          false;
    }

    if (!granted) return false;

    await init();

    if (scheduleRemindersAfterGrant) {
      await scheduleWaterReminders();
    }

    return true;
  }

  Future<void> disableNotifications() async {
    await _notificationsPlugin.cancelAll();
  }
}
