import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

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

    final String soilLabel = moist < 35
        ? 'Dry soil · Needs irrigation'
        : (moist > 65 ? 'Wet soil · High moisture' : 'Balanced soil');
    final String soilAdvice = moist < 35
        ? 'Moisture is below the 35% citrus threshold. Schedule watering soon.'
        : (moist > 65
            ? 'Soil moisture is above 65%. Check root zone drainage.'
            : 'Optimal citrus root-zone moisture (35%–65%) and temperature.');

    final isLowBattery = service.batteryPercent <= 20 && !service.isCharging;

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
              GestureDetector(
                onTap: () => _showConnectionSheet(context, service),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      PulsingDot(
                        color: service.isOnline ? leaf : citrus,
                        active: service.isOnline,
                        size: 6,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        service.isOnline ? 'ESP32 online' : 'ESP32 standby',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: leaf),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.expand_more_rounded, size: 14, color: leaf),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Index 0: Soil Overview Hero Card
          StaggeredEntrance(
            index: 0,
            child: TopographicHeroCard(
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
                        CircleAvatar(
                          radius: 3.5,
                          backgroundColor: (moist < 35 || moist > 65) ? AppColors.darkCitrus : AppColors.darkLeaf,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          soilLabel,
                          style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    soilAdvice,
                    style: TextStyle(fontSize: 12, height: 1.4, color: Colors.white.withOpacity(0.78)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Index 1: Latest readings + 2 Sensor Cards
          StaggeredEntrance(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                Row(
                  children: [
                    Expanded(
                      child: _readingCard(
                        context,
                        index: '01',
                        title: 'Soil moisture',
                        value: moist,
                        unit: '%',
                        idealLabel: 'IDEAL 35–65%',
                        minScale: 0,
                        maxScale: 100,
                        idealStart: 35,
                        idealEnd: 65,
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
                        value: temp,
                        unit: '°C',
                        idealLabel: 'IDEAL 22–28°C',
                        minScale: 10,
                        maxScale: 45,
                        idealStart: 22,
                        idealEnd: 28,
                        icon: Icons.thermostat_outlined,
                        accent: citrus,
                        accentBg: isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Index 2: Battery Card & Last Measurement Card
          StaggeredEntrance(
            index: 2,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isLowBattery ? citrus.withOpacity(0.6) : border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            service.isCharging ? Icons.bolt_rounded : Icons.battery_charging_full_rounded,
                            size: 18,
                            color: isLowBattery ? citrus : leaf,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            service.isCharging ? 'Battery · Charging' : 'Battery',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          const Spacer(),
                          Text(
                            '${service.batteryPercent}% · ${service.batteryVolt.toStringAsFixed(2)} V',
                            style: AppTheme.monoStyle(
                              context,
                              size: 12,
                              color: isLowBattery ? citrus : (isDark ? AppColors.darkText : AppColors.lightText),
                              weight: FontWeight.w600,
                            ),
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
                          valueColor: AlwaysStoppedAnimation<Color>(isLowBattery ? citrus : leaf),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              latest != null ? 'Last measurement · ${latest.plantName}' : 'Last measurement',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              latest != null ? DateFormat('dd MMM yyyy · HH:mm').format(latest.timestamp) : '-',
                              style: AppTheme.monoStyle(context, size: 10),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('~10 s avg', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: leaf)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Index 3: Primary CTA Button dengan ScaleTapWrapper
          StaggeredEntrance(
            index: 3,
            child: ScaleTapWrapper(
              onTap: onOpenMonitoring,
              child: SizedBox(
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
            ),
          ),
        ],
      ),
    );
  }

  void _showConnectionSheet(BuildContext context, DeviceService service) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(color: border, borderRadius: BorderRadius.circular(4)),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.router_rounded, color: leaf, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Instrument Connection', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      Text(
                        service.isOnline ? 'Connected to 192.168.4.1' : 'Waiting for SoftAP link',
                        style: AppTheme.monoStyle(context, size: 10.5, color: service.isOnline ? leaf : citrus),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _stepRow(context, '01', 'Power on the CitriSoil Handheld unit until the TFT screen lights up.', muted),
              const SizedBox(height: 10),
              _stepRow(context, '02', 'Open phone Wi-Fi settings and connect to SSID "CitriSoil_ESP32".', muted),
              const SizedBox(height: 10),
              _stepRow(context, '03', 'Tap Refresh below to verify live RS485 and INA219 telemetry.', muted),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await service.fetchDeviceStatus();
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: leaf,
                    foregroundColor: isDark ? AppColors.darkCanvas : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Refresh connection', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stepRow(BuildContext context, String num, String desc, Color muted) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            num,
            style: AppTheme.monoStyle(
              context,
              size: 10,
              color: isDark ? AppColors.darkLeaf : AppColors.lightLeaf,
              weight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(desc, style: TextStyle(fontSize: 12.5, height: 1.35, color: muted))),
      ],
    );
  }

  Widget _readingCard(
    BuildContext context, {
    required String index,
    required String title,
    required double value,
    required String unit,
    required String idealLabel,
    required double minScale,
    required double maxScale,
    required double idealStart,
    required double idealEnd,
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
              AnimatedMetricText(
                value: value,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 3),
              Text(unit, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: accent)),
            ],
          ),
          const SizedBox(height: 10),
          IdealRangeBar(
            value: value,
            minScale: minScale,
            maxScale: maxScale,
            idealStart: idealStart,
            idealEnd: idealEnd,
            activeColor: accent,
          ),
          const SizedBox(height: 6),
          Text(idealLabel, style: AppTheme.monoStyle(context, size: 9.5)),
        ],
      ),
    );
  }
}