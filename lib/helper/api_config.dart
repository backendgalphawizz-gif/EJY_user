import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Central API host and auth token (saved after login).
class ApiConfig {
  ApiConfig._();

  static const String defaultBaseUrl = 'https://eyjtent.com';

  static String getBaseUrl(SharedPreferences prefs) {
    final saved = prefs.getString(AppConstants.apiBaseUrlKey)?.trim();
    if (saved != null && saved.isNotEmpty) {
      return _stripTrailingSlash(saved);
    }
    return defaultBaseUrl;
  }

  static Future<void> saveBaseUrl(SharedPreferences prefs, String url) async {
    await prefs.setString(
      AppConstants.apiBaseUrlKey,
      _stripTrailingSlash(url.trim()),
    );
  }

  static String getAuthToken(SharedPreferences prefs) {
    final token = prefs.getString(AppConstants.token)?.trim();
    return token ?? '';
  }

  static String _stripTrailingSlash(String url) {
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }
}
