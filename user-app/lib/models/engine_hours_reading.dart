import 'record_source.dart';

class EngineHoursReading {
  final String id;
  final String carId;
  final double value;
  final DateTime recordedAt;
  final RecordSource source;
  final String userId;
  final String? businessId;
  final DateTime createdAt;
  final DateTime updatedAt;

  EngineHoursReading({
    required this.id,
    required this.carId,
    required this.value,
    required this.recordedAt,
    required this.source,
    required this.userId,
    this.businessId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EngineHoursReading.fromJson(Map<String, dynamic> json) {
    return EngineHoursReading(
      id: json['id'] as String,
      carId: json['car_id'] as String,
      value: (json['value'] as num).toDouble(),
      recordedAt: DateTime.parse(json['recorded_at'] as String),
      source: RecordSourceExt.fromApi(json['source'] as String? ?? 'user'),
      userId: json['user_id'] as String,
      businessId: json['business_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  bool get isUserRecorded => source == RecordSource.user;
}
