// lib/screens/home_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/prayer_provider.dart';
import '../models/prayer_time_model.dart';
import '../services/api_service.dart';
import '../widgets/prayer_card.dart';
import '../widgets/next_prayer_banner.dart';
import '../widgets/hijri_header.dart';
import '../services/notification_service.dart';
import 'location_screen.dart';
import 'settings_screen.dart';
import 'mosque_finder_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  Timer? _refreshTimer;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();

    // Request notification permissions
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().requestPermissions();
    });

    // Refresh every minute to update "next prayer" countdown
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Consumer<PrayerProvider>(
        builder: (context, provider, _) {
          return SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  _buildTopBar(context, provider),
                  Expanded(
                    child: _buildBody(context, provider),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, PrayerProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _openLocation(context),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2035),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFF2A3550), width: 1),
                    ),
                    child: const Icon(Icons.location_on_rounded,
                        color: Color(0xFF6C9EFF), size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.country,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Primary Location',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _openSettings(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A2035),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: const Color(0xFF2A3550), width: 1),
              ),
              child: const Icon(Icons.settings_rounded,
                  color: Color(0xFF6C9EFF), size: 20),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => provider.fetchPrayerTimes(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A2035),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: const Color(0xFF2A3550), width: 1),
              ),
              child: const Icon(Icons.refresh_rounded,
                  color: Color(0xFF6C9EFF), size: 20),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const MosqueFinderScreen())),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A2035),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: const Color(0xFF2A3550), width: 1),
              ),
              child: const Icon(Icons.mosque_rounded,
                  color: Color(0xFF6C9EFF), size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, PrayerProvider provider) {
    if (provider.status == LoadStatus.loading &&
        provider.prayerData == null) {
      return _buildLoading();
    }

    if (provider.status == LoadStatus.error &&
        provider.prayerData == null) {
      return _buildError(context, provider);
    }

    if (provider.prayerData == null) {
      return _buildError(context, provider);
    }

    return RefreshIndicator(
      color: const Color(0xFF6C9EFF),
      backgroundColor: const Color(0xFF1A2035),
      onRefresh: () => provider.fetchPrayerTimes(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            if (provider.prayerData != null)
              HijriHeader(prayerData: provider.prayerData!),
            const SizedBox(height: 16),
            if (provider.status == LoadStatus.offline)
              _buildOfflineBanner(),
            if (provider.nextPrayer != null)
              NextPrayerBanner(
                prayer: provider.nextPrayer!,
                timeRemaining: provider.timeToNextPrayer,
              ),
            const SizedBox(height: 20),
            ...provider.prayers.map((prayer) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PrayerCard(
                    prayer: prayer,
                    isNext: provider.nextPrayer?.name == prayer.name,
                    reminders: provider.reminders[prayer.name],
                    onReminderChanged: prayer.name == 'Sunrise'
                        ? null
                        : (settings) =>
                            provider.updateReminder(prayer.name, settings),
                  ),
                )),
            const SizedBox(height: 24),
            _buildFooter(provider),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0xFF1A2035),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF2A3550)),
            ),
            child: const Center(
              child: SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Color(0xFF6C9EFF),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Fetching prayer times...',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, PrayerProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF1A2035),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: const Center(
                child: Text('😞', style: TextStyle(fontSize: 36)),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Unable to load prayer times',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5), fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => provider.fetchPrayerTimes(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C9EFF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFF9500).withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF9500).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded,
              color: Color(0xFFFF9500), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Offline — showing cached data. Will update when connected.',
              style: TextStyle(
                color: const Color(0xFFFF9500).withOpacity(0.9),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(PrayerProvider provider) {
    return Column(
      children: [
        Divider(color: Colors.white.withOpacity(0.08)),
        const SizedBox(height: 8),
        Text(
          'Data by AlAdhan • ${_methodName(provider.method)}',
          style: TextStyle(
              color: Colors.white.withOpacity(0.3), fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String _methodName(int method) {
    final methods = ApiService.getCalculationMethods();
    return methods
            .firstWhere(
              (m) => m['id'] == method.toString(),
              orElse: () => {'name': 'Standard'},
            )['name'] ??
        'Standard';
  }

  void _openLocation(BuildContext context) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => const LocationScreen()));
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => const SettingsScreen()));
  }
}
