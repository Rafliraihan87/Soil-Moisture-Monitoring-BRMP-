import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/soil_models.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import '../widgets/botanical_widgets.dart';

class SessionDetailScreen extends StatelessWidget {
  final SoilSession session;
  const SessionDetailScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DeviceService>();
    // Ambil versi sesi terbaru dari state agar perubahan metadata langsung terlihat
    final currentSession = service.sessions.firstWhere(
      (s) => s.id == session.id,
      orElse: () => session,
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: Back + Edit Metadata + Delete Session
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

              // Hero Banner dengan Motif Topografi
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

              // Field Notes Card (Editable Metadata)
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