import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/core/constants.dart';

/// Central HTTP Client with automatic network failover (127.0.0.1 <-> 10.0.2.2)
/// and configurable server host address.
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(AppConstants.customServerUrlKey);
      if (savedUrl != null && savedUrl.trim().isNotEmpty) {
        AppConstants.setBaseUrl(savedUrl.trim());
      }
    } catch (_) {}
    _initialized = true;
  }

  Future<http.Response> get(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    await init();
    final primary = AppConstants.apiBaseUrl;
    try {
      final uri = _buildUri(primary, endpoint, queryParameters);
      return await http.get(uri, headers: headers).timeout(timeout);
    } catch (e) {
      for (final candidate in AppConstants.defaultCandidateBaseUrls) {
        if (candidate == primary) continue;
        try {
          final uri = _buildUri(candidate, endpoint, queryParameters);
          final res = await http.get(uri, headers: headers).timeout(timeout);
          _saveWorkingUrl(candidate);
          return res;
        } catch (_) {
          continue;
        }
      }
      rethrow;
    }
  }

  Future<http.Response> post(
    String endpoint, {
    Map<String, String>? headers,
    Object? body,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    await init();
    final primary = AppConstants.apiBaseUrl;
    try {
      final uri = _buildUri(primary, endpoint, null);
      return await http
          .post(uri, headers: headers, body: body)
          .timeout(timeout);
    } catch (e) {
      for (final candidate in AppConstants.defaultCandidateBaseUrls) {
        if (candidate == primary) continue;
        try {
          final uri = _buildUri(candidate, endpoint, null);
          final res = await http
              .post(uri, headers: headers, body: body)
              .timeout(timeout);
          _saveWorkingUrl(candidate);
          return res;
        } catch (_) {
          continue;
        }
      }
      rethrow;
    }
  }

  Future<http.Response> put(
    String endpoint, {
    Map<String, String>? headers,
    Object? body,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    await init();
    final primary = AppConstants.apiBaseUrl;
    try {
      final uri = _buildUri(primary, endpoint, null);
      return await http
          .put(uri, headers: headers, body: body)
          .timeout(timeout);
    } catch (e) {
      for (final candidate in AppConstants.defaultCandidateBaseUrls) {
        if (candidate == primary) continue;
        try {
          final uri = _buildUri(candidate, endpoint, null);
          final res = await http
              .put(uri, headers: headers, body: body)
              .timeout(timeout);
          _saveWorkingUrl(candidate);
          return res;
        } catch (_) {
          continue;
        }
      }
      rethrow;
    }
  }

  Uri _buildUri(
      String baseUrl, String endpoint, Map<String, dynamic>? queryParameters) {
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final full = '$baseUrl$cleanEndpoint';
    final parsed = Uri.parse(full);
    if (queryParameters != null && queryParameters.isNotEmpty) {
      final stringParams =
          queryParameters.map((k, v) => MapEntry(k, v.toString()));
      return parsed.replace(queryParameters: stringParams);
    }
    return parsed;
  }

  void _saveWorkingUrl(String candidate) async {
    AppConstants.setBaseUrl(candidate);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.customServerUrlKey, candidate);
    } catch (_) {}
  }
}
