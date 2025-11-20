class SecurityLog {
  final String logId;
  final String intruderName;
  final String timestamp;
  bool isHandled;

  SecurityLog({
    required this.logId,
    required this.intruderName,
    required this.timestamp,
    this.isHandled = false,
  });

  factory SecurityLog.fromJson(Map<String, dynamic> json) {
    return SecurityLog(
      logId: json['log_id'] as String? ?? 'N/A',
      intruderName: json['intruder_name'] as String? ?? 'Intruder',
      timestamp: json['ts'] as String? ?? DateTime.now().toIso8601String(),
    );
  }
}