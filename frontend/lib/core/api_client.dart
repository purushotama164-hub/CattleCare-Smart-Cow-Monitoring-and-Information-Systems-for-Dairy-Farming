import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/core/constants.dart';
import 'package:frontend/core/server_discovery_stub.dart'
    if (dart.library.io) 'package:frontend/core/server_discovery_io.dart';

/// Central HTTP Client with fast parallel server discovery, automatic failover
/// (PC Wi-Fi LAN <-> USB 127.0.0.1 <-> Emulator 10.0.2.2 + /24 subnet scan),
/// transient retries, and multipart upload support.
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
    // Kick off non-blocking server verification so login feels instantaneous
    unawaited(_instance.discoverWorkingServer());
  }

  /// Probes a single base URL's /health endpoint to verify it is a CattleCare server.
  Future<bool> _isCattleCareHealthy(String baseUrl,
      {Duration timeout = const Duration(seconds: 3)}) async {
    try {
      final uri = _buildUri(baseUrl, '/health', null);
      final res = await http.get(uri).timeout(timeout);
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        return decoded is Map && decoded['status'] == 'healthy';
      }
    } catch (_) {}
    return false;
  }

  /// Probes known candidates first, then scans the active Wi-Fi/Hotspot subnet on port 8000.
  Future<String?> discoverWorkingServer({bool includeSubnetScan = true}) async {
    final candidates = <String>{
      AppConstants.apiBaseUrl,
      ...AppConstants.defaultCandidateBaseUrls,
    }.toList();

    // Check current primary first quickly if it works
    if (await _isCattleCareHealthy(candidates.first,
        timeout: const Duration(milliseconds: 1800))) {
      return candidates.first;
    }

    final checks = candidates.map((url) async {
      final ok = await _isCattleCareHealthy(url,
          timeout: const Duration(seconds: 2));
      return ok ? url : null;
    });

    final results = await Future.wait(checks);
    for (final winner in results) {
      if (winner != null) {
        await saveWorkingUrl(winner);
        return winner;
      }
    }

    if (includeSubnetScan) {
      final subnetCandidates = await discoverLanSubnetCandidates(port: 8000);
      for (final url in subnetCandidates) {
        if (await _isCattleCareHealthy(url,
            timeout: const Duration(seconds: 2))) {
          await saveWorkingUrl(url);
          return url;
        }
      }
    }
    return null;
  }

  /// Tests both API health and database health for the Server Settings dialog.
  Future<Map<String, dynamic>> testConnection(String rawUrl) async {
    final normalized = AppConstants.normalizeBaseUrl(rawUrl);
    if (normalized.isEmpty) {
      return {'ok': false, 'message': 'Please enter a valid server IP or URL.'};
    }
    try {
      final healthUri = _buildUri(normalized, '/health/db', null);
      final res =
          await http.get(healthUri).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        if (body is Map && body['database'] == 'connected') {
          return {
            'ok': true,
            'normalizedUrl': normalized,
            'message': 'Connected to CattleCare API & PostgreSQL database!',
          };
        }
      }
      return {
        'ok': false,
        'normalizedUrl': normalized,
        'message': 'Server responded with status ${res.statusCode} (expected CattleCare API on port 8000).',
      };
    } on TimeoutException {
      return {
        'ok': false,
        'normalizedUrl': normalized,
        'message':
            'Connection timed out at $normalized. Ensure both PC & phone are on the same Wi-Fi/Hotspot and port 8000 is open.',
      };
    } catch (e) {
      return {
        'ok': false,
        'normalizedUrl': normalized,
        'message': 'Cannot reach $normalized ($e)',
      };
    }
  }

  Future<http.Response> get(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    return _executeWithFailover(
      (base) => http
          .get(_buildUri(base, endpoint, queryParameters), headers: headers)
          .timeout(timeout),
    );
  }

  Future<http.Response> post(
    String endpoint, {
    Map<String, String>? headers,
    Object? body,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    return _executeWithFailover(
      (base) => http
          .post(_buildUri(base, endpoint, null), headers: headers, body: body)
          .timeout(timeout),
    );
  }

  Future<http.Response> put(
    String endpoint, {
    Map<String, String>? headers,
    Object? body,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    return _executeWithFailover(
      (base) => http
          .put(_buildUri(base, endpoint, null), headers: headers, body: body)
          .timeout(timeout),
    );
  }

  Future<http.Response> postMultipart(
    String endpoint, {
    Map<String, String>? headers,
    required String fieldName,
    required List<int> fileBytes,
    required String filename,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    return _executeWithFailover((base) async {
      final uri = _buildUri(base, endpoint, null);
      final request = http.MultipartRequest('POST', uri);
      if (headers != null) {
        request.headers.addAll(headers);
      }
      request.files.add(
        http.MultipartFile.fromBytes(fieldName, fileBytes, filename: filename),
      );
      final streamed = await request.send().timeout(timeout);
      return http.Response.fromStream(streamed);
    });
  }

  Future<http.Response> _executeWithFailover(
    Future<http.Response> Function(String baseUrl) action,
  ) async {
    await init();
    final primary = AppConstants.apiBaseUrl;
    try {
      return await action(primary);
    } catch (_) {
      // Only retry the primary URL if its /health responds quickly; otherwise fail over immediately
      if (await _isCattleCareHealthy(primary,
          timeout: const Duration(milliseconds: 1500))) {
        return await action(primary);
      }

      // Discover a healthy candidate across Wi-Fi / Hotspot / USB / Emulator
      final discovered = await discoverWorkingServer();
      if (discovered != null) {
        return await action(discovered);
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

  Future<void> saveWorkingUrl(String candidate) async {
    AppConstants.setBaseUrl(candidate);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          AppConstants.customServerUrlKey, AppConstants.apiBaseUrl);
    } catch (_) {}
  }
}
