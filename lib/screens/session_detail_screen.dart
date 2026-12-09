import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../models/soil_models.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class SessionDetailScreen extends StatefulWidget {
  final SoilSession session;
  const SessionDetailScreen({super.key, required this.session});

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  bool _showMoisture = true;
  int? _selectedSampleIdx;

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DeviceService>();
    final currentSession = service.sessions.firstWhere(
      (s) => s.id == widget.session.id || s.sessionId == widget.session.sessionId,
      orElse: () => widget.session,
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    final curveValues = _showMoisture
        ? currentSession.effectiveMoistureSamples
        : currentSession.effectiveTempSamples;
    final curveAccent = _showMoisture ? leaf : citrus;
    final curveUnit = _showMoisture ? '%' : ' °C';
    final activeIdx = curveValues.isEmpty
        ? 0
        : (_selectedSampleIdx != null && _selectedSampleIdx! < curveValues.length
            ? _selectedSampleIdx!
            : curveValues.length - 1);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back_rounded, size: 18, color: leaf),
                        const SizedBox(width: 6),
                        Text('History', style: TextStyle(color: leaf, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => _showEditMetadataDialog(context, service, currentSession),
                    icon: Icon(Icons.edit_note_rounded, color: leaf, size: 22),
                    tooltip: 'Edit plot & notes',
                  ),
                  IconButton(
                    onPressed: () => _confirmDeleteSession(context, service, currentSession),
                    icon: Icon(Icons.delete_outline_rounded, color: citrus, size: 21),
                    tooltip: 'Delete session',
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Text('03 / SESSION DETAIL', style: AppTheme.monoStyle(context, size: 10, color: leaf)),
              const SizedBox(height: 4),
              const Text('Measurement detail', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                DateFormat('dd MMM yyyy · HH:mm').format(currentSession.timestamp),
                style: AppTheme.monoStyle(context, size: 11),
              ),
              const SizedBox(height: 18),

              TopographicHeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('SAVED SESSION', style: AppTheme.monoStyle(context, size: 10, color: AppColors.darkLeaf)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            currentSession.plantName.toUpperCase(),
                            style: AppTheme.monoStyle(context, size: 9.5, color: Colors.white, weight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '~${currentSession.durationSeconds} s sampling window',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${currentSession.plantName} · FireBeetle 2 ESP32-E',
                      style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.75)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Field Notes Card
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Field notes', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  GestureDetector(
                    onTap: () => _showEditMetadataDialog(context, service, currentSession),
                    child: Text(
                      currentSession.notes.isEmpty ? '+ Add note' : 'Edit',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: leaf),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _showEditMetadataDialog(context, service, currentSession),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.notes_rounded, size: 18, color: leaf),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          currentSession.notes.isEmpty
                              ? 'No field notes recorded. Tap to add observation (e.g. soil condition, irrigation).'
                              : currentSession.notes,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: currentSession.notes.isEmpty ? muted : null,
                            fontStyle: currentSession.notes.isEmpty ? FontStyle.italic : FontStyle.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Average readings', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  Text('VERIFIED SENSOR', style: AppTheme.monoStyle(context, size: 9.5)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _avgCard(
                      context,
                      '01',
                      'Soil moisture',
                      currentSession.avgMoisture,
                      '%',
                      0,
                      100,
                      35,
                      65,
                      Icons.water_drop_outlined,
                      leaf,
                      isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _avgCard(
                      context,
                      '02',
                      'Soil temperature',
                      currentSession.avgTemp,
                      '°C',
                      10,
                      45,
                      22,
                      28,
                      Icons.thermostat_outlined,
                      citrus,
                      isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Grafik Per Pengukuran (Session Curve)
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
                            const Text('Session curve', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                            Text(
                              '${curveValues.length} POINTS · ${_showMoisture ? 'MOISTURE' : 'TEMPERATURE'}',
                              style: AppTheme.monoStyle(context, size: 9.5, color: curveAccent),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            _metricChip(
                              label: 'Moist',
                              active: _showMoisture,
                              activeColor: leaf,
                              borderColor: border,
                              inactiveColor: muted,
                              onTap: () => setState(() {
                                _showMoisture = true;
                                _selectedSampleIdx = null;
                              }),
                            ),
                            const SizedBox(width: 6),
                            _metricChip(
                              label: 'Temp',
                              active: !_showMoisture,
                              activeColor: citrus,
                              borderColor: border,
                              inactiveColor: muted,
                              onTap: () => setState(() {
                                _showMoisture = false;
                                _selectedSampleIdx = null;
                              }),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return GestureDetector(
                          onTapDown: (details) {
                            if (curveValues.isEmpty) return;
                            final dx = details.localPosition.dx;
                            final width = constraints.maxWidth;
                            int nearest = 0;
                            double bestDist = double.infinity;
                            for (int i = 0; i < curveValues.length; i++) {
                              final px = curveValues.length == 1
                                  ? width / 2
                                  : (i / (curveValues.length - 1)) * (width - 24) + 12;
                              final dist = (dx - px).abs();
                              if (dist < bestDist) {
                                bestDist = dist;
                                nearest = i;
                              }
                            }
                            HapticFeedback.selectionClick();
                            setState(() => _selectedSampleIdx = nearest);
                          },
                          child: SizedBox(
                            height: 120,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _SessionCurvePainter(
                                values: curveValues,
                                selectedIndex: activeIdx,
                                lineColor: curveAccent,
                                gridColor: border,
                                unit: curveUnit,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Point #${activeIdx + 1}', style: AppTheme.monoStyle(context, size: 10)),
                        Text(
                          '${curveValues[activeIdx].toStringAsFixed(1)}$curveUnit',
                          style: AppTheme.monoStyle(context, size: 10.5, color: curveAccent, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text('Sample range', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _rangeCard(
                context,
                'Soil moisture',
                Icons.water_drop_outlined,
                leaf,
                '${currentSession.minMoisture}%',
                '${currentSession.avgMoisture}%',
                '${currentSession.maxMoisture}%',
                surface,
                border,
              ),
              const SizedBox(height: 12),
              _rangeCard(
                context,
                'Soil temperature',
                Icons.thermostat_outlined,
                citrus,
                '${currentSession.minTemp} °C',
                '${currentSession.avgTemp} °C',
                '${currentSession.maxTemp} °C',
                surface,
                border,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricChip({
    required String label,
    required bool active,
    required Color activeColor,
    required Color borderColor,
    required Color inactiveColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? activeColor.withOpacity(0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? activeColor : borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? activeColor : inactiveColor,
          ),
        ),
      ),
    );
  }

  Future<void> _showEditMetadataDialog(
    BuildContext context,
    DeviceService service,
    SoilSession current,
  ) async {
    final plotCtrl = TextEditingController(text: current.plantName);
    final noteCtrl = TextEditingController(text: current.notes);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit session details', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: plotCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Plot / Plant name',
                hintText: 'e.g. Jeruk Keprok / Blok A-1',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Field notes (optional)',
                hintText: 'Add condition notes for this reading...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save changes')),
        ],
      ),
    );

    if (saved == true) {
      service.updateSessionMetadata(
        current.id,
        plantName: plotCtrl.text,
        notes: noteCtrl.text,
      );
    }

    plotCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _confirmDeleteSession(
    BuildContext context,
    DeviceService service,
    SoilSession current,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete measurement?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        content: Text(
          'Remove the ${DateFormat('dd MMM yyyy · HH:mm').format(current.timestamp)} (${current.plantName}) record from History?',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: citrus, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      service.deleteSession(current.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Widget _avgCard(
    BuildContext context,
    String idx,
    String title,
    double val,
    String unit,
    double minScale,
    double maxScale,
    double idealStart,
    double idealEnd,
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
              Text(val.toStringAsFixed(1), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(width: 3),
              Text(unit, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: accent)),
            ],
          ),
          const SizedBox(height: 10),
          IdealRangeBar(
            value: val,
            minScale: minScale,
            maxScale: maxScale,
            idealStart: idealStart,
            idealEnd: idealEnd,
            activeColor: accent,
          ),
          const SizedBox(height: 6),
          Text('Session average', style: AppTheme.monoStyle(context, size: 10)),
        ],
      ),
    );
  }

  Widget _rangeCard(
    BuildContext context,
    String title,
    IconData icon,
    Color accent,
    String min,
    String avg,
    String max,
    Color surface,
    Color border,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _miniStat(context, 'MIN', min, null),
              _miniStat(context, 'AVG', avg, accent),
              _miniStat(context, 'MAX', max, null),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(BuildContext context, String label, String val, Color? color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.monoStyle(context, size: 9)),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

class _SessionCurvePainter extends CustomPainter {
  final List<double> values;
  final int selectedIndex;
  final Color lineColor;
  final Color gridColor;
  final String unit;

  _SessionCurvePainter({
    required this.values,
    required this.selectedIndex,
    required this.lineColor,
    required this.gridColor,
    required this.unit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    const double topPad = 14;
    const double bottomPad = 12;
    final plotH = (size.height - topPad - bottomPad).clamp(1.0, size.height);

    for (int i = 0; i <= 2; i++) {
      final y = topPad + (plotH / 2) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.isEmpty) return;

    final minV = values.reduce((a, b) => a < b ? a : b) - 0.8;
    final maxV = values.reduce((a, b) => a > b ? a : b) + 0.8;
    final span = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

    const double padX = 12;
    final plotW = (size.width - padX * 2).clamp(1.0, size.width);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : padX + (i / (values.length - 1)) * plotW;
      final y = topPad + plotH - ((values[i] - minV) / span) * plotH;
      points.add(Offset(x, y));
    }

    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
    }

    for (int i = 0; i < points.length; i++) {
      final active = i == selectedIndex;
      if (active) {
        canvas.drawCircle(points[i], 6.5, Paint()..color = lineColor.withOpacity(0.22));
      }
      canvas.drawCircle(points[i], active ? 4.0 : 2.8, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(covariant _SessionCurvePainter oldDelegate) =>
      oldDelegate.selectedIndex != selectedIndex ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.values != values;
}