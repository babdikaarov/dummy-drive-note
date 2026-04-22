import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const _apiBaseUrlKey = 'api_base_url';
  static const _userIdKey = 'user_id';

  String apiBaseUrl = 'http://localhost:8080';
  String userId = 'owner-1';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    apiBaseUrl = prefs.getString(_apiBaseUrlKey) ?? apiBaseUrl;
    userId = prefs.getString(_userIdKey) ?? userId;
  }

  Future<void> save(
      {required String apiBaseUrl, required String userId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiBaseUrlKey, apiBaseUrl);
    await prefs.setString(_userIdKey, userId);
    this.apiBaseUrl = apiBaseUrl;
    this.userId = userId;
  }
}
