// lib/screens/main_shell.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/soil_models.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'monitoring_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DeviceService>().connectMqtt();
      }
    });
  }

  void _onNavigate(int index) {
    final service = context.read<DeviceService>();
    if (service.sessionState == SessionState.measuring && index != 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stop the session to return to the other tabs.')),
      );
      return;
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DeviceService>();
    final isMeasuring = service.sessionState == SessionState.measuring;
    if (isMeasuring && _currentIndex != 1) {
      _currentIndex = 1;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pages = [
      HomeScreen(onOpenMonitoring: () => _onNavigate(1)),
      MonitoringScreen(onViewSavedSession: () => _onNavigate(2)),
      const HistoryScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: isMeasuring
          ? Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, size: 15, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                  const SizedBox(width: 6),
                  Text(
                    'Stop the session to return to the other tabs.',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                  ),
                ],
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(0, Icons.home_outlined, 'Home'),
                  _navItem(1, Icons.monitor_heart_outlined, 'Monitoring'),
                  _navItem(2, Icons.show_chart_rounded, 'History'),
                  _navItem(3, Icons.tune_rounded, 'Settings'),
                ],
              ),
            ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final pillBg = isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return GestureDetector(
      onTap: () => _onNavigate(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            decoration: BoxDecoration(
              color: active ? pillBg : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 20, color: active ? activeColor : muted),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? activeColor : muted,
            ),
          ),
        ],
      ),
    );
  }
}