enum SessionState { idle, measuring, completed, stoppedEarly }

class SoilSession {
  final String id;
  final String sessionId;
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
  final List<double> moistureSamples;
  final List<double> tempSamples;

  SoilSession({
    required this.id,
    String? sessionId,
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
    this.moistureSamples = const [],
    this.tempSamples = const [],
  }) : sessionId = (sessionId != null && sessionId.isNotEmpty) ? sessionId : id;

  List<double> get effectiveMoistureSamples {
    if (moistureSamples.isNotEmpty) return moistureSamples;
    if ((minMoisture - maxMoisture).abs() < 0.01) return [avgMoisture, avgMoisture];
    return [minMoisture, avgMoisture, maxMoisture];
  }

  List<double> get effectiveTempSamples {
    if (tempSamples.isNotEmpty) return tempSamples;
    if ((minTemp - maxTemp).abs() < 0.01) return [avgTemp, avgTemp];
    return [minTemp, avgTemp, maxTemp];
  }

  SoilSession copyWith({
    String? plantName,
    String? notes,
    List<double>? moistureSamples,
    List<double>? tempSamples,
  }) {
    return SoilSession(
      id: id,
      sessionId: sessionId,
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
      moistureSamples: moistureSamples ?? this.moistureSamples,
      tempSamples: tempSamples ?? this.tempSamples,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_id': sessionId,
      'tanaman': plantName,
      'catatan': notes,
      'waktu': timestamp.toIso8601String(),
      'durasi': durationSeconds,
      'kelembapan_rata': avgMoisture,
      'min_kelembapan': minMoisture,
      'max_kelembapan': maxMoisture,
      'suhu_rata': avgTemp,
      'min_suhu': minTemp,
      'max_suhu': maxTemp,
      'sampel_kelembapan': moistureSamples,
      'sampel_suhu': tempSamples,
    };
  }

  factory SoilSession.fromJson(Map<String, dynamic> json) {
    final m = (json['kelembapan_rata'] as num?)?.toDouble() ??
        (json['kelembapan'] as num?)?.toDouble() ??
        0.0;
    final t = (json['suhu_rata'] as num?)?.toDouble() ??
        (json['suhu'] as num?)?.toDouble() ??
        0.0;

    int durSec = 10;
    if (json['durasi_detik'] != null) {
      durSec = (json['durasi_detik'] as num).toInt();
    } else if (json['durasi'] != null) {
      durSec = (json['durasi'] as num).toInt();
    } else if (json['durasi_menit'] != null) {
      durSec = (json['durasi_menit'] as num).toInt() * 60;
    }

    final parsedTime = json['waktu'] != null
        ? (DateTime.tryParse(json['waktu'].toString()) ?? DateTime.now())
        : DateTime.now();

    final plant = json['tanaman']?.toString() ?? 'Jeruk Keprok';
    final rawSessionId = json['session_id']?.toString() ?? '';
    final fallbackId = rawSessionId.isNotEmpty
        ? rawSessionId
        : (json['id']?.toString() ??
            '${plant}_${json['waktu']}_${m.toStringAsFixed(1)}_${t.toStringAsFixed(1)}');

    final rawMoistList = (json['sampel_kelembapan'] as List?)
            ?.map((e) => (e as num).toDouble())
            .toList() ??
        const <double>[];
    final rawTempList = (json['sampel_suhu'] as List?)
            ?.map((e) => (e as num).toDouble())
            .toList() ??
        const <double>[];

    return SoilSession(
      id: json['id']?.toString() ?? fallbackId,
      sessionId: rawSessionId.isNotEmpty ? rawSessionId : fallbackId,
      plantName: plant,
      notes: json['catatan']?.toString() ?? '',
      timestamp: parsedTime,
      durationSeconds: durSec,
      avgMoisture: m,
      minMoisture: (json['min_kelembapan'] as num?)?.toDouble() ?? m,
      maxMoisture: (json['max_kelembapan'] as num?)?.toDouble() ?? m,
      avgTemp: t,
      minTemp: (json['min_suhu'] as num?)?.toDouble() ?? t,
      maxTemp: (json['max_suhu'] as num?)?.toDouble() ?? t,
      moistureSamples: rawMoistList,
      tempSamples: rawTempList,
    );
  }
}