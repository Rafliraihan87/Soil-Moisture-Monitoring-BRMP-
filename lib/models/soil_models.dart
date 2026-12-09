enum SessionState { idle, measuring, completed, stoppedEarly }

class SoilSession {
  final String id;
  final String plantName;
  final String notes;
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
    this.plantName = 'Jeruk Keprok',
    this.notes = '',
    required this.timestamp,
    required this.durationSeconds,
    required this.avgMoisture,
    required this.minMoisture,
    required this.maxMoisture,
    required this.avgTemp,
    required this.minTemp,
    required this.maxTemp,
  });

  SoilSession copyWith({
    String? plantName,
    String? notes,
  }) {
    return SoilSession(
      id: id,
      plantName: plantName ?? this.plantName,
      notes: notes ?? this.notes,
      timestamp: timestamp,
      durationSeconds: durationSeconds,
      avgMoisture: avgMoisture,
      minMoisture: minMoisture,
      maxMoisture: maxMoisture,
      avgTemp: avgTemp,
      minTemp: minTemp,
      maxTemp: maxTemp,
    );
  }

  factory SoilSession.fromJson(Map<String, dynamic> json) {
    final m = (json['kelembapan'] as num?)?.toDouble() ?? 0.0;
    final t = (json['suhu'] as num?)?.toDouble() ?? 0.0;
    return SoilSession(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      plantName: json['tanaman']?.toString() ?? 'Jeruk Keprok',
      notes: json['catatan']?.toString() ?? '',
      timestamp: json['waktu'] != null
          ? DateTime.tryParse(json['waktu'].toString()) ?? DateTime.now()
          : DateTime.now(),
      durationSeconds: (json['durasi'] as num?)?.toInt() ?? 10,
      avgMoisture: m,
      minMoisture: (json['min_kelembapan'] as num?)?.toDouble() ?? m,
      maxMoisture: (json['max_kelembapan'] as num?)?.toDouble() ?? m,
      avgTemp: t,
      minTemp: (json['min_suhu'] as num?)?.toDouble() ?? t,
      maxTemp: (json['max_suhu'] as num?)?.toDouble() ?? t,
    );
  }
}