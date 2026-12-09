
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _userName = 'Field Operator';
  String _userEmail = 'operator@citrisoil.id';
  String _userRole = 'Field Operator';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    setState(() {
      _userName = (firebaseUser?.displayName?.isNotEmpty == true)
          ? firebaseUser!.displayName!
          : (prefs.getString('citrisoil_user_name') ?? 'Field Operator');

      _userEmail = firebaseUser?.email ??
          prefs.getString('citrisoil_user_email') ??
          'operator@citrisoil.id';

      _userRole =
          prefs.getString('citrisoil_user_role') ?? 'Field Operator';
    });
  }

  Future<void> _showEditProfileDialog() async {
    final nameCtrl = TextEditingController(text: _userName);
    final roleCtrl = TextEditingController(text: _userRole);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Edit profile',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: roleCtrl,
              textCapitalization: TextCapitalization.words,
              decoration:
                  const InputDecoration(labelText: 'Role / Position'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();

      final newName = nameCtrl.text.trim();
      final newRole = roleCtrl.text.trim().isEmpty
          ? 'Field Operator'
          : roleCtrl.text.trim();

      await FirebaseAuth.instance.currentUser?.updateDisplayName(newName);
      await prefs.setString('citrisoil_user_name', newName);
      await prefs.setString('citrisoil_user_role', newRole);

      if (!mounted) return;

      setState(() {
        _userName = newName;
        _userRole = newRole;
      });
    }

    nameCtrl.dispose();
    roleCtrl.dispose();
  }

  // DEVICE INFORMATION
  void _showDeviceInformation() {
    final service = context.read<DeviceService>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.memory_rounded, size: 22),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Device Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoItem(
                label: 'Microcontroller',
                value: 'FireBeetle 2 ESP32-E',
              ),
              _InfoItem(
                label: 'Sensor',
                value: 'RS485 Modbus Soil Sensor',
              ),
              _InfoItem(
                label: 'Communication',
                value: 'Wi-Fi',
              ),
              _InfoItem(
                label: 'Data Protocol',
                value: 'MQTT',
              ),
              _InfoItem(
                label: 'Monitoring Parameters',
                value: 'Soil Moisture & Temperature',
              ),
              _InfoItem(
                label: 'Battery Voltage',
                value: '${service.batteryVolt.toStringAsFixed(2)} V',
              ),
              _InfoItem(
                label: 'Battery Level',
                value: '${service.batteryPercent}%',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // ABOUT APPLICATION
  void _showAboutApplication() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 22),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'About CitriSoil Monitor',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AboutSection(
                title: 'Application Overview',
                description:
                    'CitriSoil Monitor is an IoT-based monitoring application '
                    'designed to monitor soil moisture and temperature in real time.',
              ),
              const SizedBox(height: 18),
              _AboutSection(
                title: 'Purpose of the Device',
                description:
                    'This device is designed to help users monitor soil conditions '
                    'by collecting moisture and temperature data. It provides '
                    'information that helps users understand changes in soil conditions.',
              ),
              const SizedBox(height: 18),
              _AboutSection(
                title: 'How It Works',
                description:
                    'The ESP32 reads data from the RS485 Modbus soil sensor. '
                    'The collected measurements are transmitted through Wi-Fi '
                    'using the MQTT protocol. The application receives and '
                    'displays the data for monitoring.',
              ),
              const SizedBox(height: 18),
              _AboutSection(
                title: 'Main Features',
                description:
                    '• Real-time soil moisture monitoring\n'
                    '• Soil temperature monitoring\n'
                    '• Battery status information\n'
                    '• Device connectivity status\n'
                    '• Historical sensor data monitoring\n'
                    '• Light and dark appearance modes',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DeviceService>();
    final isDark = service.isDarkMode;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final iconBg =
        isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    final initials = _userName
        .split(' ')
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0].toUpperCase())
        .join();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '04 / PREFERENCES',
            style: AppTheme.monoStyle(
              context,
              size: 10,
              color: leaf,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Account, device connections, battery and appearance.',
            style: TextStyle(fontSize: 13, color: muted),
          ),
          const SizedBox(height: 18),

          // ACCOUNT PROFILE
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.lightBotanical,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials.isEmpty ? 'CS' : initials,
                    style: const TextStyle(
                      color: AppColors.darkLeaf,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _userEmail,
                        style: AppTheme.monoStyle(context, size: 10.5),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _userRole.toUpperCase(),
                          style: AppTheme.monoStyle(
                            context,
                            size: 9,
                            color: leaf,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _showEditProfileDialog,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: leaf,
                  ),
                  tooltip: 'Edit profile',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // DEVICE
          _sectionHeader(context, 'Device', '01 / HARDWARE'),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: _iconBox(
                    Icons.memory_rounded,
                    iconBg,
                    leaf,
                  ),
                  title: const Text(
                    'FireBeetle 2 ESP32-E',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: Text(
                    'RS485 Modbus soil sensor',
                    style: AppTheme.monoStyle(context, size: 10),
                  ),
                ),
                Divider(height: 1, color: border),
                ListTile(
                  leading: _iconBox(
                    Icons.battery_charging_full_rounded,
                    iconBg,
                    leaf,
                  ),
                  title: const Text(
                    'Battery',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: Text(
                    '${service.batteryVolt.toStringAsFixed(2)} V',
                    style: AppTheme.monoStyle(context, size: 10),
                  ),
                  trailing: Text(
                    '${service.batteryPercent}%',
                    style: AppTheme.monoStyle(
                      context,
                      size: 12,
                      color: leaf,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // CONNECTIVITY
          _sectionHeader(context, 'Connectivity', '02 / NETWORK'),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: _iconBox(
                    Icons.wifi_rounded,
                    iconBg,
                    leaf,
                  ),
                  title: const Text(
                    'Local Wi-Fi',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: Text(
                    'GET /data',
                    style: AppTheme.monoStyle(context, size: 10),
                  ),
                  trailing: Text(
                    service.isOnline ? 'Connected' : 'Standby',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: leaf,
                    ),
                  ),
                ),
                Divider(height: 1, color: border),
                ListTile(
                  leading: _iconBox(
                    Icons.link_rounded,
                    iconBg,
                    leaf,
                  ),
                  title: const Text(
                    'MQTT',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: Text(
                    'mqtt.jestro.id',
                    style: AppTheme.monoStyle(context, size: 10),
                  ),
                  trailing: Text(
                    service.isMqttConnected ? 'Connected' : 'Offline',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: leaf,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // APPEARANCE
          _sectionHeader(context, 'Appearance', '03 / DISPLAY'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _themeBtn(
                  context,
                  'Light',
                  Icons.wb_sunny_outlined,
                  !isDark,
                  () => service.toggleTheme(false),
                ),
                _themeBtn(
                  context,
                  'Dark',
                  Icons.nightlight_round,
                  isDark,
                  () => service.toggleTheme(true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // APPLICATION
          const Text(
            'Application',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: _iconBox(
                    Icons.memory_rounded,
                    iconBg,
                    leaf,
                  ),
                  title: const Text(
                    'Device Information',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: const Text(
                    'Hardware specifications and sensors',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: muted,
                  ),
                  onTap: _showDeviceInformation,
                ),
                Divider(height: 1, color: border),
                ListTile(
                  leading: _iconBox(
                    Icons.info_outline_rounded,
                    iconBg,
                    leaf,
                  ),
                  title: const Text(
                    'About This Application',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: const Text(
                    'Application overview and purpose',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: muted,
                  ),
                  onTap: _showAboutApplication,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // LOGOUT
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AuthScreen(),
                  ),
                  (_) => false,
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: citrus,
                side: BorderSide(color: citrus),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text(
                'Log out',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(
    BuildContext context,
    String title,
    String tag,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          tag,
          style: AppTheme.monoStyle(context, size: 10),
        ),
      ],
    );
  }

  Widget _iconBox(IconData icon, Color bg, Color fg) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 18, color: fg),
    );
  }

  Widget _themeBtn(
    BuildContext context,
    String label,
    IconData icon,
    bool active,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? (isDark
                    ? AppColors.darkSurface
                    : AppColors.lightSurface)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight:
                      active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// DEVICE INFORMATION ITEM
class _InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _InfoItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ABOUT APPLICATION SECTION
class _AboutSection extends StatelessWidget {
  final String title;
  final String description;

  const _AboutSection({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: const TextStyle(
            fontSize: 12,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
