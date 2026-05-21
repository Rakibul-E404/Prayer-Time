// lib/widgets/hijri_header.dart

import 'package:flutter/material.dart';
import '../models/prayer_time_model.dart';

class HijriHeader extends StatelessWidget {
  final PrayerData prayerData;

  const HijriHeader({super.key, required this.prayerData});

  String _dayOfWeek() {
    final weekdays = [
      'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    final now = DateTime.now();
    return weekdays[now.weekday - 1];
  }

  String _formattedGregorian() {
    final now = DateTime.now();
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2035),
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Row(
        children: [
          // Moon icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF0A0E1A),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Text('🌙', style: TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(width: 14),

          // Date info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_dayOfWeek()}, ${_formattedGregorian()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      prayerData.hijriDate.formatted,
                      style: TextStyle(
                        color: const Color(0xFF6C9EFF).withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '•',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.2),
                          fontSize: 12),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      prayerData.hijriDate.monthAr,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Friday indicator
          if (DateTime.now().weekday == 5) // Friday
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Jumu\'ah',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
