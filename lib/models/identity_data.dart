class IdentityData {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String status;
  final double confidence;

  IdentityData({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.confidence,
  });

  factory IdentityData.fromJson(Map<String, dynamic> json) {
    return IdentityData(
      id: json['id'] as String? ?? 'N/A',
      name: json['name'] as String? ?? 'Unknown',
      latitude: (json['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['lon'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'UNKNOWN',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }
}