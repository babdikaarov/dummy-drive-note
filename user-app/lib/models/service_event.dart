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

  static ServiceEventType fromApi(String s) {
    switch (s) {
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
  final String carId;
  final ServiceEventType type;
  final DateTime date;
  final int odometerKm;
  final double? engineHours;
  final String description;
  final String partsItems;
  final double? cost;
  final RecordSource recordedBy; // from record_source.dart
  final String userId;
  final String? businessId;
  final String receiptRef;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceEvent({
    required this.id,
    required this.carId,
    required this.type,
    required this.date,
    required this.odometerKm,
    this.engineHours,
    this.description = '',
    this.partsItems = '',
    this.cost,
    required this.recordedBy,
    required this.userId,
    this.businessId,
    this.receiptRef = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceEvent.fromJson(Map<String, dynamic> json) {
    return ServiceEvent(
      id: json['id'] as String,
      carId: json['car_id'] as String,
      type: ServiceEventTypeExt.fromApi(json['type'] as String? ?? 'other'),
      date: DateTime.parse(json['date'] as String),
      odometerKm: json['odometer_km'] as int? ?? 0,
      engineHours: (json['engine_hours'] as num?)?.toDouble(),
      description: json['description'] as String? ?? '',
      partsItems: json['parts_items'] as String? ?? '',
      cost: (json['cost'] as num?)?.toDouble(),
      recordedBy:
          RecordSourceExt.fromApi(json['recorded_by'] as String? ?? 'user'),
      userId: json['user_id'] as String,
      businessId: json['business_id'] as String?,
      receiptRef: json['receipt_ref'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  bool get isUserRecorded => recordedBy == RecordSource.user;
}
