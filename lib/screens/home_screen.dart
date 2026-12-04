import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenMonitoring;
  const HomeScreen({super.key, required this.onOpenMonitoring});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DeviceService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;

    final latest = service.sessions.isNotEmpty ? service.sessions.first : null;
    final moist = latest?.avgMoisture ?? service.liveMoisture;
    final temp = latest?.avgTemp ?? service.liveTemp;
    final soilLabel = moist < 30 ? 'Dry soil' : (moist > 65 ? 'Wet soil' : 'Balanced soil');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Bar
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.lightBotanical,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.eco_outlined, color: AppColors.darkLeaf, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CitriSoil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text('SOIL MONITOR', style: AppTheme.monoStyle(context, size: 10)),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    CircleAvatar(radius: 3.5, backgroundColor: service.isOnline ? leaf : citrus),
                    const SizedBox(width: 6),
                    Text(
                      service.isOnline ? 'ESP32 online' : 'ESP32 standby',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: leaf),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Soil Overview Hero Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.lightBotanical,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FIELD STATUS', style: AppTheme.monoStyle(context, size: 10, color: AppColors.darkLeaf)),
                const SizedBox(height: 6),
                const Text(
                  'Soil overview',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(radius: 3.5, backgroundColor: AppColors.darkLeaf),
                      const SizedBox(width: 6),
                      Text(soilLabel, style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Based on the latest saved measurement.',
                  style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.75)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Latest readings', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Text(
                latest != null ? DateFormat('dd MMM · HH:mm').format(latest.timestamp).toUpperCase() : '--',
                style: AppTheme.monoStyle(context, size: 10),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2 Sensor Cards
          Row(
            children: [
              Expanded(
                child: _readingCard(
                  context,
                  index: '01',
                  title: 'Soil moisture',
                  value: moist.toStringAsFixed(1),
                  unit: '%',
                  subtitle: 'Last reading',
                  icon: Icons.water_drop_outlined,
                  accent: leaf,
                  accentBg: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _readingCard(
                  context,
                  index: '02',
                  title: 'Soil temperature',
                  value: temp.toStringAsFixed(1),
                  unit: '°C',
                  subtitle: 'Last reading',
                  icon: Icons.thermostat_outlined,
                  accent: citrus,
                  accentBg: isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Battery Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.battery_charging_full_rounded, size: 18, color: leaf),
                    const SizedBox(width: 8),
                    const Text('Battery', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const Spacer(),
                    Text(
                      '${service.batteryPercent}% · ${service.batteryVolt.toStringAsFixed(2)} V',
                      style: AppTheme.monoStyle(context, size: 12, color: isDark ? AppColors.darkText : AppColors.lightText, weight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: service.batteryPercent / 100.0,
                    minHeight: 6,
                    backgroundColor: border,
                    valueColor: AlwaysStoppedAnimation<Color>(leaf),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Last Measurement Card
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
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.access_time_rounded, size: 18, color: leaf),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Last measurement', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(
                      latest != null ? DateFormat('dd MMM yyyy · HH:mm').format(latest.timestamp) : '-',
                      style: AppTheme.monoStyle(context, size: 10),
                    ),
                  ],
                ),
                const Spacer(),
                Text('~10 s average', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: leaf)),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Primary CTA Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: onOpenMonitoring,
              style: ElevatedButton.styleFrom(
                backgroundColor: leaf,
                foregroundColor: isDark ? AppColors.darkCanvas : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              icon: const Icon(Icons.play_arrow_outlined, size: 20),
              label: const Text('Open monitoring', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _readingCard(
    BuildContext context, {
    required String index,
    required String title,
    required String value,
    required String unit,
    required String subtitle,
    required IconData icon,
    required Color accent,
    required Color accentBg,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: accentBg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 16, color: accent),
              ),
              const SizedBox(width: 8),
              Text(index, style: AppTheme.monoStyle(context, size: 11)),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(width: 3),
              Text(unit, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: accent)),
            ],
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: AppTheme.monoStyle(context, size: 10)),
        ],
      ),
    );
  }
}