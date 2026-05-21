// lib/widgets/reminder_sheet.dart

import 'package:flutter/material.dart';
import '../models/prayer_time_model.dart';

class ReminderSheet extends StatefulWidget {
  final PrayerInfo prayer;
  final ReminderSettings current;
  final void Function(ReminderSettings) onSave;

  const ReminderSheet({
    super.key,
    required this.prayer,
    required this.current,
    required this.onSave,
  });

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  late bool _30min;
  late bool _15min;
  late bool _10min;
  late bool _5min;

  @override
  void initState() {
    super.initState();
    _30min = widget.current.enabled30;
    _15min = widget.current.enabled15;
    _10min = widget.current.enabled10;
    _5min = widget.current.enabled5;
  }

  void _save() {
    final settings = ReminderSettings(
      enabled30: _30min,
      enabled15: _15min,
      enabled10: _10min,
      enabled5: _5min,
    );
    widget.onSave(settings);
    Navigator.pop(context);
  }

  void _clearAll() {
    setState(() {
      _30min = false;
      _15min = false;
      _10min = false;
      _5min = false;
    });
  }

  bool get _anyEnabled => _30min || _15min || _10min || _5min;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF121929),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(widget.prayer.icon,
                    style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.prayer.name} Reminders',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      widget.prayer.time12,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1A2035),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: Colors.white.withOpacity(0.4), size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Select how many minutes before ${widget.prayer.name} you want to be notified.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Reminder options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                _buildOption(
                  minutes: 30,
                  label: '30 minutes before',
                  icon: Icons.alarm_rounded,
                  value: _30min,
                  onChanged: (v) => setState(() => _30min = v),
                ),
                const SizedBox(height: 10),
                _buildOption(
                  minutes: 15,
                  label: '15 minutes before',
                  icon: Icons.alarm_rounded,
                  value: _15min,
                  onChanged: (v) => setState(() => _15min = v),
                ),
                const SizedBox(height: 10),
                _buildOption(
                  minutes: 10,
                  label: '10 minutes before',
                  icon: Icons.alarm_rounded,
                  value: _10min,
                  onChanged: (v) => setState(() => _10min = v),
                ),
                const SizedBox(height: 10),
                _buildOption(
                  minutes: 5,
                  label: '5 minutes before',
                  icon: Icons.alarm_rounded,
                  value: _5min,
                  onChanged: (v) => setState(() => _5min = v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                if (_anyEnabled)
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: _clearAll,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: BorderSide(
                            color: Colors.redAccent.withOpacity(0.4)),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Clear All',
                          style: TextStyle(fontSize: 13)),
                    ),
                  ),
                if (_anyEnabled) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C9EFF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: Text(
                      _anyEnabled ? 'Save Reminders' : 'No Reminders',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required int minutes,
    required String label,
    required IconData icon,
    required bool value,
    required void Function(bool) onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: value
              ? const Color(0xFF6C9EFF).withOpacity(0.12)
              : const Color(0xFF1A2035),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: value
                ? const Color(0xFF6C9EFF).withOpacity(0.5)
                : const Color(0xFF2A3550),
            width: value ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: value
                    ? const Color(0xFF6C9EFF).withOpacity(0.15)
                    : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: value
                    ? const Color(0xFF6C9EFF)
                    : Colors.white.withOpacity(0.3),
                size: 18,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: value
                          ? Colors.white
                          : Colors.white.withOpacity(0.6),
                      fontSize: 14,
                      fontWeight: value
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  Text(
                    'Notify at ${_offsetTime(minutes)}',
                    style: TextStyle(
                      color: value
                          ? const Color(0xFF6C9EFF).withOpacity(0.7)
                          : Colors.white.withOpacity(0.25),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value
                    ? const Color(0xFF6C9EFF)
                    : Colors.transparent,
                border: Border.all(
                  color: value
                      ? const Color(0xFF6C9EFF)
                      : Colors.white.withOpacity(0.2),
                  width: 2,
                ),
              ),
              child: value
                  ? const Icon(Icons.check_rounded,
                      color: Colors.white, size: 13)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  String _offsetTime(int offsetMinutes) {
    final prayerParts = widget.prayer.time24.split(':');
    if (prayerParts.length != 2) return '';
    final prayerDt = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      int.tryParse(prayerParts[0]) ?? 0,
      int.tryParse(prayerParts[1]) ?? 0,
    );
    final offset = prayerDt.subtract(Duration(minutes: offsetMinutes));
    final hour = offset.hour % 12 == 0 ? 12 : offset.hour % 12;
    final min = offset.minute.toString().padLeft(2, '0');
    final period = offset.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $period';
  }
}
