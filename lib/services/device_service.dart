import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/soil_models.dart';

class DeviceService extends ChangeNotifier {
  static const String mqttBroker = 'mqtt.jestro.id';
  static const int mqttPort = 1900;
  static const String mqttUsername = 'pkl01';
  static const String mqttPassword = '12345678';
  static const String targetDeviceId = 'CitriSoil_ESP32_01';

  static const String topicStatus = 'citrisoil/status';
  static const String topicMeasurement = 'citrisoil/measurement';
  static const String topicCommand = 'citrisoil/command';

  static const int windowTargetSeconds = 10;
  static const String _prefsSessionsKey = 'citrisoil_saved_sessions_v1';
  static const String _prefsThemeKey = 'citrisoil_dark_mode';

  MqttServerClient? _mqttClient;
  StreamSubscription? _mqttSubscription;
  DateTime? _lastHardwareHeartbeat;

  bool isDarkMode = false;
  bool isMqttConnected = false;
  bool _deviceReportedOnline = false;

  bool get isOnline => isMqttConnected && _deviceReportedOnline;

  // Telemetri live dari sensor & baterai
  double liveMoisture = 51.8;
  double liveTemp = 25.0;
  double batteryVolt = 3.92;
  int batteryPercent = 78;
  bool isCharging = false;
  int pendingSyncCount = 0;

  // Pilihan blok/tanaman & durasi sesi (menit)
  String selectedPlant = 'Jeruk Keprok';
  int selectedDurationMinutes = 2;
  String? activeSessionId;
  int activeSampleCount = 0;

  List<String> plantOptions = [
    'Jeruk Keprok',
    'Jeruk Siam',
    'Jeruk Nipis',
    'Blok A-1',
  ];

  // State sesi pengukuran
  SessionState sessionState = SessionState.idle;
  int elapsedSeconds = 0;
  Timer? _sessionTimer;
  final List<double> _sampleMoistures = [];
  final List<double> _sampleTemps = [];
  SoilSession? lastCompletedSession;

  List<SoilSession> sessions = [];
  int get targetDurationSeconds => max(windowTargetSeconds, selectedDurationMinutes * 60);

  DeviceService() {
    _initService();
  }

  Future<void> _initService() async {
    await _loadLocalState();
    await connectMqtt();
  }

  Future<void> _loadLocalState() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool(_prefsThemeKey) ?? false;

    final rawList = prefs.getStringList(_prefsSessionsKey);
    if (rawList != null && rawList.isNotEmpty) {
      sessions = rawList
          .map((str) => SoilSession.fromJson(jsonDecode(str) as Map<String, dynamic>))
          .toList();
      for (final s in sessions) {
        if (!plantOptions.contains(s.plantName)) {
          plantOptions.add(s.plantName);
        }
      }
    } else {
      sessions = [
        SoilSession(
          id: 'seed_1',
          sessionId: 'seed_1',
          plantName: 'Jeruk Keprok',
          notes: 'Baseline pengukuran pagi hari',
          timestamp: DateTime(2026, 6, 12, 8, 25),
          durationSeconds: 10,
          avgMoisture: 51.8,
          minMoisture: 51.2,
          maxMoisture: 52.4,
          avgTemp: 25.0,
          minTemp: 24.8,
          maxTemp: 25.2,
          moistureSamples: const [51.2, 51.8, 52.4],
          tempSamples: const [24.8, 25.0, 25.2],
        ),
      ];
      await _persistSessions();
    }
    notifyListeners();
  }

  Future<void> _persistSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = sessions.map((s) => jsonEncode(s.toJson())).toList();
    await prefs.setStringList(_prefsSessionsKey, encoded);
  }

  Future<void> connectMqtt() async {
    if (_mqttClient?.connectionStatus?.state == MqttConnectionState.connected ||
        _mqttClient?.connectionStatus?.state == MqttConnectionState.connecting) {
      return;
    }

    final clientId = 'CitriSoil_App_${Random().nextInt(99999)}';
    final client = MqttServerClient.withPort(mqttBroker, clientId, mqttPort);
    client.keepAlivePeriod = 60;
    client.autoReconnect = true;
    client.resubscribeOnAutoReconnect = true;
    client.logging(on: false);

    client.onConnected = () {
      isMqttConnected = true;
      notifyListeners();
    };

    client.onDisconnected = () {
      isMqttConnected = false;
      _deviceReportedOnline = false;
      notifyListeners();
    };

    client.onAutoReconnected = () {
      isMqttConnected = true;
      notifyListeners();
    };

    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(mqttUsername, mqttPassword)
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);

    _mqttClient = client;

    try {
      await client.connect();
      if (client.connectionStatus?.state == MqttConnectionState.connected) {
        isMqttConnected = true;
        client.subscribe(topicStatus, MqttQos.atLeastOnce);
        client.subscribe(topicMeasurement, MqttQos.atLeastOnce);

        _mqttSubscription?.cancel();
        _mqttSubscription = client.updates?.listen(_onMqttMessage);
        notifyListeners();
      }
    } catch (_) {
      isMqttConnected = false;
      client.disconnect();
      notifyListeners();
    }
  }

  void _startLocalElapsedTicker() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSeconds++;
      notifyListeners();
    });
  }

  Future<void> _onMqttMessage(List<MqttReceivedMessage<MqttMessage>> events) async {
    for (final event in events) {
      final recMess = event.payload as MqttPublishMessage;
      final payloadStr = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

      try {
        final data = jsonDecode(payloadStr) as Map<String, dynamic>;
        _lastHardwareHeartbeat = DateTime.now();

        if (data['status'] != null) {
          _deviceReportedOnline = data['status'].toString().toLowerCase() == 'online';
          if (!_deviceReportedOnline && sessionState == SessionState.measuring) {
            _sessionTimer?.cancel();
            sessionState = SessionState.idle;
            activeSessionId = null;
          }
        }

        // 1. Status perangkat & state sesi live dari ESP32
        if (event.topic == topicStatus) {
          if (data['baterai'] != null) {
            batteryVolt = (data['baterai'] as num).toDouble();
          }
          if (data['baterai_persen'] != null) {
            batteryPercent = (data['baterai_persen'] as num).toInt();
          }
          if (data['charging'] != null) {
            isCharging = data['charging'] == true;
          }
          if (data['pending_sync'] != null) {
            pendingSyncCount = (data['pending_sync'] as num).toInt();
          }
          if (data['sampel'] != null) {
            activeSampleCount = (data['sampel'] as num).toInt();
          }

          final remotePlant = data['tanaman']?.toString();
          if (remotePlant != null && remotePlant.isNotEmpty) {
            selectedPlant = remotePlant;
            if (!plantOptions.contains(remotePlant)) {
              plantOptions.add(remotePlant);
            }
          }

          final remoteSessionId = data['session_id']?.toString();
          final remoteState = data['session_state']?.toString().toLowerCase();

          if (remoteState == 'measuring') {
            activeSessionId = (remoteSessionId != null && remoteSessionId.isNotEmpty)
                ? remoteSessionId
                : (activeSessionId ?? 'SES_${DateTime.now().millisecondsSinceEpoch}');
            if (sessionState != SessionState.measuring) {
              sessionState = SessionState.measuring;
              elapsedSeconds = 0;
              _sampleMoistures.clear();
              _sampleTemps.clear();
              _startLocalElapsedTicker();
            }
          } else if (remoteState == 'idle' && sessionState == SessionState.measuring) {
            _sessionTimer?.cancel();
            activeSessionId = null;
            if (lastCompletedSession == null) {
              sessionState = SessionState.idle;
            }
          }

          notifyListeners();
          continue;
        }

        // 2. Data pengukuran dari ESP32: "sample" (live) atau "session_summary" (rekap akhir)
        if (event.topic == topicMeasurement) {
          final msgType = data['type']?.toString() ?? 'session_summary';

          if (msgType == 'sample') {
            if (data['kelembapan'] != null) {
              liveMoisture = (data['kelembapan'] as num).toDouble();
            }
            if (data['suhu'] != null) {
              liveTemp = (data['suhu'] as num).toDouble();
            }
            if (data['sample_index'] != null) {
              activeSampleCount = (data['sample_index'] as num).toInt();
            }
            if (sessionState == SessionState.measuring || activeSessionId != null) {
              _sampleMoistures.add(liveMoisture);
              _sampleTemps.add(liveTemp);
            }
            notifyListeners();
            continue;
          }

          // Rekap sesi ("session_summary" atau payload rekap kompatibel)
          final incoming = SoilSession.fromJson(data);
          final capturedMoist = List<double>.from(_sampleMoistures);
          final capturedTemp = List<double>.from(_sampleTemps);
          final mergedIncoming = incoming.copyWith(
            moistureSamples: incoming.moistureSamples.isNotEmpty
                ? incoming.moistureSamples
                : (capturedMoist.isNotEmpty
                    ? capturedMoist
                    : [incoming.minMoisture, incoming.avgMoisture, incoming.maxMoisture]),
            tempSamples: incoming.tempSamples.isNotEmpty
                ? incoming.tempSamples
                : (capturedTemp.isNotEmpty
                    ? capturedTemp
                    : [incoming.minTemp, incoming.avgTemp, incoming.maxTemp]),
          );

          liveMoisture = mergedIncoming.avgMoisture;
          liveTemp = mergedIncoming.avgTemp;
          activeSampleCount = data['sampel'] != null
              ? (data['sampel'] as num).toInt()
              : activeSampleCount;

          if (!plantOptions.contains(mergedIncoming.plantName)) {
            plantOptions.add(mergedIncoming.plantName);
          }

          final existingIdx = sessions.indexWhere(
            (s) => s.sessionId == mergedIncoming.sessionId || s.id == mergedIncoming.id,
          );

          final prevMoist = existingIdx != -1 ? sessions[existingIdx].moistureSamples : const <double>[];
          final prevTemp = existingIdx != -1 ? sessions[existingIdx].tempSamples : const <double>[];

          final bestMoist = mergedIncoming.moistureSamples.length >= prevMoist.length
              ? mergedIncoming.moistureSamples
              : prevMoist;
          final bestTemp = mergedIncoming.tempSamples.length >= prevTemp.length
              ? mergedIncoming.tempSamples
              : prevTemp;

          if (existingIdx == -1) {
            sessions.insert(0, mergedIncoming);
          } else {
            sessions[existingIdx] = SoilSession(
              id: sessions[existingIdx].id,
              sessionId: mergedIncoming.sessionId,
              plantName: mergedIncoming.plantName,
              notes: sessions[existingIdx].notes.isNotEmpty
                  ? sessions[existingIdx].notes
                  : mergedIncoming.notes,
              timestamp: mergedIncoming.timestamp,
              durationSeconds: mergedIncoming.durationSeconds,
              avgMoisture: mergedIncoming.avgMoisture,
              minMoisture: mergedIncoming.minMoisture,
              maxMoisture: mergedIncoming.maxMoisture,
              avgTemp: mergedIncoming.avgTemp,
              minTemp: mergedIncoming.minTemp,
              maxTemp: mergedIncoming.maxTemp,
              moistureSamples: bestMoist,
              tempSamples: bestTemp,
            );
          }

          lastCompletedSession = sessions.firstWhere(
            (s) => s.sessionId == mergedIncoming.sessionId || s.id == mergedIncoming.id,
          );
          _sessionTimer?.cancel();
          _sampleMoistures.clear();
          _sampleTemps.clear();
          activeSessionId = null;
          sessionState = SessionState.completed;
          await _persistSessions();
          notifyListeners();
        }
      } catch (_) {}
    }
  }

  void _publishCommand(Map<String, dynamic> payload) {
    if (_mqttClient?.connectionStatus?.state != MqttConnectionState.connected) return;
    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonEncode(payload));
    _mqttClient!.publishMessage(topicCommand, MqttQos.atLeastOnce, builder.payload!);
  }

  bool get isBatteryDepleted =>
      _lastHardwareHeartbeat != null && !isCharging && batteryPercent <= 0;

  double get currentAvgMoisture => _sampleMoistures.isEmpty
      ? liveMoisture
      : double.parse((_sampleMoistures.reduce((a, b) => a + b) / _sampleMoistures.length).toStringAsFixed(1));

  double get currentAvgTemp => _sampleTemps.isEmpty
      ? liveTemp
      : double.parse((_sampleTemps.reduce((a, b) => a + b) / _sampleTemps.length).toStringAsFixed(1));

  List<double> get liveMoistureSeries {
    if (_sampleMoistures.isNotEmpty) {
      return List<double>.unmodifiable(_sampleMoistures);
    }
    if (lastCompletedSession != null && lastCompletedSession!.effectiveMoistureSamples.isNotEmpty) {
      return lastCompletedSession!.effectiveMoistureSamples;
    }
    if (sessions.isNotEmpty) {
      final recent = sessions.take(8).toList().reversed;
      return recent.map((s) => s.avgMoisture).toList();
    }
    return <double>[liveMoisture];
  }

  List<double> get liveTempSeries {
    if (_sampleTemps.isNotEmpty) {
      return List<double>.unmodifiable(_sampleTemps);
    }
    if (lastCompletedSession != null && lastCompletedSession!.effectiveTempSamples.isNotEmpty) {
      return lastCompletedSession!.effectiveTempSamples;
    }
    if (sessions.isNotEmpty) {
      final recent = sessions.take(8).toList().reversed;
      return recent.map((s) => s.avgTemp).toList();
    }
    return <double>[liveTemp];
  }

  Future<void> toggleTheme(bool dark) async {
    isDarkMode = dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsThemeKey, dark);
  }

  void selectPlant(String plant) {
    if (sessionState == SessionState.measuring) return;
    selectedPlant = plant;
    if (!plantOptions.contains(plant)) {
      plantOptions.add(plant);
    }
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void selectDurationMinutes(int minutes) {
    if (sessionState == SessionState.measuring) return;
    selectedDurationMinutes = minutes;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  Future<void> fetchDeviceStatus() async {
    if (!isMqttConnected) {
      await connectMqtt();
    }
    _publishCommand({
      'device_id': targetDeviceId,
      'command': 'status',
    });
    notifyListeners();
  }

  Future<void> startMeasurement({String? plantName, int? durationMinutes}) async {
    if (isBatteryDepleted) return;

    if (plantName != null && plantName.trim().isNotEmpty) {
      selectedPlant = plantName.trim();
      if (!plantOptions.contains(selectedPlant)) {
        plantOptions.add(selectedPlant);
      }
    }
    if (durationMinutes != null && durationMinutes > 0) {
      selectedDurationMinutes = durationMinutes;
    }

    HapticFeedback.mediumImpact();
    final newSessionId = 'SES_${DateTime.now().millisecondsSinceEpoch}';
    activeSessionId = newSessionId;
    activeSampleCount = 0;
    sessionState = SessionState.measuring;
    elapsedSeconds = 0;
    _sampleMoistures.clear();
    _sampleTemps.clear();
    lastCompletedSession = null;
    notifyListeners();

    if (!isMqttConnected) {
      await connectMqtt();
    }

    _publishCommand({
      'device_id': targetDeviceId,
      'command': 'start',
      'session_id': newSessionId,
      'tanaman': selectedPlant,
      'duration_minutes': selectedDurationMinutes,
    });

    _startLocalElapsedTicker();
  }

  Future<void> stopMeasurement() async {
    _sessionTimer?.cancel();
    HapticFeedback.heavyImpact();

    _publishCommand({
      'device_id': targetDeviceId,
      'command': 'stop',
      'session_id': activeSessionId,
    });

    if (elapsedSeconds >= windowTargetSeconds && _sampleMoistures.isNotEmpty) {
      final avgM = double.parse((_sampleMoistures.reduce((a, b) => a + b) / _sampleMoistures.length).toStringAsFixed(1));
      final minM = double.parse(_sampleMoistures.reduce(min).toStringAsFixed(1));
      final maxM = double.parse(_sampleMoistures.reduce(max).toStringAsFixed(1));

      final avgT = double.parse((_sampleTemps.reduce((a, b) => a + b) / _sampleTemps.length).toStringAsFixed(1));
      final minT = double.parse(_sampleTemps.reduce(min).toStringAsFixed(1));
      final maxT = double.parse(_sampleTemps.reduce(max).toStringAsFixed(1));

      final sid = activeSessionId ?? DateTime.now().millisecondsSinceEpoch.toString();
      final completed = SoilSession(
        id: sid,
        sessionId: sid,
        plantName: selectedPlant,
        timestamp: DateTime.now(),
        durationSeconds: elapsedSeconds,
        avgMoisture: avgM,
        minMoisture: minM,
        maxMoisture: maxM,
        avgTemp: avgT,
        minTemp: minT,
        maxTemp: maxT,
        moistureSamples: List<double>.from(_sampleMoistures),
        tempSamples: List<double>.from(_sampleTemps),
      );

      final existingIdx = sessions.indexWhere((s) => s.sessionId == sid || s.id == sid);
      if (existingIdx == -1) {
        sessions.insert(0, completed);
        lastCompletedSession = completed;
      } else {
        lastCompletedSession = sessions[existingIdx];
      }
      _sampleMoistures.clear();
      _sampleTemps.clear();
      sessionState = SessionState.completed;
      activeSessionId = null;
      await _persistSessions();
    } else {
      _sampleMoistures.clear();
      _sampleTemps.clear();
      activeSessionId = null;
      sessionState = SessionState.stoppedEarly;
    }
    notifyListeners();
  }

  Future<void> updateSessionMetadata(String sessionId, {required String plantName, required String notes}) async {
    final idx = sessions.indexWhere((s) => s.id == sessionId || s.sessionId == sessionId);
    if (idx == -1) return;

    final cleanPlant = plantName.trim().isEmpty ? 'Jeruk Keprok' : plantName.trim();
    if (!plantOptions.contains(cleanPlant)) {
      plantOptions.add(cleanPlant);
    }

    sessions[idx] = sessions[idx].copyWith(
      plantName: cleanPlant,
      notes: notes.trim(),
    );

    if (lastCompletedSession?.id == sessions[idx].id) {
      lastCompletedSession = sessions[idx];
    }
    notifyListeners();
    await _persistSessions();
  }

  Future<void> deleteSession(String sessionId) async {
    sessions.removeWhere((s) => s.id == sessionId || s.sessionId == sessionId);
    if (lastCompletedSession?.id == sessionId || lastCompletedSession?.sessionId == sessionId) {
      lastCompletedSession = null;
      if (sessionState == SessionState.completed) {
        sessionState = SessionState.idle;
      }
    }
    HapticFeedback.mediumImpact();
    notifyListeners();
    await _persistSessions();
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _mqttSubscription?.cancel();
    _mqttClient?.disconnect();
    super.dispose();
  }
}