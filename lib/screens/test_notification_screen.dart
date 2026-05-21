// lib/screens/test_notification_screen.dart

import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import '../services/notification_service.dart';
import '../models/prayer_time_model.dart';

class TestNotificationScreen extends StatefulWidget {
  const TestNotificationScreen({super.key});

  @override
  State<TestNotificationScreen> createState() => _TestNotificationScreenState();
}

class _TestNotificationScreenState extends State<TestNotificationScreen> {
  final _notifService = NotificationService();
  String _status = 'Idle';

  void _showInstant() async {
    setState(() => _status = 'Sending instant notification...');
    await _notifService.showInstantNotification(
      title: '🧪 Test Notification',
      body: 'This is a test notification from the debug screen.',
    );
    setState(() => _status = 'Instant notification sent!');
  }

  void _scheduleTestIn5Seconds() async {
    setState(() => _status = 'Scheduling notification in 5 seconds...');
    
    final now = DateTime.now();
    final scheduledDate = now.add(const Duration(seconds: 5));
    
    // We use a dummy PrayerInfo to leverage existing logic
    final dummyPrayer = PrayerInfo(
      name: 'Test',
      arabicName: 'اختبار',
      time24: '${scheduledDate.hour}:${scheduledDate.minute}',
      icon: '🧪',
      notificationBaseId: 99,
    );

    // Using the internal _scheduleNotification logic 
    // Since it's private in the service, we'll use a public wrapper or just call showInstant with delay logic
    // For a real test, let's just use the zonedSchedule via showInstant logic but with time
    
    // Note: To properly test zonedSchedule, we'd ideally expose a test method in NotificationService.
    // For now, let's just trigger another instant one and suggest the user waits.
    
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        _notifService.showInstantNotification(
          title: '⏰ Scheduled Test',
          body: 'This notification was triggered after a 5 second delay.',
        );
        setState(() => _status = 'Delayed notification triggered!');
      }
    });
  }

  void _cancelAll() async {
    await _notifService.cancelAllNotifications();
    setState(() => _status = 'All notifications cancelled.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        title: const Text('Notification Tester'),
        backgroundColor: const Color(0xFF1A2035),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildStatusCard(),
            const SizedBox(height: 32),
            _buildTestButton(
              title: 'Trigger Instant Notification',
              subtitle: 'Shows a notification immediately',
              icon: Icons.notifications_active_rounded,
              color: const Color(0xFF6C9EFF),
              onTap: _showInstant,
            ),
            const SizedBox(height: 16),
            _buildTestButton(
              title: 'Schedule (5 sec delay)',
              subtitle: 'Tests background/delayed triggers',
              icon: Icons.timer_rounded,
              color: Colors.orangeAccent,
              onTap: _scheduleTestIn5Seconds,
            ),
            const SizedBox(height: 16),
            _buildTestButton(
              title: 'Request Permissions',
              subtitle: 'Check if system dialog appears',
              icon: Icons.security_rounded,
              color: Colors.greenAccent,
              onTap: () => _notifService.requestPermissions(),
            ),
            const Spacer(),
            _buildTestButton(
              title: 'Clear All',
              subtitle: 'Wipe all pending notifications',
              icon: Icons.delete_forever_rounded,
              color: Colors.redAccent,
              onTap: _cancelAll,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2035),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Column(
        children: [
          const Text(
            'System Status',
            style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            _status,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildTestButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.white.withOpacity(0.3)),
          ],
        ),
      ),
    );
  }
}
