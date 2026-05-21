// lib/services/notification_service.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/prayer_time_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    try {
      final TimezoneInfo tzName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzName as String));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Create high importance channel for Android 8.0+
    const channel = AndroidNotificationChannel(
      'prayer_reminders',
      'Prayer Reminders',
      description: 'Reminders before prayer times',
      importance: Importance.max,
      playSound: true,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
  }

  void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<bool> requestPermissions() async {
    if (Platform.isIOS) {
      final result = await _plugin
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return result ?? false;
    } else if (Platform.isAndroid) {
      final result = await _plugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      return result ?? false;
    }
    return true;
  }

  Future<void> scheduleAllPrayerReminders({
    required List<PrayerInfo> prayers,
    required Map<String, ReminderSettings> prayerReminders,
    required String timezone,
  }) async {
    await cancelAllNotifications();

    tz.Location location;
    try {
      location = tz.getLocation(timezone);
    } catch (_) {
      location = tz.local;
    }

    for (final prayer in prayers) {
      if (prayer.name == 'Sunrise' || prayer.name == 'Imsak') continue;
      final settings = prayerReminders[prayer.name];
      if (settings == null) continue;

      final prayerDt = prayer.todayDateTime;
      if (prayerDt == null) continue;

      for (final minutes in settings.enabledMinutes) {
        final reminderTime = prayerDt.subtract(Duration(minutes: minutes));
        if (reminderTime.isBefore(DateTime.now())) continue;

        final tzTime = tz.TZDateTime(
          location,
          reminderTime.year,
          reminderTime.month,
          reminderTime.day,
          reminderTime.hour,
          reminderTime.minute,
        );

        final notifId = prayer.notificationBaseId * 100 + minutes;
        await _scheduleNotification(
          id: notifId,
          title: '🕌 ${prayer.name} in $minutes minutes',
          body: '${prayer.arabicName} • ${prayer.time12}',
          scheduledTime: tzTime,
          payload: '${prayer.name}_$minutes',
        );
      }
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledTime,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'prayer_reminders',
      'Prayer Reminders',
      channelDescription: 'Reminders before prayer times',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // v21 API: all named parameters
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledTime,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'prayer_info',
      'Prayer Info',
      channelDescription: 'Prayer time information',
      importance: Importance.defaultImportance,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );
    // v21 API: named parameters
    await _plugin.show(
      id: 9999,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }
}