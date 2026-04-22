import 'record_source.dart';

enum ServiceEventType {
  oilChange,
  tireChange,
  repair,
  partReplacement,
  inspection,
  other,
}

extension ServiceEventTypeExt on ServiceEventType {
  String get apiValue {
    switch (this) {
      case ServiceEventType.oilChange:
        return 'oil_change';
      case ServiceEventType.tireChange:
        return 'tire_change';
      case ServiceEventType.repair:
        return 'repair';
      case ServiceEventType.partReplacement:
        return 'part_replacement';
      case ServiceEventType.inspection:
        return 'inspection';
      case ServiceEventType.other:
        return 'other';
    }
  }

  String get label {
    switch (this) {
      case ServiceEventType.oilChange:
        return 'Oil change';
      case ServiceEventType.tireChange:
        return 'Tire change';
      case ServiceEventType.repair:
        return 'Repair';
      case ServiceEventType.partReplacement:
        return 'Part replacement';
      case ServiceEventType.inspection:
        return 'Inspection';
      case ServiceEventType.other:
        return 'Other';
    }
  }

  static ServiceEventType fromApi(String value) {
    switch (value) {
      case 'oil_change':
        return ServiceEventType.oilChange;
      case 'tire_change':
        return ServiceEventType.tireChange;
      case 'repair':
        return ServiceEventType.repair;
      case 'part_replacement':
        return ServiceEventType.partReplacement;
      case 'inspection':
        return ServiceEventType.inspection;
      default:
        return ServiceEventType.other;
    }
  }
}

class ServiceEvent {
  final String id;
  final ServiceEventType type;
  final DateTime date;
  final int odometerKm;
  final String description;
  final RecordSource recordedBy;

  ServiceEvent({
    required this.id,
    required this.type,
    required this.date,
    required this.odometerKm,
    required this.description,
    required this.recordedBy,
  });

  factory ServiceEvent.fromJson(Map<String, dynamic> json) {
    return ServiceEvent(
      id: json['id'] as String,
      type: ServiceEventTypeExt.fromApi(json['type'] as String? ?? 'other'),
      date: DateTime.parse(json['date'] as String),
      odometerKm: json['odometer_km'] as int? ?? 0,
      description: json['description'] as String? ?? '',
      recordedBy:
          RecordSourceExt.fromApi(json['recorded_by'] as String? ?? 'user'),
    );
  }
}
