import 'dart:convert';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/services/auth_service.dart';

class DashboardService {
  final _authService = AuthService();
  final _api = ApiClient();

  Future<Map<String, dynamic>?> getDashboardSummary() async {
    try {
      final token = await _authService.getToken();
      final res = await _api.get(
        '/dashboard/summary',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
    } catch (_) {}
    return null;
  }
}