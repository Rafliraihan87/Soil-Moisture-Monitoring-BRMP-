import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/device_service.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => DeviceService(),
      child: const CitriSoilApp(),
    ),
  );
}

class CitriSoilApp extends StatelessWidget {
  const CitriSoilApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<DeviceService>().isDarkMode;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CitriSoil Monitor',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}