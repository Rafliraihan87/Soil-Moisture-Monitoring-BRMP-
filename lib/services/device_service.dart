import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/soil_models.dart';

class DeviceService extends ChangeNotifier {
  static const String baseUrl = 'http://192.168.4.1';

  bool isOnline = false;
  bool isMqttConnected = false;
  bool isDarkMode = false; // Default Light Mode

  // Sensor & Battery State (dari ESP32 INA219 + RS485)
  double liveMoisture = 42.8;
  double liveTemp = 24.6;
  int batteryPercent = 78;
  double batteryVolt = 3.91;
  bool isCharging = false;
  bool isBatteryDepleted = false;

  // Plot / Tanaman Aktif (Shared dengan ESP32)
  List<String> plantOptions = ['Jeruk Keprok', 'Jeruk Siam', 'Jeruk Nipis', 'Blok A-1'];
  String selectedPlant = 'Jeruk Keprok';

  // Measurement Session State (Shared across all users)
  SessionState sessionState = SessionState.idle;
  int elapsedSeconds = 0;
  static const int windowTargetSeconds = 10;

  final List<double> _sampleMoistures = [];
  final List<double> _sampleTemps = [];
  SoilSession? lastCompletedSession;

  List<SoilSession> sessions = [
    SoilSession(
      id: '1',
      plantName: 'Jeruk Keprok',
      timestamp: DateTime(2026, 12, 4, 9, 36),
      durationSeconds: 10,
      avgMoisture: 42.8,
      minMoisture: 42.2,
      maxMoisture: 43.4,
      avgTemp: 24.6,
      minTemp: 24.4,
      maxTemp: 24.8,
    ),
    SoilSession(
      id: '2',
      plantName: 'Jeruk Siam',
      timestamp: DateTime(2026, 12, 3, 16, 18),
      durationSeconds: 10,
      avgMoisture: 42.4,
      minMoisture: 41.9,
      maxMoisture: 42.9,
      avgTemp: 25.8,
      minTemp: 25.6,
      maxTemp: 26.0,
    ),
    SoilSession(
      id: '3',
      plantName: 'Jeruk Nipis',
      timestamp: DateTime(2026, 12, 2, 8, 10),
      durationSeconds: 10,
      avgMoisture: 41.3,
      minMoisture: 40.7,
      maxMoisture: 41.8,
      avgTemp: 25.1,
      minTemp: 24.9,
      maxTemp: 25.3,
    ),
  ];

  Timer? _pollTimer;
  Timer? _sessionTimer;

  DeviceService() {
    _loadThemePreference();
    startPolling();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool('citrisoil_dark_mode') ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme(bool dark) async {
    isDarkMode = dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('citrisoil_dark_mode', dark);
  }

  void selectPlant(String plant) {
    if (sessionState == SessionState.measuring) return;
    selectedPlant = plant;
    if (!plantOptions.contains(plant)) {
      plantOptions.add(plant);
    }
    notifyListeners();
  }

  void startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => fetchDeviceStatus());
  }

  Future<void> fetchDeviceStatus() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/data')).timeout(const Duration(seconds: 2));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        isOnline = true;
        liveMoisture = (data['kelembapan'] as num?)?.toDouble() ?? liveMoisture;
        liveTemp = (data['suhu'] as num?)?.toDouble() ?? liveTemp;
        batteryVolt = (data['baterai'] as num?)?.toDouble() ?? batteryVolt;
        batteryPercent = (data['baterai_persen'] as num?)?.toInt() ?? batteryPercent;
        isCharging = data['charging'] == true;
        isMqttConnected = data['hotspot_login'] == true;
        isBatteryDepleted = (data['baterai_habis'] == true) ||
            (!isCharging && batteryPercent <= 0 && batteryVolt > 0 && batteryVolt <= 3.25);

        final String? espPlant = data['tanaman']?.toString();
        if (espPlant != null && espPlant.isNotEmpty && sessionState != SessionState.measuring) {
          if (!plantOptions.contains(espPlant)) {
            plantOptions.add(espPlant);
          }
          selectedPlant = espPlant;
        }

        // Sinkronisasi sesi pengukuran aktif dari ESP32 (jika dimulai dari layar TFT atau akun lain)
        final bool deviceMeasuring = data['sedang_mengukur'] == true;
        if (deviceMeasuring && sessionState != SessionState.measuring) {
          _beginLocalTracking();
        } else if (!deviceMeasuring && sessionState == SessionState.measuring) {
          await fetchHistoryFromDevice();
          sessionState = SessionState.completed;
          _sessionTimer?.cancel();
        }
        notifyListeners();
      }
    } catch (_) {
      isOnline = false;
      notifyListeners();
    }
  }

  Future<void> startMeasurement() async {
    if (isBatteryDepleted) return;
    HapticFeedback.mediumImpact();

    final encodedPlant = Uri.encodeComponent(selectedPlant);
    try {
      await http.get(Uri.parse('$baseUrl/start?plant=$encodedPlant&duration=1')).timeout(const Duration(seconds: 2));
    } catch (_) {}
    _beginLocalTracking();
  }

  void _beginLocalTracking() {
    sessionState = SessionState.measuring;
    elapsedSeconds = 0;
    _sampleMoistures.clear();
    _sampleTemps.clear();
    _sampleMoistures.add(liveMoisture);
    _sampleTemps.add(liveTemp);
    notifyListeners();

    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSeconds++;
      _sampleMoistures.add(liveMoisture);
      _sampleTemps.add(liveTemp);

      if (elapsedSeconds == windowTargetSeconds) {
        HapticFeedback.lightImpact(); // Getaran penanda window 10 detik tercapai
      }
      notifyListeners();
    });
  }

  Future<void> stopMeasurement() async {
    HapticFeedback.mediumImpact();
    _sessionTimer?.cancel();
    try {
      await http.get(Uri.parse('$baseUrl/stop')).timeout(const Duration(seconds: 2));
    } catch (_) {}

    if (elapsedSeconds < windowTargetSeconds) {
      sessionState = SessionState.stoppedEarly;
      notifyListeners();
      return;
    }

    final avgM = _sampleMoistures.reduce((a, b) => a + b) / _sampleMoistures.length;
    final minM = _sampleMoistures.reduce((a, b) => a < b ? a : b);
    final maxM = _sampleMoistures.reduce((a, b) => a > b ? a : b);

    final avgT = _sampleTemps.reduce((a, b) => a + b) / _sampleTemps.length;
    final minT = _sampleTemps.reduce((a, b) => a < b ? a : b);
    final maxT = _sampleTemps.reduce((a, b) => a > b ? a : b);

    final saved = SoilSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      plantName: selectedPlant,
      timestamp: DateTime.now(),
      durationSeconds: elapsedSeconds,
      avgMoisture: double.parse(avgM.toStringAsFixed(1)),
      minMoisture: double.parse(minM.toStringAsFixed(1)),
      maxMoisture: double.parse(maxM.toStringAsFixed(1)),
      avgTemp: double.parse(avgT.toStringAsFixed(1)),
      minTemp: double.parse(minT.toStringAsFixed(1)),
      maxTemp: double.parse(maxT.toStringAsFixed(1)),
    );

    lastCompletedSession = saved;
    sessions.insert(0, saved);
    sessionState = SessionState.completed;
    await fetchHistoryFromDevice();
    notifyListeners();
  }

  Future<void> fetchHistoryFromDevice() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/history')).timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final List list = jsonDecode(res.body);
        if (list.isNotEmpty) {
          sessions = list.map((e) => SoilSession.fromJson(e)).toList();
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  /// Update metadata sesi (plot/tanaman & catatan lapangan) tanpa mengubah nilai sensor
  void updateSessionMetadata(String sessionId, {required String plantName, required String notes}) {
    final idx = sessions.indexWhere((s) => s.id == sessionId);
    if (idx == -1) return;

    final cleanPlant = plantName.trim().isEmpty ? 'Jeruk Keprok' : plantName.trim();
    if (!plantOptions.contains(cleanPlant)) {
      plantOptions.add(cleanPlant);
    }

    sessions[idx] = sessions[idx].copyWith(
      plantName: cleanPlant,
      notes: notes.trim(),
    );

    if (lastCompletedSession?.id == sessionId) {
      lastCompletedSession = sessions[idx];
    }
    notifyListeners();
  }

  /// Hapus sesi pengujian dari daftar riwayat
  void deleteSession(String sessionId) {
    sessions.removeWhere((s) => s.id == sessionId);
    if (lastCompletedSession?.id == sessionId) {
      lastCompletedSession = null;
      if (sessionState == SessionState.completed) {
        sessionState = SessionState.idle;
      }
    }
    HapticFeedback.mediumImpact();
    notifyListeners();
  }

  double get currentAvgMoisture => _sampleMoistures.isEmpty
      ? liveMoisture
      : _sampleMoistures.reduce((a, b) => a + b) / _sampleMoistures.length;

  double get currentAvgTemp => _sampleTemps.isEmpty
      ? liveTemp
      : _sampleTemps.reduce((a, b) => a + b) / _sampleTemps.length;

  @override
  void dispose() {
    _pollTimer?.cancel();
    _sessionTimer?.cancel();
    super.dispose();
  }
}