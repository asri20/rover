import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/mqtt_service.dart';
import '../widgets/steering_wheel.dart';
import '../models/rover_status.dart';

class ControlScreen extends StatelessWidget {
  const ControlScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final mqttService = Provider.of<MqttService>(context);
    final RoverStatus status = mqttService.roverStatus;

    // Fungsi yang akan dipanggil saat joystick digerakkan
    void handleMovement(double steering, double throttle) {
      mqttService.sendSteeringInput(steering, throttle);
    }

    // Fungsi yang akan dipanggil saat joystick dilepas/dihentikan
    void handleStop() {
      // Kirim input nol untuk menghentikan rover
      mqttService.sendSteeringInput(0.0, 0.0);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rover Control Web'),
        backgroundColor: Colors.blueGrey.shade800,
        actions: [
          // Tombol untuk Start/Stop Engine
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton(
              onPressed: () {
                final cmd = status.isEngineRunning ? 'STOP_ENGINE' : 'START_ENGINE';
                mqttService.sendCommand(cmd);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: status.isEngineRunning ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
              ),
              child: Text(status.isEngineRunning ? 'Stop Engine' : 'Start Engine'),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          // Bagian Kiri: Stir Kontrol
          Expanded(
            flex: 2,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Virtual Steering Control', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 30),
                  SteeringWheel(
                    onMove: handleMovement,
                    onStop: handleStop,
                  ),
                  const SizedBox(height: 20),
                  const Text('Geser untuk kontrol steering dan throttle'),
                ],
              ),
            ),
          ),
          
          // Bagian Kanan: Status Telemetri
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(20.0),
              color: Colors.grey.shade100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rover Telemetry', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const Divider(),
                  _buildStatusRow('MQTT Status', status.isMqttConnected ? 'CONNECTED' : 'DISCONNECTED', status.isMqttConnected ? Colors.green : Colors.red),
                  _buildStatusRow('Engine Status', status.isEngineRunning ? 'RUNNING' : 'OFF', status.isEngineRunning ? Colors.green : Colors.grey),
                  _buildDataRow('Voltage', '${status.voltage.toStringAsFixed(2)} V'),
                  _buildDataRow('Current', '${status.current.toStringAsFixed(2)} A'),
                  _buildDataRow('Speed', '${status.speed.toStringAsFixed(2)} m/s'),
                  
                  const SizedBox(height: 30),
                  const Text('Detected Identities (from AI)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Expanded(
                    child: ListView.builder(
                      itemCount: mqttService.detectedIdentities.length,
                      itemBuilder: (context, index) {
                        final id = mqttService.detectedIdentities[index];
                        return ListTile(
                          title: Text('${id.name} (${id.id})'),
                          subtitle: Text('Lat/Lon: ${id.latitude.toStringAsFixed(4)}, ${id.longitude.toStringAsFixed(4)}'),
                          trailing: Text(id.status, style: TextStyle(color: id.status == 'INTRUDER' ? Colors.red : Colors.blue)),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatusRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}