import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/device_service.dart';
import 'theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final bool skipLogin = (prefs.getBool('citrisoil_logged_in') ?? false) &&
      (prefs.getBool('citrisoil_remember_me') ?? false);

  runApp(
    ChangeNotifierProvider(
      create: (_) => DeviceService(),
      child: CitriSoilApp(initialLoggedIn: skipLogin),
    ),
  );
}

class CitriSoilApp extends StatelessWidget {
  final bool initialLoggedIn;
  const CitriSoilApp({super.key, this.initialLoggedIn = false});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<DeviceService>().isDarkMode;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CitriSoil Monitor',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: initialLoggedIn ? const MainShell() : const AuthScreen(),
    );
  }
}