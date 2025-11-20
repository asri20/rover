import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/control_screen.dart';
import 'services/mqtt_service.dart';

void main() {
  // Pastikan inisialisasi Flutter
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi MQTT Service
  final mqttService = MqttService();
  mqttService.connect(); // Langsung coba koneksi ke Huawei Cloud

  runApp(
    ChangeNotifierProvider<MqttService>(
      create: (context) => mqttService,
      child: const RoverWebApp(),
    ),
  );
}

class RoverWebApp extends StatelessWidget {
  const RoverWebApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'roverweb - Huawei IoT Control',
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const ControlScreen(),
    );
  }
}