import 'package:shared_preferences/shared_preferences.dart';

import '../utils/server_image_url.dart';

class ApiConfig {
  static const _defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ticket-master-server-production.up.railway.app',
  );
  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _baseUrlKey = 'api_base_url';
  static String _baseUrl = _defaultBaseUrl;
  static bool _hasStoredBaseUrl = false;

  static String get baseUrl => _baseUrl;
  static bool get hasConfiguredBaseUrl =>
      _configuredBaseUrl.isNotEmpty || _hasStoredBaseUrl;
  static String imageUrl(String imagePath) =>
      resolveServerImageUrl(imagePath, baseUrl);

  static const useFakeAuth = bool.fromEnvironment(
    'USE_FAKE_AUTH',
    defaultValue: false,
  );

  static Map<String, String> headers({String? token}) => {
    'Content-Type': 'application/json',
    if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final storedBaseUrl = preferences.getString(_baseUrlKey);
    _hasStoredBaseUrl = storedBaseUrl != null;
    _baseUrl = storedBaseUrl ?? _defaultBaseUrl;
  }

  static Future<void> setBaseUrl(String value) async {
    final normalized = value.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const FormatException(
        'Enter a valid server URL beginning with http:// or https://.',
      );
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_baseUrlKey, normalized);
    _hasStoredBaseUrl = true;
    _baseUrl = normalized;
  }

  static Future<void> resetBaseUrl() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_baseUrlKey);
    _hasStoredBaseUrl = false;
    _baseUrl = _defaultBaseUrl;
  }
}
