import 'dart:convert';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/services/auth_service.dart';

class MLService {
  final _authService = AuthService();
  final _api = ApiClient();

  Future<Map<String, dynamic>?> predictHealthRisk(int cattleId) async {
    final token = await _authService.getToken();
    try {
      final res = await _api.get(
        '/ml/predict-risk/$cattleId',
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