import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String _statusText = 'Initializing instrument...';

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final deviceService = context.read<DeviceService>();

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _statusText = 'Syncing device telemetry...');

    // Coba ambil pembacaan awal dari ESP32 & periksa sesi login secara paralel
    final prefsFuture = SharedPreferences.getInstance();
    final telemetryFuture = deviceService.fetchDeviceStatus();
    final minSplashDelay = Future.delayed(const Duration(milliseconds: 1100));

    final results = await Future.wait([prefsFuture, telemetryFuture, minSplashDelay]);
    final prefs = results[0] as SharedPreferences;

    final bool isLoggedIn = prefs.getBool('citrisoil_logged_in') ?? false;
    final bool rememberMe = prefs.getBool('citrisoil_remember_me') ?? false;

    if (!mounted) return;

    final Widget nextScreen = (isLoggedIn && rememberMe)
        ? const MainShell()
        : const AuthScreen();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => nextScreen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // Logo Badge
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.lightBotanical,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.eco_outlined,
                  color: AppColors.darkLeaf,
                  size: 34,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'CitriSoil',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'FIELD SOIL INSTRUMENT',
                style: AppTheme.monoStyle(context, size: 11, color: leaf),
              ),
              const Spacer(),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: leaf,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _statusText,
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}