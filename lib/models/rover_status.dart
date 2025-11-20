class RoverStatus {
  final double voltage;
  final double current;
  final double speed;
  final double latitude;
  final double longitude;
  final bool isMqttConnected;
  final bool isEngineRunning;

  RoverStatus({
    this.voltage = 0.0,
    this.current = 0.0,
    this.speed = 0.0,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.isMqttConnected = false,
    this.isEngineRunning = false,
  });

  factory RoverStatus.fromJson(Map<String, dynamic> json) {
    return RoverStatus(
      voltage: (json['voltage'] as num?)?.toDouble() ?? 0.0,
      current: (json['current'] as num?)?.toDouble() ?? 0.0,
      speed: (json['speed'] as num?)?.toDouble() ?? 0.0,
      latitude: (json['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['lon'] as num?)?.toDouble() ?? 0.0,
      isEngineRunning: json['running'] as bool? ?? false,
      isMqttConnected: true, 
    );
  }

  RoverStatus copyWith({
    double? voltage,
    double? current,
    double? speed,
    double? latitude,
    double? longitude,
    bool? isMqttConnected,
    bool? isEngineRunning,
  }) {
    return RoverStatus(
      voltage: voltage ?? this.voltage,
      current: current ?? this.current,
      speed: speed ?? this.speed,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isMqttConnected: isMqttConnected ?? this.isMqttConnected,
      isEngineRunning: isEngineRunning ?? this.isEngineRunning,
    );
  }
}