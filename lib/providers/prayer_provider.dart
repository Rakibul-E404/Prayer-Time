// lib/providers/prayer_provider.dart

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/prayer_time_model.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

enum LoadStatus { idle, loading, success, error, offline }

class PrayerProvider extends ChangeNotifier {
  PrayerData? _prayerData;
  String _city = 'Dhaka';
  String _country = 'Bangladesh';
  int _method = 1;
  LoadStatus _status = LoadStatus.idle;
  String _errorMessage = '';
  Map<String, ReminderSettings> _reminders = {};
  bool _pendingFetch = false;
  DateTime? _lastFetchDate;
  StreamSubscription? _connectivitySubscription;

  PrayerData? get prayerData => _prayerData;
  String get city => _city;
  String get country => _country;
  int get method => _method;
  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;
  Map<String, ReminderSettings> get reminders => _reminders;

  List<PrayerInfo> get prayers {
    if (_prayerData == null) return [];
    final t = _prayerData!.timings;
    return [
      PrayerInfo(
          name: 'Fajr',
          arabicName: 'الفجر',
          time24: t.fajr,
          icon: '🌙',
          notificationBaseId: 1),
      PrayerInfo(
          name: 'Sunrise',
          arabicName: 'الشروق',
          time24: t.sunrise,
          icon: '🌅',
          notificationBaseId: 2),
      PrayerInfo(
          name: 'Dhuhr',
          arabicName: 'الظهر',
          time24: t.dhuhr,
          icon: '☀️',
          notificationBaseId: 3),
      PrayerInfo(
          name: 'Asr',
          arabicName: 'العصر',
          time24: t.asr,
          icon: '🌤',
          notificationBaseId: 4),
      PrayerInfo(
          name: 'Maghrib',
          arabicName: 'المغرب',
          time24: t.maghrib,
          icon: '🌇',
          notificationBaseId: 5),
      PrayerInfo(
          name: 'Isha',
          arabicName: 'العشاء',
          time24: t.isha,
          icon: '🌃',
          notificationBaseId: 6),
    ];
  }

  PrayerInfo? get nextPrayer {
    final now = DateTime.now();
    for (final p in prayers) {
      final dt = p.todayDateTime;
      if (dt != null && dt.isAfter(now)) return p;
    }
    return prayers.isNotEmpty ? prayers.first : null;
  }

  Duration? get timeToNextPrayer {
    final np = nextPrayer;
    if (np == null) return null;
    final dt = np.todayDateTime;
    if (dt == null) return null;
    final diff = dt.difference(DateTime.now());
    return diff.isNegative ? null : diff;
  }

  Future<void> initialize() async {
    _city = StorageService.getCity();
    _country = StorageService.getCountry();
    _method = StorageService.getMethod();
    _reminders = StorageService.getReminders();

    // Try loading cached data first
    _loadCachedData();

    // Check connectivity and fetch fresh data
    final today = _todayStr();
    final cachedDate = StorageService.getCachedDate();

    if (cachedDate != today) {
      await fetchPrayerTimes();
    } else {
      _status = LoadStatus.success;
      notifyListeners();
    }

    // Listen for connectivity changes
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((results) {
      final isConnected = results.any((r) => r != ConnectivityResult.none);
      if (isConnected && _pendingFetch) {
        _pendingFetch = false;
        fetchPrayerTimes();
      }
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  void _loadCachedData() {
    final cached = StorageService.getCachedPrayerData();
    if (cached != null) {
      try {
        _prayerData = PrayerData.fromJson(cached);
      } catch (_) {}
    }
  }

  String _todayStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> fetchPrayerTimes({DateTime? date}) async {
    _status = LoadStatus.loading;
    notifyListeners();

    final connectivity = await Connectivity().checkConnectivity();
    final isConnected =
        connectivity.any((r) => r != ConnectivityResult.none);

    if (!isConnected) {
      _pendingFetch = true;
      if (_prayerData != null) {
        _status = LoadStatus.offline;
      } else {
        _status = LoadStatus.error;
        _errorMessage =
            'No internet connection. Will retry when connected.';
      }
      notifyListeners();
      return;
    }

    try {
      final data = await ApiService.fetchPrayerTimes(
        city: _city,
        country: _country,
        method: _method,
        date: date,
      );

      _prayerData = data;
      _status = LoadStatus.success;
      _errorMessage = '';
      _lastFetchDate = DateTime.now();

      // Cache today's data
      if (date == null || _isSameDay(date, DateTime.now())) {
        await StorageService.cachePrayerData(data.toJson(), _todayStr());
      }

      notifyListeners();

      // Schedule notifications
      await _scheduleNotifications();
    } catch (e) {
      _status = LoadStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> updateLocation(
      String newCity, String newCountry, int newMethod) async {
    _city = newCity;
    _country = newCountry;
    _method = newMethod;
    await StorageService.saveLocation(newCity, newCountry, newMethod);
    await fetchPrayerTimes();
  }

  Future<void> updateReminder(
      String prayerName, ReminderSettings settings) async {
    _reminders[prayerName] = settings;
    await StorageService.saveReminders(_reminders);
    notifyListeners();
    await _scheduleNotifications();
  }

  Future<void> _scheduleNotifications() async {
    if (_prayerData == null) return;
    try {
      await NotificationService().scheduleAllPrayerReminders(
        prayers: prayers,
        prayerReminders: _reminders,
        timezone: _prayerData!.timezone,
      );
    } catch (e) {
      debugPrint('Notification scheduling error: $e');
    }
  }
}
