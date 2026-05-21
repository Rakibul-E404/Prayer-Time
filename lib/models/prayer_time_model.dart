// lib/models/prayer_time_model.dart

class PrayerTimings {
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final String imsak;
  final String midnight;

  PrayerTimings({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.imsak,
    required this.midnight,
  });

  factory PrayerTimings.fromJson(Map<String, dynamic> json) {
    String clean(String t) => t.replaceAll(RegExp(r'\s*\(.*?\)'), '').trim();
    return PrayerTimings(
      fajr: clean(json['Fajr'] ?? '00:00'),
      sunrise: clean(json['Sunrise'] ?? '00:00'),
      dhuhr: clean(json['Dhuhr'] ?? '00:00'),
      asr: clean(json['Asr'] ?? '00:00'),
      maghrib: clean(json['Maghrib'] ?? '00:00'),
      isha: clean(json['Isha'] ?? '00:00'),
      imsak: clean(json['Imsak'] ?? '00:00'),
      midnight: clean(json['Midnight'] ?? '00:00'),
    );
  }

  Map<String, String> toJson() => {
        'Fajr': fajr,
        'Sunrise': sunrise,
        'Dhuhr': dhuhr,
        'Asr': asr,
        'Maghrib': maghrib,
        'Isha': isha,
        'Imsak': imsak,
        'Midnight': midnight,
      };
}

class HijriDate {
  final String day;
  final String monthEn;
  final String monthAr;
  final String year;
  final String weekdayEn;

  HijriDate({
    required this.day,
    required this.monthEn,
    required this.monthAr,
    required this.year,
    required this.weekdayEn,
  });

  factory HijriDate.fromJson(Map<String, dynamic> json) {
    return HijriDate(
      day: json['day'] ?? '',
      monthEn: json['month']?['en'] ?? '',
      monthAr: json['month']?['ar'] ?? '',
      year: json['year'] ?? '',
      weekdayEn: json['weekday']?['en'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'month': {
        'en': monthEn,
        'ar': monthAr,
      },
      'year': year,
      'weekday': {'en': weekdayEn},
    };
  }

  String get formatted => '$day $monthEn $year AH';
}

class PrayerData {
  final PrayerTimings timings;
  final HijriDate hijriDate;
  final String gregorianDate;
  final String timezone;

  PrayerData({
    required this.timings,
    required this.hijriDate,
    required this.gregorianDate,
    required this.timezone,
  });

  factory PrayerData.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return PrayerData(
      timings: PrayerTimings.fromJson(data['timings']),
      hijriDate: HijriDate.fromJson(data['date']['hijri']),
      gregorianDate: data['date']['readable'] ?? '',
      timezone: data['meta']['timezone'] ?? 'UTC',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': {
        'timings': timings.toJson(),
        'date': {
          'readable': gregorianDate,
          'hijri': hijriDate.toJson(),
        },
        'meta': {
          'timezone': timezone,
        },
      },
    };
  }
}

class PrayerInfo {
  final String name;
  final String arabicName;
  final String time24;
  final String icon;
  final int notificationBaseId;

  PrayerInfo({
    required this.name,
    required this.arabicName,
    required this.time24,
    required this.icon,
    required this.notificationBaseId,
  });

  String get time12 {
    final parts = time24.split(':');
    if (parts.length != 2) return time24;
    int hour = int.tryParse(parts[0]) ?? 0;
    int minute = int.tryParse(parts[1]) ?? 0;
    final period = hour >= 12 ? 'PM' : 'AM';
    if (hour == 0) hour = 12;
    else if (hour > 12) hour -= 12;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }

  DateTime? get todayDateTime {
    final parts = time24.split(':');
    if (parts.length != 2) return null;
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.tryParse(parts[0]) ?? 0,
      int.tryParse(parts[1]) ?? 0,
    );
  }
}

class ReminderSettings {
  final bool enabled30;
  final bool enabled15;
  final bool enabled10;
  final bool enabled5;

  ReminderSettings({
    this.enabled30 = false,
    this.enabled15 = false,
    this.enabled10 = false,
    this.enabled5 = false,
  });

  ReminderSettings copyWith({
    bool? enabled30,
    bool? enabled15,
    bool? enabled10,
    bool? enabled5,
  }) {
    return ReminderSettings(
      enabled30: enabled30 ?? this.enabled30,
      enabled15: enabled15 ?? this.enabled15,
      enabled10: enabled10 ?? this.enabled10,
      enabled5: enabled5 ?? this.enabled5,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled30': enabled30,
        'enabled15': enabled15,
        'enabled10': enabled10,
        'enabled5': enabled5,
      };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      enabled30: json['enabled30'] ?? false,
      enabled15: json['enabled15'] ?? false,
      enabled10: json['enabled10'] ?? false,
      enabled5: json['enabled5'] ?? false,
    );
  }

  List<int> get enabledMinutes {
    final list = <int>[];
    if (enabled30) list.add(30);
    if (enabled15) list.add(15);
    if (enabled10) list.add(10);
    if (enabled5) list.add(5);
    return list;
  }
}
