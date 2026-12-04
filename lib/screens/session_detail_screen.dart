import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/soil_models.dart';
import '../theme/app_theme.dart';

class SessionDetailScreen extends StatelessWidget {
  final SoilSession session;
  const SessionDetailScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded, size: 18, color: leaf),
                    const SizedBox(width: 6),
                    Text(
                      'History',
                      style: TextStyle(color: leaf, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '03 / SESSION DETAIL',
                style: AppTheme.monoStyle(context, size: 10, color: leaf),
              ),
              const SizedBox(height: 4),
              const Text(
                'Measurement detail',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('dd MMM yyyy · HH:mm').format(session.timestamp),
                style: AppTheme.monoStyle(context, size: 11),
              ),
              const SizedBox(height: 18),

              // Hero Banner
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
                    Text(
                      'SAVED SESSION',
                      style: AppTheme.monoStyle(
                        context,
                        size: 10,
                        color: AppColors.darkLeaf,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '~${session.durationSeconds} s sampling window',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'FireBeetle 2 ESP32-E',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.75),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Average readings',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _avgCard(
                      context,
                      '01',
                      'Soil moisture',
                      session.avgMoisture.toStringAsFixed(1),
                      '%',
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
                      session.avgTemp.toStringAsFixed(1),
                      '°C',
                      Icons.thermostat_outlined,
                      citrus,
                      isDark
                          ? AppColors.darkCitrusSoft
                          : AppColors.lightCitrusSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text(
                'Sample range',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _rangeCard(
                context,
                'Soil moisture',
                Icons.water_drop_outlined,
                leaf,
                '${session.minMoisture}%',
                '${session.avgMoisture}%',
                '${session.maxMoisture}%',
                surface,
                border,
              ),
              const SizedBox(height: 12),
              _rangeCard(
                context,
                'Soil temperature',
                Icons.thermostat_outlined,
                citrus,
                '${session.minTemp} °C',
                '${session.avgTemp} °C',
                '${session.maxTemp} °C',
                surface,
                border,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avgCard(
    BuildContext context,
    String idx,
    String title,
    String val,
    String unit,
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
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 16, color: accent),
              ),
              const SizedBox(width: 8),
              Text(idx, style: AppTheme.monoStyle(context, size: 11)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                val,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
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

  Widget _miniStat(
    BuildContext context,
    String label,
    String val,
    Color? color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.monoStyle(context, size: 9)),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}