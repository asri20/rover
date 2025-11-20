import 'package:flutter/material.dart';
import '../models/security_log.dart';

class SecurityLogItem extends StatelessWidget {
  final SecurityLog log;
  final VoidCallback onHandle;

  const SecurityLogItem({super.key, required this.log, required this.onHandle});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: log.isHandled ? Colors.grey[700] : Colors.red[900],
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(log.isHandled ? Icons.check_circle : Icons.warning_amber, color: Colors.white),
        title: Text(log.isHandled ? 'Handled' : 'INTRUDER DETECTED!', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text('Lat: ${log.latitude.toStringAsFixed(4)} | Time: ${log.timestamp.toString().substring(11, 16)}', style: const TextStyle(color: Colors.white70)),
        trailing: !log.isHandled
            ? ElevatedButton(
                onPressed: onHandle,
                child: const Text('Resolve', style: TextStyle(color: Colors.black)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
              )
            : null,
      ),
    );
  }
}