import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/car.dart';
import '../models/engine_hours_reading.dart';
import '../models/service_event.dart';
import '../models/timeline_item.dart';
import 'app_settings.dart';

class ApiClient {
  ApiClient({String? baseUrl, String? userId})
      : baseUrl = baseUrl ?? AppSettings.instance.apiBaseUrl,
        userId = userId ?? AppSettings.instance.userId;

  final String baseUrl;
  final String userId;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'X-User-ID': userId,
      };

  Future<List<Car>> listCars() async {
    final res =
        await http.get(Uri.parse('$baseUrl/api/cars'), headers: _headers);
    if (res.statusCode != 200) throw _error(res);
    final list = jsonDecode(res.body) as List;
    return list.map((e) => Car.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Car> getCar(String id) async {
    final res =
        await http.get(Uri.parse('$baseUrl/api/cars/$id'), headers: _headers);
    if (res.statusCode != 200) throw _error(res);
    return Car.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<TimelineItem>> getTimeline(String carId) async {
    final res = await http.get(Uri.parse('$baseUrl/api/cars/$carId/timeline'),
        headers: _headers);
    if (res.statusCode != 200) throw _error(res);
    final list = jsonDecode(res.body) as List;
    return list
        .map((e) => TimelineItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Car> createCar({
    required String vin,
    required String make,
    required String model,
    required int year,
    String trim = '',
    String engineType = '',
    int initialOdometerKm = 0,
    double? initialEngineHours,
    String? purchaseDate,
    double? purchasePrice,
  }) async {
    final body = {
      'vin': vin,
      'make': make,
      'model': model,
      'year': year,
      'trim': trim,
      'engine_type': engineType,
      'initial_odometer_km': initialOdometerKm,
      if (initialEngineHours != null)
        'initial_engine_hours': initialEngineHours,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (purchasePrice != null) 'purchase_price': purchasePrice,
    };
    final res = await http.post(Uri.parse('$baseUrl/api/cars'),
        headers: _headers, body: jsonEncode(body));
    if (res.statusCode != 201) throw _error(res);
    return Car.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<EngineHoursReading>> listEngineHours(String carId) async {
    final res = await http.get(
        Uri.parse('$baseUrl/api/engine-hours?car_id=$carId'),
        headers: _headers);
    if (res.statusCode != 200) throw _error(res);
    final list = jsonDecode(res.body) as List;
    return list
        .map((e) => EngineHoursReading.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<EngineHoursReading> createEngineHours({
    required String carId,
    required double value,
    String? recordedAt,
  }) async {
    final body = {
      'car_id': carId,
      'value': value,
      if (recordedAt != null) 'recorded_at': recordedAt,
    };
    final res = await http.post(Uri.parse('$baseUrl/api/engine-hours'),
        headers: _headers, body: jsonEncode(body));
    if (res.statusCode != 201) throw _error(res);
    return EngineHoursReading.fromJson(
        jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<ServiceEvent>> listServiceEvents(String carId) async {
    final res = await http.get(
        Uri.parse('$baseUrl/api/service-events?car_id=$carId'),
        headers: _headers);
    if (res.statusCode != 200) throw _error(res);
    final list = jsonDecode(res.body) as List;
    return list
        .map((e) => ServiceEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ServiceEvent> createServiceEvent({
    required String carId,
    required String type,
    required String date,
    required int odometerKm,
    double? engineHours,
    String description = '',
    String partsItems = '',
    double? cost,
    String receiptRef = '',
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
      'receipt_ref': receiptRef,
    };
    final res = await http.post(Uri.parse('$baseUrl/api/service-events'),
        headers: _headers, body: jsonEncode(body));
    if (res.statusCode != 201) throw _error(res);
    return ServiceEvent.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  ApiException _error(http.Response res) {
    String msg = 'Request failed';
    try {
      final m = jsonDecode(res.body) as Map<String, dynamic>;
      if (m['error'] != null) msg = m['error'] as String;
    } catch (_) {}
    return ApiException(msg, res.statusCode);
  }
}

class ApiException implements Exception {
  ApiException(this.message, this.statusCode);
  final String message;
  final int statusCode;

  @override
  String toString() => message;
}
