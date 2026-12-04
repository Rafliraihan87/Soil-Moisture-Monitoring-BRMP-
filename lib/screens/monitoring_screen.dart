import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/soil_models.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';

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
        : (isMeasuring ? service.currentAvgMoisture : (service.sessions.isNotEmpty ? service.sessions.first.avgMoisture : service.liveMoisture));

    final displayTemp = state == SessionState.completed && service.lastCompletedSession != null
        ? service.lastCompletedSession!.avgTemp
        : (isMeasuring ? service.currentAvgTemp : (service.sessions.isNotEmpty ? service.sessions.first.avgTemp : service.liveTemp));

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
                ? 'The ESP32 is reading your soil sensors.'
                : (state == SessionState.completed
                    ? 'Review the average from your completed session.'
                    : 'Start a session to read your soil sensors.'),
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
          ),
          const SizedBox(height: 18),

          // Hero Measurement Session Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.lightBotanical,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('MEASUREMENT SESSION', style: AppTheme.monoStyle(context, size: 10, color: AppColors.darkLeaf)),
                    Row(
                      children: [
                        const Icon(Icons.battery_std_rounded, size: 14, color: AppColors.darkLeaf),
                        const SizedBox(width: 4),
                        Text('${service.batteryPercent}%', style: AppTheme.monoStyle(context, size: 11, color: Colors.white)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Circular Ring Indicator
                SizedBox(
                  width: 116,
                  height: 116,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 110,
                        height: 110,
                        child: CircularProgressIndicator(
                          value: isMeasuring ? progress : 0,
                          strokeWidth: 4,
                          backgroundColor: Colors.white.withOpacity(0.15),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.darkLeaf),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _ringTitle(state, service.elapsedSeconds),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _ringSubtitle(state, progress),
                            style: AppTheme.monoStyle(context, size: 9, color: AppColors.darkLeaf),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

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
                            const CircleAvatar(radius: 3.5, backgroundColor: AppColors.darkLeaf),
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
                  isMeasuring ? (isAveraged ? '~10 SECONDS' : 'SAMPLING') : '09:36',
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
                    displayMoist.toStringAsFixed(1),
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
                    displayTemp.toStringAsFixed(1),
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

          // Info / Progress Banner & Action Buttons
          if (state == SessionState.idle) ...[
            _infoBox(context, Icons.info_outline, 'The ESP32 samples only after you start a session.'),
            const SizedBox(height: 14),
            _primaryBtn(context, 'Start measurement', Icons.play_arrow_outlined, () => service.startMeasurement()),
          ] else if (state == SessionState.measuring) ...[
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
                              ? 'Stop to finish the session and save this average.'
                              : 'Sampling is in progress. An average needs about 10 seconds.',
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
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => service.stopMeasurement(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
                  foregroundColor: citrus,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                icon: const Icon(Icons.stop_rounded, size: 18),
                label: const Text('Stop measurement', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ] else if (state == SessionState.completed) ...[
            _infoBox(
              context,
              Icons.check_rounded,
              'Saved to History · ${DateFormat('dd MMM yyyy \'at\' HH:mm').format(DateTime.now())}.',
            ),
            const SizedBox(height: 14),
            _primaryBtn(context, 'Start new measurement', Icons.play_arrow_outlined, () => service.startMeasurement()),
            const SizedBox(height: 10),
            SizedBox(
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
          ] else if (state == SessionState.stoppedEarly) ...[
            _infoBox(context, Icons.info_outline, 'Stopped before a full averaging window. No result was saved.'),
            const SizedBox(height: 14),
            _primaryBtn(context, 'Start new measurement', Icons.play_arrow_outlined, () => service.startMeasurement()),
          ],
        ],
      ),
    );
  }

  String _ringTitle(SessionState state, int sec) {
    switch (state) {
      case SessionState.idle:
        return 'Ready';
      case SessionState.measuring:
        return '00:${sec.toString().padLeft(2, '0')}';
      case SessionState.completed:
        return 'Saved';
      case SessionState.stoppedEarly:
        return 'Ended';
    }
  }

  String _ringSubtitle(SessionState state, double progress) {
    switch (state) {
      case SessionState.idle:
        return 'MANUAL';
      case SessionState.measuring:
        return '${(progress * 100).round()}%';
      case SessionState.completed:
        return 'AVERAGED';
      case SessionState.stoppedEarly:
        return 'NO RESULT';
    }
  }

  String _statusPillLabel(SessionState state) {
    switch (state) {
      case SessionState.idle:
        return 'Idle';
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

  Widget _sensorBox(BuildContext context, String idx, String title, String val, String unit, String sub, IconData icon, Color accent, Color bg) {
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
              Text(val, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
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

  Widget _primaryBtn(BuildContext context, String label, IconData icon, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? AppColors.darkLeaf : AppColors.lightLeaf,
          foregroundColor: isDark ? AppColors.darkCanvas : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      ),
    );
  }
}