
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../models/soil_models.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class MonitoringScreen extends StatefulWidget {
  final VoidCallback onViewSavedSession;
  const MonitoringScreen({super.key, required this.onViewSavedSession});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  bool _showMoistureChart = true;
  static const List<int> _durationPresets = [1, 2, 3, 5];

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DeviceService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    final state = service.sessionState;
    final isMeasuring = state == SessionState.measuring;
    final isAveraged = isMeasuring && service.elapsedSeconds >= DeviceService.windowTargetSeconds;
    final progress = (service.elapsedSeconds / service.targetDurationSeconds).clamp(0.0, 1.0);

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

    final chartValues = _showMoistureChart ? service.liveMoistureSeries : service.liveTempSeries;
    final chartAccent = _showMoistureChart ? leaf : citrus;
    final chartUnit = _showMoistureChart ? '%' : ' °C';

    // Aksi utama saat lingkaran tengah ditekan
    final VoidCallback? onRingTap = isMeasuring
        ? () => service.stopMeasurement()
        : (service.isBatteryDepleted ? null : () => _showStartSetupSheet(context, service));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Monitoring', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            isMeasuring
                ? 'Tap the center ring to stop and save.'
                : (state == SessionState.completed
                    ? 'Review the average or tap the ring to measure again.'
                    : 'Tap the center ring to pick plot & duration and start.'),
            style: TextStyle(fontSize: 13, color: muted),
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
                      'SESSION · ${service.selectedPlant.toUpperCase()} (${service.selectedDurationMinutes}M)',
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
                      _statusRightLabel(state, isAveraged, service.selectedDurationMinutes),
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

            // Grafik Real-Time (Setiap 2 Detik saat Sesi Aktif)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _showMoistureChart ? 'Moisture stream' : 'Temperature stream',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          Text(
                            isMeasuring ? 'LIVE · EVERY 2S' : 'RECENT SAMPLES',
                            style: AppTheme.monoStyle(context, size: 9.5, color: chartAccent),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _chartChip(
                            label: 'Moist',
                            active: _showMoistureChart,
                            activeColor: leaf,
                            border: border,
                            onTap: () => setState(() => _showMoistureChart = true),
                          ),
                          const SizedBox(width: 6),
                          _chartChip(
                            label: 'Temp',
                            active: !_showMoistureChart,
                            activeColor: citrus,
                            border: border,
                            onTap: () => setState(() => _showMoistureChart = false),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 112,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _LiveStreamChartPainter(
                        values: chartValues,
                        lineColor: chartAccent,
                        gridColor: border,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${chartValues.length} SAMPLES',
                        style: AppTheme.monoStyle(context, size: 9.5),
                      ),
                      Text(
                        'Latest: ${chartValues.last.toStringAsFixed(1)}$chartUnit',
                        style: AppTheme.monoStyle(
                          context,
                          size: 10,
                          color: chartAccent,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Banner Peringatan Low-Battery Lockout / MQTT Standby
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
              icon: Icons.cloud_off_rounded,
              text: 'Waiting for ESP32 status on MQTT broker (${DeviceService.mqttBroker}:${DeviceService.mqttPort}).',
              color: citrus,
              bg: isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
            ),
            const SizedBox(height: 12),
          ],

          // Info / Progress Card & Aksi Sekunder
          if (state == SessionState.idle)
            _infoBox(context, Icons.touch_app_outlined, 'Tap Start in the center ring to choose plant & duration.')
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
                              : 'Sampling ${service.selectedPlant} (${service.selectedDurationMinutes} min target).',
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
              onTap: widget.onViewSavedSession,
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton.icon(
                  onPressed: widget.onViewSavedSession,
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

  Future<void> _showStartSetupSheet(BuildContext context, DeviceService service) async {
    String tempPlant = service.selectedPlant;
    int tempDuration = service.selectedDurationMinutes;
    final customPlants = List<String>.from(service.plantOptions);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
            final leafSoft = isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft;
            final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
            final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
            final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: border,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Start measurement',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select the plant/plot and target duration before starting.',
                    style: TextStyle(fontSize: 12.5, color: muted),
                  ),
                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('PLANT / PLOT', style: AppTheme.monoStyle(ctx, size: 10, color: leaf)),
                      GestureDetector(
                        onTap: () async {
                          final created = await _promptNewPlotName(ctx);
                          if (created != null && created.isNotEmpty) {
                            setModalState(() {
                              if (!customPlants.contains(created)) {
                                customPlants.add(created);
                              }
                              tempPlant = created;
                            });
                          }
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded, size: 15, color: leaf),
                            const SizedBox(width: 2),
                            Text(
                              'Add plot',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: leaf),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: customPlants.map((plant) {
                      final active = plant == tempPlant;
                      return GestureDetector(
                        onTap: () => setModalState(() => tempPlant = plant),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: active ? leafSoft : surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: active ? leaf : border),
                          ),
                          child: Text(
                            plant,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? leaf : muted,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  Text('DURATION (MINUTES)', style: AppTheme.monoStyle(ctx, size: 10, color: leaf)),
                  const SizedBox(height: 10),
                  Row(
                    children: _durationPresets.map((minVal) {
                      final active = minVal == tempDuration;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: minVal == _durationPresets.last ? 0 : 8),
                          child: GestureDetector(
                            onTap: () => setModalState(() => tempDuration = minVal),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active ? leafSoft : surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: active ? leaf : border),
                              ),
                              child: Text(
                                '$minVal min',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                  color: active ? leaf : muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        service.startMeasurement(
                          plantName: tempPlant,
                          durationMinutes: tempDuration,
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: Text(
                        'Start · $tempPlant ($tempDuration min)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<String?> _promptNewPlotName(BuildContext context) async {
    final ctrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add plot / plant', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Blok B-2 / Jeruk Bali'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return result;
  }

  Widget _chartChip({
    required String label,
    required bool active,
    required Color activeColor,
    required Color border,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? activeColor.withOpacity(0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? activeColor : border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? activeColor : border,
          ),
        ),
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

  String _statusRightLabel(SessionState state, bool isAveraged, int minutes) {
    switch (state) {
      case SessionState.idle:
        return 'Target: $minutes min';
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

class _LiveStreamChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;

  _LiveStreamChartPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (int i = 0; i <= 2; i++) {
      final y = (size.height / 2) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.isEmpty) return;

    final minV = values.reduce((a, b) => a < b ? a : b) - 1.0;
    final maxV = values.reduce((a, b) => a > b ? a : b) + 1.0;
    final span = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

    const double padX = 10;
    const double padY = 12;
    final plotW = (size.width - padX * 2).clamp(1.0, size.width);
    final plotH = (size.height - padY * 2).clamp(1.0, size.height);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : padX + (i / (values.length - 1)) * plotW;
      final y = padY + plotH - ((values[i] - minV) / span) * plotH;
      points.add(Offset(x, y));
    }

    if (points.length > 1) {
      final fillPath = Path()..moveTo(points.first.dx, padY + plotH);
      for (final p in points) {
        fillPath.lineTo(p.dx, p.dy);
      }
      fillPath.lineTo(points.last.dx, padY + plotH);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [lineColor.withOpacity(0.22), lineColor.withOpacity(0.0)],
        ).createShader(Rect.fromLTWH(0, padY, size.width, plotH));
      canvas.drawPath(fillPath, fillPaint);

      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(
        linePath,
        Paint()
          ..color = lineColor
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
    }

    for (int i = 0; i < points.length; i++) {
      final isLatest = i == points.length - 1;
      if (isLatest) {
        canvas.drawCircle(points[i], 7, Paint()..color = lineColor.withOpacity(0.22));
      }
      canvas.drawCircle(points[i], isLatest ? 4.2 : 2.6, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(covariant _LiveStreamChartPainter oldDelegate) {
    if (oldDelegate.lineColor != lineColor || oldDelegate.gridColor != gridColor) {
      return true;
    }
    if (oldDelegate.values.length != values.length) return true;
    for (int i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i]) return true;
    }
    return false;
  }
}