// lib/services/background_service.dart

import 'package:flutter/material.dart';
import 'package:workmanager/workmanager.dart';
import 'api_service.dart';
import 'storage_service.dart';
import 'notification_service.dart';
import '../models/prayer_time_model.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

const String kDailyFetchTask = 'dailyPrayerFetch';
const String kConnectivityRetryTask = 'connectivityRetryFetch';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await StorageService.init();

      final city = StorageService.getCity();
      final country = StorageService.getCountry();
      final method = StorageService.getMethod();

      final now = DateTime.now();
      final data = await ApiService.fetchPrayerTimes(
        city: city,
        country: country,
        method: method,
        date: now,
      );

      final dateStr = '${now.year}-${now.month}-${now.day}';
      await StorageService.cachePrayerData(data.toJson(), dateStr);

      // Initialize notification service in this isolate
      final notificationService = NotificationService();
      await notificationService.initialize();

      // Schedule notifications for the fresh data
      final reminders = StorageService.getReminders();
      final timings = data.timings;
      final prayers = [
        PrayerInfo(
          name: 'Fajr',
          arabicName: 'الفجر',
          time24: timings.fajr,
          icon: '🌙',
          notificationBaseId: 1,
        ),
        PrayerInfo(
          name: 'Dhuhr',
          arabicName: 'الظهر',
          time24: timings.dhuhr,
          icon: '☀️',
          notificationBaseId: 3,
        ),
        PrayerInfo(
          name: 'Asr',
          arabicName: 'العصر',
          time24: timings.asr,
          icon: '🌤',
          notificationBaseId: 4,
        ),
        PrayerInfo(
          name: 'Maghrib',
          arabicName: 'المغرب',
          time24: timings.maghrib,
          icon: '🌇',
          notificationBaseId: 5,
        ),
        PrayerInfo(
          name: 'Isha',
          arabicName: 'العشاء',
          time24: timings.isha,
          icon: '🌃',
          notificationBaseId: 6,
        ),
      ];

      await notificationService.scheduleAllPrayerReminders(
        prayers: prayers,
        prayerReminders: reminders,
        timezone: data.timezone,
      );

      // Show silent notification confirming update
      await notificationService.showInstantNotification(
        title: '🕌 Prayer times updated',
        body: 'Times for $city updated for today',
      );

      return true;
    } catch (e) {
      debugPrint('Background fetch error: $e');
      return false;
    }
  });
}

class BackgroundService {
  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  }

  static Future<void> scheduleDailyFetch({
    int hour = 12,
    int minute = 0,
  }) async {
    await Workmanager().cancelByUniqueName(kDailyFetchTask);

    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }
    final delay = scheduledTime.difference(now);

    await Workmanager().registerPeriodicTask(
      kDailyFetchTask,
      kDailyFetchTask,
      frequency: const Duration(hours: 24),
      initialDelay: delay,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
    );
  }

  static Future<void> scheduleConnectivityRetry() async {
    await Workmanager().registerOneOffTask(
      kConnectivityRetryTask,
      kConnectivityRetryTask,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.keep,
    );
  }

  static Future<void> cancelAll() async {
    await Workmanager().cancelAll();
  }
}
