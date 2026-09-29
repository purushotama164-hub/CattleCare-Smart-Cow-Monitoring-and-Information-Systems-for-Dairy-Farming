import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:frontend/core/constants.dart';
import 'package:frontend/services/auth_service.dart';

class MLService {
  final _authService = AuthService();

  Future<Map<String, dynamic>?> predictHealthRisk(int cattleId) async {
    final token = await _authService.getToken();
    final res = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/ml/predict-risk/$cattleId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${token ?? ''}',
      },
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    return null;
  }
}