// lib/widgets/prayer_card.dart

import 'package:flutter/material.dart';
import '../models/prayer_time_model.dart';
import 'reminder_sheet.dart';

class PrayerCard extends StatelessWidget {
  final PrayerInfo prayer;
  final bool isNext;
  final ReminderSettings? reminders;
  final void Function(ReminderSettings)? onReminderChanged;

  const PrayerCard({
    super.key,
    required this.prayer,
    this.isNext = false,
    this.reminders,
    this.onReminderChanged,
  });

  bool get _hasActiveReminder {
    if (reminders == null) return false;
    return reminders!.enabledMinutes.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: isNext
            ? const LinearGradient(
                colors: [Color(0xFF1E3A6E), Color(0xFF162B52)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isNext ? null : const Color(0xFF1A2035),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isNext
              ? const Color(0xFF4A7AE8).withOpacity(0.6)
              : const Color(0xFF2A3550),
          width: isNext ? 1.5 : 1,
        ),
        boxShadow: isNext
            ? [
                BoxShadow(
                  color: const Color(0xFF4A7AE8).withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                )
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onReminderChanged == null
              ? null
              : () => _openReminderSheet(context),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                // Emoji icon
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: isNext
                        ? Colors.white.withOpacity(0.1)
                        : const Color(0xFF0A0E1A).withOpacity(0.6),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Center(
                    child: Text(
                      prayer.icon,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Prayer name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            prayer.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: isNext
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              letterSpacing: 0.2,
                            ),
                          ),
                          if (isNext) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C9EFF)
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'NEXT',
                                style: TextStyle(
                                  color: Color(0xFF6C9EFF),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        prayer.arabicName,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 12,
                          fontFamily: 'serif',
                        ),
                      ),
                    ],
                  ),
                ),

                // Time & reminder
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      prayer.time12,
                      style: TextStyle(
                        color: isNext
                            ? const Color(0xFF6C9EFF)
                            : Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [
                          FontFeature.tabularFigures()
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (onReminderChanged != null)
                      _buildReminderBadge()
                    else
                      const SizedBox(height: 18),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReminderBadge() {
    if (_hasActiveReminder) {
      final mins = reminders!.enabledMinutes;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFF4CAF50).withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
              color: const Color(0xFF4CAF50).withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.notifications_active_rounded,
                color: Color(0xFF4CAF50), size: 11),
            const SizedBox(width: 4),
            Text(
              mins.map((m) => '${m}m').join(', '),
              style: const TextStyle(
                  color: Color(0xFF4CAF50),
                  fontSize: 10,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    } else {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_none_rounded,
              color: Colors.white.withOpacity(0.3), size: 14),
          const SizedBox(width: 4),
          Text(
            'Set reminder',
            style: TextStyle(
                color: Colors.white.withOpacity(0.3), fontSize: 11),
          ),
        ],
      );
    }
  }

  void _openReminderSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ReminderSheet(
        prayer: prayer,
        current: reminders ?? ReminderSettings(),
        onSave: (settings) {
          onReminderChanged?.call(settings);
        },
      ),
    );
  }
}
