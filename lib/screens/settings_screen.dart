// lib/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/prayer_provider.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../services/background_service.dart';
import 'test_notification_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _fetchHour = 12;
  int _fetchMinute = 0;

  @override
  void initState() {
    super.initState();
    _fetchHour = StorageService.getFetchHour();
    _fetchMinute = StorageService.getFetchMinute();
  }

  String get _fetchTimeFormatted {
    final hour = _fetchHour % 12 == 0 ? 12 : _fetchHour % 12;
    final min = _fetchMinute.toString().padLeft(2, '0');
    final period = _fetchHour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $period';
  }

  void _pickFetchTime() async {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        color: const Color(0xFF1A2035),
        height: 300,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel',
                        style: TextStyle(color: Color(0xFF6C9EFF))),
                  ),
                  const Text('Auto-Fetch Time',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                  TextButton(
                    onPressed: () async {
                      await StorageService.saveFetchTime(
                          _fetchHour, _fetchMinute);
                      await BackgroundService.scheduleDailyFetch(
                          hour: _fetchHour, minute: _fetchMinute);
                      if (mounted) Navigator.pop(context);
                    },
                    child: const Text('Done',
                        style: TextStyle(
                            color: Color(0xFF6C9EFF),
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                initialDateTime: DateTime(
                    2000, 1, 1, _fetchHour, _fetchMinute),
                backgroundColor: const Color(0xFF1A2035),
                onDateTimeChanged: (dt) {
                  setState(() {
                    _fetchHour = dt.hour;
                    _fetchMinute = dt.minute;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _requestPermissions() async {
    final granted =
        await NotificationService().requestPermissions();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(granted
            ? '✅ Notification permissions granted'
            : '❌ Permission denied — please enable in Settings'),
        backgroundColor:
            granted ? const Color(0xFF1A2035) : Colors.red.shade900,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700),
        ),
      ),
      body: Consumer<PrayerProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _sectionLabel('Auto-Fetch'),
              const SizedBox(height: 10),
              _buildCard([
                _buildTile(
                  icon: Icons.schedule_rounded,
                  title: 'Daily fetch time',
                  subtitle:
                      'Prayer times auto-update at this time each day',
                  trailing: GestureDetector(
                    onTap: _pickFetchTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A0E1A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFF2A3550)),
                      ),
                      child: Text(
                        _fetchTimeFormatted,
                        style: const TextStyle(
                            color: Color(0xFF6C9EFF),
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              _sectionLabel('Notifications'),
              const SizedBox(height: 10),
              _buildCard([
                _buildTile(
                  icon: Icons.notifications_active_rounded,
                  title: 'Request permissions',
                  subtitle:
                      'Allow notifications for prayer reminders',
                  trailing: ElevatedButton(
                    onPressed: _requestPermissions,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C9EFF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text('Enable',
                        style: TextStyle(fontSize: 13)),
                  ),
                ),
                _divider(),
                _buildTile(
                  icon: Icons.cancel_rounded,
                  iconColor: Colors.redAccent,
                  title: 'Cancel all reminders',
                  subtitle: 'Remove all scheduled notifications',
                  trailing: ElevatedButton(
                    onPressed: () async {
                      await NotificationService()
                          .cancelAllNotifications();
                      if (mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                          content:
                              Text('All reminders cancelled'),
                          backgroundColor: Color(0xFF1A2035),
                        ));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.red.withOpacity(0.15),
                      foregroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text('Clear',
                        style: TextStyle(fontSize: 13)),
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              _sectionLabel('Data'),
              const SizedBox(height: 10),
              _buildCard([
                _buildTile(
                  icon: Icons.cloud_download_rounded,
                  title: 'Refresh now',
                  subtitle: 'Fetch fresh prayer times from server',
                  trailing: ElevatedButton(
                    onPressed: () => provider.fetchPrayerTimes(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C9EFF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text('Fetch',
                        style: TextStyle(fontSize: 13)),
                  ),
                ),
                _divider(),
                _buildTile(
                  icon: Icons.bug_report_rounded,
                  iconColor: Colors.amberAccent,
                  title: 'Test Notifications',
                  subtitle: 'Debug tools for notifications',
                  trailing: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TestNotificationScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.withOpacity(0.15),
                      foregroundColor: Colors.amberAccent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text('Open',
                        style: TextStyle(fontSize: 13)),
                  ),
                ),
              ]),
              const SizedBox(height: 32),
              Center(
                child: Text(
                  'Prayer Times v1.0.0\nData provided by AlAdhan API',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.25),
                      fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: Colors.white.withOpacity(0.4),
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A2035),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTile({
    required IconData icon,
    Color iconColor = const Color(0xFF6C9EFF),
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 3),
                Text(subtitle,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          trailing,
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(
        height: 1,
        color: Colors.white.withOpacity(0.06),
        indent: 16,
        endIndent: 16);
  }
}
