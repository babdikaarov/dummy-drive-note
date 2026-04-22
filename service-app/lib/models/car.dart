class Car {
  final String id;
  final String userId;
  final String vin;
  final String make;
  final String model;
  final int year;
  final int initialOdometerKm;
  final double? initialEngineHours;

  Car({
    required this.id,
    required this.userId,
    required this.vin,
    required this.make,
    required this.model,
    required this.year,
    required this.initialOdometerKm,
    this.initialEngineHours,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      vin: json['vin'] as String,
      make: json['make'] as String,
      model: json['model'] as String,
      year: json['year'] as int,
      initialOdometerKm: json['initial_odometer_km'] as int? ?? 0,
      initialEngineHours: (json['initial_engine_hours'] as num?)?.toDouble(),
    );
  }

  String get displayName => '$make $model ($year)';
}
