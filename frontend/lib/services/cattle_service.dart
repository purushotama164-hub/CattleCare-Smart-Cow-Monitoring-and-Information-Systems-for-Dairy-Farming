import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:frontend/core/constants.dart';
import 'package:frontend/models/cattle_model.dart';
import 'package:frontend/services/auth_service.dart';

class CattleService {
  final _authService = AuthService();

  // Helper to build authenticated headers with Bearer token
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  // Get list of cattle with optional search and status filter
  Future<List<CattleModel>> getCattle({
    String? search,
    String? status,
  }) async {
    final headers = await _getAuthHeaders();
    final queryParams = <String, String>{};

    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (status != null && status.isNotEmpty && status != 'all') {
      queryParams['status'] = status.toLowerCase();
    }

    final uri = Uri.parse('${AppConstants.apiBaseUrl}/cattle/')
        .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CattleModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load cattle records');
    }
  }

  // Add a new cow
  Future<Map<String, dynamic>> addCattle({
    required String tagId,
    String? name,
    required String breed,
    required String gender,
    String? dateOfBirth,
    required int farmId,
    String status = 'active',
    String? locationOrShed,
    String? notes,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiBaseUrl}/cattle/'),
        headers: headers,
        body: jsonEncode({
          'tag_id': tagId.trim().toUpperCase(),
          'name': name?.trim().isNotEmpty == true ? name!.trim() : null,
          'breed': breed.trim(),
          'gender': gender,
          'date_of_birth': dateOfBirth,
          'farm_id': farmId,
          'status': status,
          'location_or_shed': locationOrShed?.trim(),
          'notes': notes?.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'data': CattleModel.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Failed to register cattle',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Search cattle directly by unique Ear-Tag ID
  Future<CattleModel?> getCattleByTag(String tagId) async {
    final headers = await _getAuthHeaders();
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/cattle/tag/${tagId.trim().toUpperCase()}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return CattleModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }
}