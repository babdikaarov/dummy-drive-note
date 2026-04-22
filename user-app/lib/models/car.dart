class Car {
  final String id;
  final String userId;
  final String vin;
  final String make;
  final String model;
  final int year;
  final String trim;
  final String engineType;
  final int initialOdometerKm;
  final double? initialEngineHours;
  final DateTime? purchaseDate;
  final double? purchasePrice;
  final DateTime createdAt;
  final DateTime updatedAt;

  Car({
    required this.id,
    required this.userId,
    required this.vin,
    required this.make,
    required this.model,
    required this.year,
    this.trim = '',
    this.engineType = '',
    this.initialOdometerKm = 0,
    this.initialEngineHours,
    this.purchaseDate,
    this.purchasePrice,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      vin: json['vin'] as String,
      make: json['make'] as String,
      model: json['model'] as String,
      year: json['year'] as int,
      trim: json['trim'] as String? ?? '',
      engineType: json['engine_type'] as String? ?? '',
      initialOdometerKm: json['initial_odometer_km'] as int? ?? 0,
      initialEngineHours: (json['initial_engine_hours'] as num?)?.toDouble(),
      purchaseDate: json['purchase_date'] != null
          ? DateTime.tryParse(json['purchase_date'] as String)
          : null,
      purchasePrice: (json['purchase_price'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  String get displayName => '$make $model ($year)';
}
