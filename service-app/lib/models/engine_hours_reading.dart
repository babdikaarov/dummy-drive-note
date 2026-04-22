import 'record_source.dart';

class EngineHoursReading {
  final String id;
  final double value;
  final DateTime recordedAt;
  final RecordSource source;

  EngineHoursReading({
    required this.id,
    required this.value,
    required this.recordedAt,
    required this.source,
  });

  factory EngineHoursReading.fromJson(Map<String, dynamic> json) {
    return EngineHoursReading(
      id: json['id'] as String,
      value: (json['value'] as num).toDouble(),
      recordedAt: DateTime.parse(json['recorded_at'] as String),
      source: RecordSourceExt.fromApi(json['source'] as String? ?? 'user'),
    );
  }
}
