enum SessionState { idle, measuring, completed, stoppedEarly }

class SoilSession {
  final String id;
  final String plantName;
  final DateTime timestamp;
  final int durationSeconds;
  final double avgMoisture;
  final double minMoisture;
  final double maxMoisture;
  final double avgTemp;
  final double minTemp;
  final double maxTemp;

  SoilSession({
    required this.id,
    required this.plantName,
    required this.timestamp,
    required this.durationSeconds,
    required this.avgMoisture,
    required this.minMoisture,
    required this.maxMoisture,
    required this.avgTemp,
    required this.minTemp,
    required this.maxTemp,
  });

  factory SoilSession.fromJson(Map<String, dynamic> json) {
    final avgM = (json['kelembapan_rata'] as num?)?.toDouble() ?? 0.0;
    final avgT = (json['suhu_rata'] as num?)?.toDouble() ?? 0.0;
    return SoilSession(
      id: json['waktu']?.toString() ?? DateTime.now().toIso8601String(),
      plantName: json['tanaman']?.toString() ?? 'UMUM',
      timestamp: DateTime.now(),
      durationSeconds: ((json['durasi_menit'] as num?)?.toInt() ?? 1) * 10,
      avgMoisture: avgM,
      minMoisture: (json['kelembapan_min'] as num?)?.toDouble() ?? (avgM - 0.5),
      maxMoisture: (json['kelembapan_max'] as num?)?.toDouble() ?? (avgM + 0.4),
      avgTemp: avgT,
      minTemp: (json['suhu_min'] as num?)?.toDouble() ?? (avgT - 0.2),
      maxTemp: (json['suhu_max'] as num?)?.toDouble() ?? (avgT + 0.1),
    );
  }
}