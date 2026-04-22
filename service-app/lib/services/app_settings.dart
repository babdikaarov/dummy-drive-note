import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const _apiBaseUrlKey = 'service_api_base_url';
  static const _businessIdKey = 'service_business_id';

  String apiBaseUrl = 'http://localhost:8080';
  String businessId = 'demo-service-center';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    apiBaseUrl = prefs.getString(_apiBaseUrlKey) ?? apiBaseUrl;
    businessId = prefs.getString(_businessIdKey) ?? businessId;
  }

  Future<void> save(
      {required String apiBaseUrl, required String businessId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiBaseUrlKey, apiBaseUrl);
    await prefs.setString(_businessIdKey, businessId);
    this.apiBaseUrl = apiBaseUrl;
    this.businessId = businessId;
  }
}
