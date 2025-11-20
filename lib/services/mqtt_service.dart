import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:mqtt_client/mqtt_client.dart'; 
import 'dart:convert';
import '../models/rover_status.dart';
import '../models/identity_data.dart';
import '../models/security_log.dart';

class MqttService extends ChangeNotifier {
  // ⚠️ GANTI DENGAN ENDPOINT HUAWEI CLOUD IOT ANDA!
  final String broker = 'your-huawei-iot-endpoint.com'; 
  final int port = 1883; 
  final String clientId = 'roverweb_${DateTime.now().millisecondsSinceEpoch}';
  
  // ⚠️ GANTI DENGAN USERNAME/PASSWORD YANG DIBERIKAN HUAWEI JIKA DIPERLUKAN
  final String? mqttUsername = 'your_username_if_needed'; 
  final String? mqttPassword = 'your_password_if_needed'; 
  
  MqttServerClient? client; 

  RoverStatus _roverStatus = RoverStatus();
  List<IdentityData> _detectedIdentities = [];
  List<SecurityLog> _intruderLogs = [];

  RoverStatus get roverStatus => _roverStatus;
  List<IdentityData> get detectedIdentities => _detectedIdentities;
  List<SecurityLog> get intruderLogs => _intruderLogs;

  // TOPIK YANG DIGUNAKAN UNTUK KOMUNIKASI
  final List<String> _topicsToSubscribe = [
    '/assur/rover/telemetry',       // Status umum rover (Voltase, Arus, Kecepatan)
    '/assur/semantic/detected_id',  // Data hasil AI (Deteksi Objek)
    '/assur/security/intruder_log', // Log Keamanan
    '/assur/map/rover_position'     // Posisi GPS/Map (Opsional)
  ];
  final String _controlTopic = '/assur/command/control'; // Untuk stir/kontrol

  Future<void> connect() async {
    client = MqttServerClient.withPort(broker, clientId, port);
    client!.logging(on: true); 
    client!.keepAlivePeriod = 20;
    client!.onDisconnected = () {
      print('MQTT client disconnected callback');
      _roverStatus = _roverStatus.copyWith(isMqttConnected: false);
      notifyListeners();
    };

    MqttConnectMessage connMess = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);

    if (mqttUsername != null && mqttPassword != null) {
      // Menambahkan Kredensial jika ada
      connMess = connMess.withCredentials(mqttUsername!, mqttPassword!); 
    }
    client!.connectionMessage = connMess;

    try {
      await client!.connect();
    } catch (e) {
      print('EXCEPTION: MQTT connection failed - $e');
      if (client != null) client!.disconnect();
      _roverStatus = _roverStatus.copyWith(isMqttConnected: false);
      notifyListeners();
      return;
    }

    if (client!.connectionStatus!.state == MqttConnectionState.connected) {
      print('MQTT client connected successfully to $broker');
      _roverStatus = _roverStatus.copyWith(isMqttConnected: true);
      subscribeToTopics();
      notifyListeners();
    } else {
      print('ERROR: MQTT connection failed - status: ${client!.connectionStatus!.state}');
      if (client != null) client!.disconnect();
      _roverStatus = _roverStatus.copyWith(isMqttConnected: false);
      notifyListeners();
    }
  }

  void subscribeToTopics() {
    for (var topic in _topicsToSubscribe) {
      client!.subscribe(topic, MqttQos.atLeastOnce);
      print('Subscribed to topic: $topic');
    }
    client!.updates!.listen((List<MqttReceivedMessage<MqttMessage>> c) {
      final MqttPublishMessage recMess = c[0].payload as MqttPublishMessage;
      final String payload = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
      _handleMessage(c[0].topic, payload);
    });
  }

  void _handleMessage(String topic, String payload) {
    // ... (Logika handleMessage sama seperti sebelumnya)
    try {
      final data = jsonDecode(payload);
      
      if (topic == '/assur/rover/telemetry') {
        _roverStatus = RoverStatus.fromJson(data).copyWith(isMqttConnected: true);
      } else if (topic == '/assur/map/rover_position') {
        final roverPos = IdentityData(id: 'ROVER_ASSUR', name: 'ASSUR Rover', latitude: (data['lat'] as num?)?.toDouble() ?? 0.0, longitude: (data['lon'] as num?)?.toDouble() ?? 0.0, status: 'ROVER', confidence: 1.0);
        _detectedIdentities.removeWhere((id) => id.id == 'ROVER_ASSUR');
        _detectedIdentities.insert(0, roverPos);
      } else if (topic == '/assur/semantic/detected_id') {
        final newIdentity = IdentityData.fromJson(data);
        if(newIdentity.id != 'ROVER_ASSUR') {
            _detectedIdentities.removeWhere((id) => id.id == newIdentity.id);
            _detectedIdentities.add(newIdentity);
        }
      } else if (topic == '/assur/security/intruder_log') {
        data['ts'] = DateTime.now().toIso8601String(); 
        final newLog = SecurityLog.fromJson(data);
        _intruderLogs.insert(0, newLog);
      }

      notifyListeners(); 
    } catch (e) {
      print('Error processing MQTT message: $e Payload: $payload');
    }
  }

  // FUNGSI UTAMA PENGIRIMAN KONTROL STIR (ANALOG)
  void sendSteeringInput(double steeringAxis, double throttleAxis) {
    if (client == null || client!.connectionStatus!.state != MqttConnectionStatus.connected) {
      return;
    }
    
    final builder = MqttClientPayloadBuilder();
    
    final commandPayload = {
      "steering": steeringAxis.toStringAsFixed(3), // Nilai -1.0 (kiri) hingga 1.0 (kanan)
      "throttle": throttleAxis.toStringAsFixed(3), // Nilai -1.0 (mundur) hingga 1.0 (maju)
      "ts": DateTime.now().toIso8601String()
    };
    
    builder.addString(jsonEncode(commandPayload));
    
    (client as MqttServerClient).publish(_controlTopic, MqttQos.atLeastOnce, builder.payload!);
  }

  // FUNGSI PENGIRIMAN PERINTAH DISKRIT (Contoh: Start/Stop Engine)
  void sendCommand(String cmd) {
     if (client == null || client!.connectionStatus!.state != MqttConnectionStatus.connected) return;
     
     final builder = MqttClientPayloadBuilder();
     final commandPayload = {"cmd": cmd, "ts": DateTime.now().toIso8601String()};
     builder.addString(jsonEncode(commandPayload));
     (client as MqttServerClient).publish(_controlTopic, MqttQos.atLeastOnce, builder.payload!);
     print('Published command: $cmd');
  }

  void markLogAsHandled(String logId) {
    // ... (Logika markLogAsHandled sama seperti sebelumnya)
    int index = _intruderLogs.indexWhere((log) => log.logId == logId);
    if (index != -1) {
      _intruderLogs[index].isHandled = true;
      notifyListeners();
      
      if (client != null && client!.connectionStatus!.state == MqttConnectionStatus.connected) {
          final logTopic = '/assur/command/security_handled';
          final logBuilder = MqttClientPayloadBuilder();
          logBuilder.addString('{"log_id": "$logId", "status": "HANDLED"}');
          (client as MqttServerClient).publish(logTopic, MqttQos.atLeastOnce, logBuilder.payload!);
      }
    }
  }
}