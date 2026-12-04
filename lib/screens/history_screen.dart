// lib/screens/history_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/soil_models.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import 'session_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool showMoisture = true;
  int selectedPointIndex = 0;

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DeviceService>();
    final sessions = service.sessions;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final accent = showMoisture ? leaf : citrus;

    final values = sessions.reversed.map((s) => showMoisture ? s.avgMoisture : s.avgTemp).toList();
    final avg = values.isEmpty ? 0.0 : values.reduce((a, b) => a + b) / values.length;
    final min = values.isEmpty ? 0.0 : values.reduce((a, b) => a < b ? a : b);
    final max = values.isEmpty ? 0.0 : values.reduce((a, b) => a > b ? a : b);
    final unit = showMoisture ? '%' : ' °C';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('03 / SAVED MEASUREMENTS', style: AppTheme.monoStyle(context, size: 10, color: leaf)),
          const SizedBox(height: 4),
          const Text('History', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            'Compare soil readings across saved sessions.',
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
          ),
          const SizedBox(height: 16),

          // Moisture / Temperature Switcher
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _tabBtn(context, 'Moisture', Icons.water_drop_outlined, showMoisture, () => setState(() => showMoisture = true)),
                _tabBtn(context, 'Temperature', Icons.thermostat_outlined, !showMoisture, () => setState(() => showMoisture = false)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Chart Card
          Container(
            padding: const EdgeInsets.all(18),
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
                    Text(showMoisture ? 'Soil moisture' : 'Soil temperature', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    Text('28 NOV · 04 DEC', style: AppTheme.monoStyle(context, size: 10)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 135,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _SparklinePainter(
                      values: values.isEmpty ? [41.3, 42.4, 42.8] : values,
                      lineColor: accent,
                      gridColor: border,
                      badgeBg: showMoisture ? (isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft) : (isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft),
                      unit: showMoisture ? '%' : '°C',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _statCol(context, 'AVG', '${avg.toStringAsFixed(1)}$unit', accent),
                    _statCol(context, 'MIN', '${min.toStringAsFixed(1)}$unit', isDark ? AppColors.darkText : AppColors.lightText),
                    _statCol(context, 'MAX', '${max.toStringAsFixed(1)}$unit', isDark ? AppColors.darkText : AppColors.lightText),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Measurement sessions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Text('RECENT', style: AppTheme.monoStyle(context, size: 10)),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: border),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sessions.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: border),
              itemBuilder: (context, i) {
                final item = sessions[i];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SessionDetailScreen(session: item)),
                  ),
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.access_time_rounded, size: 18, color: leaf),
                  ),
                  title: Text(DateFormat('dd MMM yyyy').format(item.timestamp), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  subtitle: Text('${DateFormat('HH:mm').format(item.timestamp)} · ~${item.durationSeconds} s average', style: AppTheme.monoStyle(context, size: 10)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${item.avgMoisture.toStringAsFixed(1)}% · ${item.avgTemp.toStringAsFixed(1)} °C',
                        style: AppTheme.monoStyle(context, size: 11, color: isDark ? AppColors.darkText : AppColors.lightText, weight: FontWeight.w600),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded, size: 18),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabBtn(BuildContext context, String label, IconData icon, bool active, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? (isDark ? AppColors.darkSurface : AppColors.lightSurface) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 12.5, fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCol(BuildContext context, String label, String val, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.monoStyle(context, size: 10)),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;
  final Color badgeBg;
  final String unit;

  _SparklinePainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
    required this.badgeBg,
    required this.unit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()..color = gridColor..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final y = (size.height / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.isEmpty) return;
    final minV = values.reduce((a, b) => a < b ? a : b) - 1.5;
    final maxV = values.reduce((a, b) => a > b ? a : b) + 1.5;
    final span = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1 ? size.width / 2 : (i / (values.length - 1)) * (size.width - 24) + 12;
      final y = size.height - ((values[i] - minV) / span) * (size.height - 28) - 10;
      points.add(Offset(x, y));
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], i == points.length - 1 ? 4.5 : 3.2, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}