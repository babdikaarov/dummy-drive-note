import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/car.dart';
import '../models/timeline_item.dart';
import 'app_settings.dart';

class ApiClient {
  ApiClient({String? baseUrl, String? businessId})
      : baseUrl = baseUrl ?? AppSettings.instance.apiBaseUrl,
        businessId = businessId ?? AppSettings.instance.businessId;

  final String baseUrl;
  final String businessId;

  Map<String, String> get _businessHeaders => {
        'Content-Type': 'application/json',
        'X-Business-ID': businessId,
      };

  Future<Car> getBusinessCar(String carId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/business/cars/$carId'),
      headers: _businessHeaders,
    );
    if (res.statusCode != 200) throw _error(res);
    return Car.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<TimelineItem>> getBusinessTimeline(String carId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/business/cars/$carId/timeline'),
      headers: _businessHeaders,
    );
    if (res.statusCode != 200) throw _error(res);
    final list = jsonDecode(res.body) as List;
    return list
        .map((e) => TimelineItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createBusinessServiceEvent({
    required String carId,
    required String type,
    required String date,
    required int odometerKm,
    double? engineHours,
    String description = '',
    String partsItems = '',
    double? cost,
  }) async {
    final body = {
      'car_id': carId,
      'type': type,
      'date': date,
      'odometer_km': odometerKm,
      if (engineHours != null) 'engine_hours': engineHours,
      'description': description,
      'parts_items': partsItems,
      if (cost != null) 'cost': cost,
    };
    final res = await http.post(
      Uri.parse('$baseUrl/api/business/service-events'),
      headers: _businessHeaders,
      body: jsonEncode(body),
    );
    if (res.statusCode != 201) throw _error(res);
  }

  Future<void> createBusinessEngineHours({
    required String carId,
    required double value,
    String? recordedAt,
  }) async {
    final body = {
      'car_id': carId,
      'value': value,
      if (recordedAt != null) 'recorded_at': recordedAt,
    };
    final res = await http.post(
      Uri.parse('$baseUrl/api/business/engine-hours'),
      headers: _businessHeaders,
      body: jsonEncode(body),
    );
    if (res.statusCode != 201) throw _error(res);
  }

  ApiException _error(http.Response res) {
    String message = 'Request failed';
    try {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (body['error'] != null) message = body['error'] as String;
    } catch (_) {}
    return ApiException(message, res.statusCode);
  }
}

class ApiException implements Exception {
  ApiException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  @override
  String toString() => message;
}
