import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';
import 'session_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool showMoisture = true;
  String? selectedFilterPlot;
  int? selectedPointIndex;

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DeviceService>();
    final allSessions = service.sessions;

    final filterOptions = <String>{
      ...service.plantOptions,
      ...allSessions.map((s) => s.plantName),
    }.where((p) => p.trim().isNotEmpty).toList();

    final activePlot = (selectedFilterPlot != null && filterOptions.contains(selectedFilterPlot))
        ? selectedFilterPlot!
        : (filterOptions.isNotEmpty ? filterOptions.first : 'Jeruk Keprok');

    final sessions = allSessions
        .where((s) => s.plantName.toLowerCase() == activePlot.toLowerCase())
        .toList();

    final chronological = sessions.reversed.toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final accent = showMoisture ? leaf : citrus;

    final values = chronological.map((s) => showMoisture ? s.avgMoisture : s.avgTemp).toList();
    final activeIdx = values.isEmpty
        ? 0
        : (selectedPointIndex != null && selectedPointIndex! < values.length
            ? selectedPointIndex!
            : values.length - 1);

    final avg = values.isEmpty ? 0.0 : values.reduce((a, b) => a + b) / values.length;
    final min = values.isEmpty ? 0.0 : values.reduce((a, b) => a < b ? a : b);
    final max = values.isEmpty ? 0.0 : values.reduce((a, b) => a > b ? a : b);
    final unit = showMoisture ? '%' : ' °C';

    final dateRangeText = chronological.isNotEmpty
        ? '${DateFormat('dd MMM').format(chronological.first.timestamp).toUpperCase()} · ${DateFormat('dd MMM').format(chronological.last.timestamp).toUpperCase()}'
        : '--';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          const Text('History', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            'Readings grouped by plant or block ($activePlot).',
            style: TextStyle(fontSize: 13, color: muted),
          ),
          const SizedBox(height: 14),

          // Kategori Tanaman / Blok (Tanpa Opsi All)
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filterOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final plot = filterOptions[idx];
                final active = plot == activePlot;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      selectedFilterPlot = plot;
                      selectedPointIndex = null;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? (isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft) : surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: active ? leaf : border),
                    ),
                    child: Text(
                      plot,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? leaf : muted,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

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

          if (sessions.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: border),
              ),
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.eco_outlined, color: leaf, size: 24),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'No sessions for $activePlot',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Switch to another plant category or start a measurement for $activePlot.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: muted),
                  ),
                ],
              ),
            )
          else ...[
            // Grafik Khusus Tanaman Terpilih
            StaggeredEntrance(
              index: 0,
              child: Container(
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
                        Text(
                          '${showMoisture ? 'Moisture' : 'Temperature'} · $activePlot',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        Text(dateRangeText, style: AppTheme.monoStyle(context, size: 10)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return GestureDetector(
                          onTapDown: (details) {
                            if (values.isEmpty) return;
                            final dx = details.localPosition.dx;
                            final width = constraints.maxWidth;
                            int nearest = 0;
                            double bestDist = double.infinity;
                            for (int i = 0; i < values.length; i++) {
                              final px = values.length == 1
                                  ? width / 2
                                  : (i / (values.length - 1)) * (width - 36) + 18;
                              final dist = (dx - px).abs();
                              if (dist < bestDist) {
                                bestDist = dist;
                                nearest = i;
                              }
                            }
                            HapticFeedback.selectionClick();
                            setState(() => selectedPointIndex = nearest);
                          },
                          child: SizedBox(
                            height: 150,
                            width: double.infinity,
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey('$showMoisture-$activePlot-${values.length}'),
                              tween: Tween<double>(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 520),
                              curve: Curves.easeOutCubic,
                              builder: (_, drawProgress, __) {
                                return CustomPaint(
                                  painter: _InteractiveSparklinePainter(
                                    values: values,
                                    selectedIndex: activeIdx,
                                    drawProgress: drawProgress,
                                    lineColor: accent,
                                    gridColor: border,
                                    badgeBg: showMoisture
                                        ? (isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft)
                                        : (isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft),
                                    badgeTextColor: accent,
                                    unit: showMoisture ? '%' : ' °C',
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    if (chronological.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(DateFormat('dd MMM').format(chronological.first.timestamp).toUpperCase(), style: AppTheme.monoStyle(context, size: 9.5)),
                          Text(
                            DateFormat('dd MMM · HH:mm').format(chronological[activeIdx].timestamp).toUpperCase(),
                            style: AppTheme.monoStyle(context, size: 9.5, color: accent, weight: FontWeight.w600),
                          ),
                          Text(DateFormat('dd MMM').format(chronological.last.timestamp).toUpperCase(), style: AppTheme.monoStyle(context, size: 9.5)),
                        ],
                      ),
                    ],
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
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$activePlot sessions', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Text('${sessions.length} SESSIONS', style: AppTheme.monoStyle(context, size: 10)),
              ],
            ),
            const SizedBox(height: 12),

            StaggeredEntrance(
              index: 1,
              child: Container(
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
                    final sessionCurve = showMoisture ? item.effectiveMoistureSamples : item.effectiveTempSamples;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                      title: Text(
                        '${DateFormat('dd MMM yyyy').format(item.timestamp)} · ${item.plantName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${DateFormat('HH:mm').format(item.timestamp)} · ~${item.durationSeconds} s',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.monoStyle(context, size: 10),
                            ),
                            const SizedBox(height: 5),
                            SizedBox(
                              width: 72,
                              height: 18,
                              child: CustomPaint(
                                painter: _MiniSessionSparklinePainter(
                                  values: sessionCurve,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${item.avgMoisture.toStringAsFixed(1)}% · ${item.avgTemp.toStringAsFixed(1)} °C',
                            style: AppTheme.monoStyle(
                              context,
                              size: 10.5,
                              color: isDark ? AppColors.darkText : AppColors.lightText,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(Icons.chevron_right_rounded, size: 18),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: muted),
                const SizedBox(width: 6),
                Text(
                  'Tap any session to inspect its readings.',
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
              ],
            ),
          ],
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

class _MiniSessionSparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;

  _MiniSessionSparklinePainter({required this.values, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce((a, b) => a < b ? a : b);
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final span = (maxV - minV) < 0.01 ? 1.0 : (maxV - minV);

    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final y = size.height - ((values[i] - minV) / span) * (size.height - 4) - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniSessionSparklinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.values != values;
}

class _InteractiveSparklinePainter extends CustomPainter {
  final List<double> values;
  final int selectedIndex;
  final double drawProgress;
  final Color lineColor;
  final Color gridColor;
  final Color badgeBg;
  final Color badgeTextColor;
  final String unit;

  _InteractiveSparklinePainter({
    required this.values,
    required this.selectedIndex,
    this.drawProgress = 1.0,
    required this.lineColor,
    required this.gridColor,
    required this.badgeBg,
    required this.badgeTextColor,
    required this.unit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()..color = gridColor..strokeWidth = 1;
    const double topPad = 28;
    const double bottomPad = 14;
    final chartHeight = size.height - topPad - bottomPad;

    for (int i = 0; i <= 3; i++) {
      final y = topPad + (chartHeight / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.isEmpty) return;
    final minV = values.reduce((a, b) => a < b ? a : b) - 1.5;
    final maxV = values.reduce((a, b) => a > b ? a : b) + 1.5;
    final span = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : (i / (values.length - 1)) * (size.width - 36) + 18;
      final y = topPad + chartHeight - ((values[i] - minV) / span) * chartHeight;
      points.add(Offset(x, y));
    }

    if (points.length > 1 && drawProgress > 0.85) {
      final areaPath = Path()..moveTo(points.first.dx, topPad + chartHeight);
      for (final p in points) {
        areaPath.lineTo(p.dx, p.dy);
      }
      areaPath.lineTo(points.last.dx, topPad + chartHeight);
      areaPath.close();

      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [lineColor.withOpacity(0.18), lineColor.withOpacity(0.0)],
        ).createShader(Rect.fromLTWH(0, topPad, size.width, chartHeight));
      canvas.drawPath(areaPath, areaPaint);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final fullPath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      fullPath.lineTo(points[i].dx, points[i].dy);
    }

    final animatedPath = Path();
    for (final metric in fullPath.computeMetrics()) {
      animatedPath.addPath(
        metric.extractPath(0, metric.length * drawProgress),
        Offset.zero,
      );
    }
    canvas.drawPath(animatedPath, linePaint);

    if (drawProgress > 0.85) {
      for (int i = 0; i < points.length; i++) {
        final isSelected = i == selectedIndex;
        if (isSelected) {
          canvas.drawLine(
            Offset(points[i].dx, topPad),
            Offset(points[i].dx, topPad + chartHeight),
            Paint()..color = lineColor.withOpacity(0.35)..strokeWidth = 1.2,
          );
          canvas.drawCircle(points[i], 7, Paint()..color = lineColor.withOpacity(0.22));
        }
        canvas.drawCircle(points[i], isSelected ? 4.5 : 3.2, Paint()..color = lineColor);
      }

      final activePoint = points[selectedIndex];
      final labelText = '${values[selectedIndex].toStringAsFixed(1)}$unit';
      final textPainter = TextPainter(
        text: TextSpan(
          text: labelText,
          style: TextStyle(color: badgeTextColor, fontSize: 10.5, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pillW = textPainter.width + 14;
      final pillH = textPainter.height + 6;
      final pillX = (activePoint.dx - pillW / 2).clamp(4.0, size.width - pillW - 4.0);
      final pillY = (activePoint.dy - pillH - 10).clamp(2.0, size.height - pillH);

      final pillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(pillX, pillY, pillW, pillH),
        const Radius.circular(8),
      );
      canvas.drawRRect(pillRect, Paint()..color = badgeBg);
      canvas.drawRRect(
        pillRect,
        Paint()
          ..color = lineColor.withOpacity(0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      textPainter.paint(canvas, Offset(pillX + 7, pillY + 3));
    }
  }

  @override
  bool shouldRepaint(covariant _InteractiveSparklinePainter oldDelegate) =>
      oldDelegate.selectedIndex != selectedIndex ||
      oldDelegate.drawProgress != drawProgress ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.values != values;
}