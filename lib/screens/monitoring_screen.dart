import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/soil_models.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class MonitoringScreen extends StatelessWidget {
  final VoidCallback onViewSavedSession;
  const MonitoringScreen({super.key, required this.onViewSavedSession});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DeviceService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final state = service.sessionState;
    final isMeasuring = state == SessionState.measuring;
    final isAveraged = isMeasuring && service.elapsedSeconds >= DeviceService.windowTargetSeconds;
    final progress = (service.elapsedSeconds / DeviceService.windowTargetSeconds).clamp(0.0, 1.0);

    final displayMoist = state == SessionState.completed && service.lastCompletedSession != null
        ? service.lastCompletedSession!.avgMoisture
        : (isMeasuring
            ? service.currentAvgMoisture
            : (service.sessions.isNotEmpty ? service.sessions.first.avgMoisture : service.liveMoisture));

    final displayTemp = state == SessionState.completed && service.lastCompletedSession != null
        ? service.lastCompletedSession!.avgTemp
        : (isMeasuring
            ? service.currentAvgTemp
            : (service.sessions.isNotEmpty ? service.sessions.first.avgTemp : service.liveTemp));

    // Aksi utama saat lingkaran tengah ditekan
    final VoidCallback? onRingTap = isMeasuring
        ? () => service.stopMeasurement()
        : (service.isBatteryDepleted ? null : () => service.startMeasurement());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('02 / FIELD INSTRUMENT', style: AppTheme.monoStyle(context, size: 10, color: leaf)),
          const SizedBox(height: 4),
          const Text('Monitoring', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            isMeasuring
                ? 'Tap the center ring to stop and save.'
                : (state == SessionState.completed
                    ? 'Review the average or tap the ring to measure again.'
                    : 'Tap the center ring to read your soil sensors.'),
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
          ),
          const SizedBox(height: 14),

          // Plot / Plant Selector Chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: service.plantOptions.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                if (idx == service.plantOptions.length) {
                  return GestureDetector(
                    onTap: isMeasuring ? null : () => _showAddPlotDialog(context, service),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.add_rounded, size: 15, color: leaf),
                          const SizedBox(width: 4),
                          Text('Add plot', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: leaf)),
                        ],
                      ),
                    ),
                  );
                }
                final plant = service.plantOptions[idx];
                final active = plant == service.selectedPlant;
                return GestureDetector(
                  onTap: isMeasuring ? null : () => service.selectPlant(plant),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? (isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft) : surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: active ? leaf : border),
                    ),
                    child: Text(
                      plant,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? leaf : (isDark ? AppColors.darkMuted : AppColors.lightMuted),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Hero Measurement Session Box dengan Tombol Lingkaran Interaktif di Tengah
          TopographicHeroCard(
            borderRadius: 24,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SESSION · ${service.selectedPlant.toUpperCase()}',
                      style: AppTheme.monoStyle(context, size: 10, color: AppColors.darkLeaf),
                    ),
                    Row(
                      children: [
                        Icon(
                          service.isBatteryDepleted ? Icons.battery_alert_rounded : Icons.battery_std_rounded,
                          size: 14,
                          color: service.isBatteryDepleted ? AppColors.darkCitrus : AppColors.darkLeaf,
                        ),
                        const SizedBox(width: 4),
                        Text('${service.batteryPercent}%', style: AppTheme.monoStyle(context, size: 11, color: Colors.white)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Interactive Center Control Ring (Start / Stop)
                ScaleTapWrapper(
                  onTap: onRingTap,
                  child: SonarRippleRing(
                    active: isMeasuring,
                    color: AppColors.darkLeaf,
                    size: 148,
                    child: Container(
                      width: 122,
                      height: 122,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isMeasuring
                            ? AppColors.darkCitrus.withOpacity(0.14)
                            : Colors.white.withOpacity(0.08),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 116,
                            height: 116,
                            child: CircularProgressIndicator(
                              value: isMeasuring ? progress : 1.0,
                              strokeWidth: 4,
                              backgroundColor: Colors.white.withOpacity(0.15),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isMeasuring
                                    ? AppColors.darkLeaf
                                    : (service.isBatteryDepleted ? Colors.white30 : AppColors.darkLeaf.withOpacity(0.65)),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!isMeasuring) ...[
                                Icon(
                                  state == SessionState.idle ? Icons.play_arrow_rounded : Icons.refresh_rounded,
                                  color: service.isBatteryDepleted ? Colors.white38 : AppColors.darkLeaf,
                                  size: 24,
                                ),
                                const SizedBox(height: 1),
                              ],
                              Text(
                                _ringTitle(state, service.elapsedSeconds),
                                style: TextStyle(
                                  fontSize: isMeasuring ? 22 : 19,
                                  fontWeight: FontWeight.w700,
                                  color: service.isBatteryDepleted && !isMeasuring ? Colors.white54 : Colors.white,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isMeasuring) ...[
                                    const Icon(Icons.stop_rounded, size: 11, color: AppColors.darkCitrus),
                                    const SizedBox(width: 2),
                                  ],
                                  Text(
                                    _ringSubtitle(state, service.isBatteryDepleted),
                                    style: AppTheme.monoStyle(
                                      context,
                                      size: 8.5,
                                      color: isMeasuring ? AppColors.darkCitrus : AppColors.darkLeaf,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Footer Pills inside Hero Box
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          if (isMeasuring) ...[
                            const PulsingDot(color: AppColors.darkLeaf, size: 6),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            _statusPillLabel(state),
                            style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _statusRightLabel(state, isAveraged),
                      style: AppTheme.monoStyle(context, size: 10, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (state != SessionState.stoppedEarly) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  state == SessionState.completed
                      ? 'Average result'
                      : (isAveraged ? 'Current window average' : (isMeasuring ? 'Live readings' : 'Last saved readings')),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                Text(
                  isMeasuring ? (isAveraged ? '~10 SECONDS' : 'SAMPLING') : 'SAVED',
                  style: AppTheme.monoStyle(context, size: 10),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _sensorBox(
                    context,
                    '01',
                    'Soil moisture',
                    displayMoist,
                    '%',
                    isMeasuring ? (isAveraged ? 'Window average' : 'Live sample') : 'Session average',
                    Icons.water_drop_outlined,
                    leaf,
                    isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _sensorBox(
                    context,
                    '02',
                    'Soil temperature',
                    displayTemp,
                    '°C',
                    isMeasuring ? (isAveraged ? 'Window average' : 'Live sample') : 'Session average',
                    Icons.thermostat_outlined,
                    citrus,
                    isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],

          // Banner Peringatan Low-Battery Lockout / Wi-Fi Standby
          if (service.isBatteryDepleted) ...[
            _alertBanner(
              context,
              icon: Icons.battery_alert_rounded,
              text: 'Device battery depleted (${service.batteryVolt.toStringAsFixed(2)}V). Connect charger to continue.',
              color: citrus,
              bg: isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
            ),
            const SizedBox(height: 12),
          ] else if (!service.isOnline && state == SessionState.idle) ...[
            _alertBanner(
              context,
              icon: Icons.wifi_off_rounded,
              text: 'Connect to CitriSoil_ESP32 Wi-Fi (192.168.4.1) to sync live hardware sampling.',
              color: citrus,
              bg: isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
            ),
            const SizedBox(height: 12),
          ],

          // Info / Progress Card & Aksi Sekunder (tanpa tombol Start/Stop ganda di bawah)
          if (state == SessionState.idle)
            _infoBox(context, Icons.touch_app_outlined, 'Tap Start in the center ring above to begin sampling.')
          else if (state == SessionState.measuring)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.monitor_heart_outlined, size: 18, color: leaf),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isAveraged
                              ? 'Window complete. Tap the center ring to stop and save.'
                              : 'Sampling in progress. Keep probe steady for ~10 seconds.',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 4,
                      backgroundColor: border,
                      valueColor: AlwaysStoppedAnimation<Color>(leaf),
                    ),
                  ),
                ],
              ),
            )
          else if (state == SessionState.completed) ...[
            _infoBox(
              context,
              Icons.check_rounded,
              'Saved to History (${service.selectedPlant}) · ${DateFormat('dd MMM yyyy \'at\' HH:mm').format(DateTime.now())}.',
            ),
            const SizedBox(height: 12),
            ScaleTapWrapper(
              onTap: onViewSavedSession,
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton.icon(
                  onPressed: onViewSavedSession,
                  style: TextButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                    foregroundColor: leaf,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('View saved session', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ] else if (state == SessionState.stoppedEarly)
            _infoBox(context, Icons.info_outline, 'Stopped before a full 10 s window. Tap Restart in the ring to try again.'),
        ],
      ),
    );
  }

  void _showAddPlotDialog(BuildContext context, DeviceService service) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add plot / plant', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Blok B-2 / Jeruk Bali'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isNotEmpty) {
                service.selectPlant(name);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _ringTitle(SessionState state, int sec) {
    switch (state) {
      case SessionState.idle:
        return 'Start';
      case SessionState.measuring:
        return '00:${sec.toString().padLeft(2, '0')}';
      case SessionState.completed:
      case SessionState.stoppedEarly:
        return 'Restart';
    }
  }

  String _ringSubtitle(SessionState state, bool batteryDepleted) {
    if (batteryDepleted && state != SessionState.measuring) return 'LOCKED';
    switch (state) {
      case SessionState.idle:
        return 'TAP TO START';
      case SessionState.measuring:
        return 'TAP TO STOP';
      case SessionState.completed:
        return 'SAVED · NEW';
      case SessionState.stoppedEarly:
        return 'ENDED · NEW';
    }
  }

  String _statusPillLabel(SessionState state) {
    switch (state) {
      case SessionState.idle:
        return 'Ready';
      case SessionState.measuring:
        return 'Measuring';
      case SessionState.completed:
        return 'Completed';
      case SessionState.stoppedEarly:
        return 'Stopped early';
    }
  }

  String _statusRightLabel(SessionState state, bool isAveraged) {
    switch (state) {
      case SessionState.idle:
        return 'No live sampling';
      case SessionState.measuring:
        return isAveraged ? 'Average available' : 'First ~10 s window';
      case SessionState.completed:
        return 'Session saved';
      case SessionState.stoppedEarly:
        return 'Session not saved';
    }
  }

  Widget _sensorBox(
    BuildContext context,
    String idx,
    String title,
    double val,
    String unit,
    String sub,
    IconData icon,
    Color accent,
    Color bg,
  ) {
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
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 16, color: accent),
              ),
              const SizedBox(width: 8),
              Text(idx, style: AppTheme.monoStyle(context, size: 11)),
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
                value: val,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 3),
              Text(unit, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: accent)),
            ],
          ),
          const SizedBox(height: 8),
          Text(sub, style: AppTheme.monoStyle(context, size: 10)),
        ],
      ),
    );
  }

  Widget _alertBanner(BuildContext context, {required IconData icon, required String text, required Color color, required Color bg}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _infoBox(BuildContext context, IconData icon, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: isDark ? AppColors.darkLeaf : AppColors.lightLeaf),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}