import 'engine_hours_reading.dart';
import 'record_source.dart';
import 'service_event.dart';

class TimelineItem {
  final String kind;
  final DateTime date;
  final RecordSource source;
  final String carId;
  final ServiceEvent? event;
  final EngineHoursReading? reading;

  TimelineItem({
    required this.kind,
    required this.date,
    required this.source,
    required this.carId,
    this.event,
    this.reading,
  });

  factory TimelineItem.fromJson(Map<String, dynamic> json) {
    return TimelineItem(
      kind: json['kind'] as String,
      date: DateTime.parse(json['date'] as String),
      source: RecordSourceExt.fromApi(json['source'] as String? ?? 'user'),
      carId: json['car_id'] as String,
      event: json['event'] != null
          ? ServiceEvent.fromJson(json['event'] as Map<String, dynamic>)
          : null,
      reading: json['reading'] != null
          ? EngineHoursReading.fromJson(json['reading'] as Map<String, dynamic>)
          : null,
    );
  }

  bool get isUserRecorded => source == RecordSource.user;
}
