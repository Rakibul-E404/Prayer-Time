// lib/services/storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prayer_time_model.dart';

class StorageService {
  static const _keyCity = 'selected_city';
  static const _keyCountry = 'selected_country';
  static const _keyMethod = 'calculation_method';
  static const _keyCachedData = 'cached_prayer_data';
  static const _keyCachedDate = 'cached_date';
  static const _keyReminders = 'prayer_reminders';
  static const _keyFetchHour = 'fetch_hour';
  static const _keyFetchMinute = 'fetch_minute';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) throw Exception('StorageService not initialized');
    return _prefs!;
  }

  // Location settings
  static String getCity() => prefs.getString(_keyCity) ?? 'Dhaka';
  static String getCountry() => prefs.getString(_keyCountry) ?? 'Bangladesh';
  static int getMethod() => prefs.getInt(_keyMethod) ?? 1;

  static Future<void> saveLocation(
      String city, String country, int method) async {
    await prefs.setString(_keyCity, city);
    await prefs.setString(_keyCountry, country);
    await prefs.setInt(_keyMethod, method);
  }

  // Cached prayer data
  static String? getCachedDate() => prefs.getString(_keyCachedDate);

  static Map<String, dynamic>? getCachedPrayerData() {
    final raw = prefs.getString(_keyCachedData);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> cachePrayerData(
      Map<String, dynamic> data, String date) async {
    await prefs.setString(_keyCachedData, jsonEncode(data));
    await prefs.setString(_keyCachedDate, date);
  }

  // Reminder settings per prayer
  static Map<String, ReminderSettings> getReminders() {
    final raw = prefs.getString(_keyReminders);
    if (raw == null) return _defaultReminders();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map(
          (k, v) => MapEntry(k, ReminderSettings.fromJson(v)));
    } catch (_) {
      return _defaultReminders();
    }
  }

  static Map<String, ReminderSettings> _defaultReminders() {
    return {
      'Fajr': ReminderSettings(),
      'Dhuhr': ReminderSettings(),
      'Asr': ReminderSettings(),
      'Maghrib': ReminderSettings(),
      'Isha': ReminderSettings(),
      'Midnight': ReminderSettings(),
    };
  }

  static Future<void> saveReminders(
      Map<String, ReminderSettings> reminders) async {
    final map = reminders.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_keyReminders, jsonEncode(map));
  }

  // Auto-fetch time (default 12:00 PM)
  static int getFetchHour() => prefs.getInt(_keyFetchHour) ?? 12;
  static int getFetchMinute() => prefs.getInt(_keyFetchMinute) ?? 0;

  static Future<void> saveFetchTime(int hour, int minute) async {
    await prefs.setInt(_keyFetchHour, hour);
    await prefs.setInt(_keyFetchMinute, minute);
  }
}
