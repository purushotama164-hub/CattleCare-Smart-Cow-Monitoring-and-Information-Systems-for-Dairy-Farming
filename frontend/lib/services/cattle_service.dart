import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/constants.dart';
import 'package:frontend/models/cattle_model.dart';
import 'package:frontend/models/records_model.dart';
import 'package:frontend/services/auth_service.dart';

class CattleService {
  final _authService = AuthService();
  final _api = ApiClient();

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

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

    final response = await _api.get(
      '/cattle/',
      headers: headers,
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CattleModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load cattle records');
    }
  }

  Future<CattleModel?> getCattleById(int cattleId) async {
    final headers = await _getAuthHeaders();
    final response = await _api.get(
      '/cattle/$cattleId',
      headers: headers,
    );
    if (response.statusCode == 200) {
      return CattleModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  // Add a new cow (Authorized only for Field Veterinary Personnel)
  Future<Map<String, dynamic>> addCattle({
    required String tagId,
    String? name,
    required String breed,
    required String gender,
    String? dateOfBirth,
    required int farmId,
    String? ownerUniqueId,
    String status = 'active',
    String? locationOrShed,
    String? notes,
    String? imageUrl,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _api.post(
        '/cattle/',
        headers: headers,
        body: jsonEncode({
          'tag_id': tagId.trim().toUpperCase(),
          'name': name?.trim().isNotEmpty == true ? name!.trim() : null,
          'breed': breed.trim(),
          'gender': gender,
          'date_of_birth': dateOfBirth,
          'farm_id': farmId,
          'owner_unique_id': ownerUniqueId?.trim().isNotEmpty == true
              ? ownerUniqueId!.trim().toUpperCase()
              : null,
          'status': status,
          'location_or_shed': locationOrShed?.trim(),
          'notes': notes?.trim(),
          'image_url': imageUrl?.trim().isNotEmpty == true ? imageUrl!.trim() : null,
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

  Future<CattleModel?> getCattleByTag(String tagId) async {
    final headers = await _getAuthHeaders();
    final response = await _api.get(
      '/cattle/tag/${tagId.trim().toUpperCase()}',
      headers: headers,
    );

    if (response.statusCode == 200) {
      return CattleModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  // Update existing cattle profile, lifecycle status, Dairy valuation amount, and image URL
  Future<Map<String, dynamic>> updateCattle({
    required int cattleId,
    String? name,
    required String breed,
    required String gender,
    String? dateOfBirth,
    required String status,
    String? locationOrShed,
    String? notes,
    double? valuationAmount,
    String? imageUrl,
  }) async {
    final headers = await _getAuthHeaders();
    try {
      final bodyMap = <String, dynamic>{
        'name': name?.trim().isNotEmpty == true ? name!.trim() : null,
        'breed': breed.trim(),
        'gender': gender,
        'date_of_birth': dateOfBirth?.trim().isNotEmpty == true
            ? dateOfBirth!.trim()
            : null,
        'status': status,
        'location_or_shed': locationOrShed?.trim().isNotEmpty == true
            ? locationOrShed!.trim()
            : null,
        'notes': notes?.trim().isNotEmpty == true ? notes!.trim() : null,
      };
      if (valuationAmount != null) {
        bodyMap['valuation_amount'] = valuationAmount;
      }
      if (imageUrl != null) {
        bodyMap['image_url'] = imageUrl.trim().isNotEmpty ? imageUrl.trim() : null;
      }

      final response = await _api.put(
        '/cattle/$cattleId',
        headers: headers,
        body: jsonEncode(bodyMap),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': CattleModel.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Failed to update cattle profile',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Upload cow photo for visual reference & identification
  Future<Map<String, dynamic>> uploadCattleImage({
    required int cattleId,
    required List<int> imageBytes,
    required String filename,
  }) async {
    try {
      final token = await _authService.getToken();
      final uri = Uri.parse('${AppConstants.apiBaseUrl}/cattle/$cattleId/image');
      final request = http.MultipartRequest('POST', uri);
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: filename,
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': CattleModel.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Failed to upload cow photo',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Upload an image file before or during cow registration
  Future<Map<String, dynamic>> uploadRawImage({
    required List<int> imageBytes,
    required String filename,
  }) async {
    try {
      final token = await _authService.getToken();
      final uri = Uri.parse('${AppConstants.apiBaseUrl}/cattle/upload-image');
      final request = http.MultipartRequest('POST', uri);
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.files.add(
        http.MultipartFile.fromBytes('file', imageBytes, filename: filename),
      );
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'imageUrl': data['image_url'] as String};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Failed to upload image',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Sell an existing cow and store the sale transaction in PostgreSQL
  Future<Map<String, dynamic>> sellCattle({
    required int cattleId,
    required String buyerName,
    String? buyerContact,
    String? buyerUniqueId,
    required double salePrice,
    required String saleDate,
    String? notes,
  }) async {
    final headers = await _getAuthHeaders();
    try {
      final response = await _api.post(
        '/cattle/$cattleId/sell',
        headers: headers,
        body: jsonEncode({
          'buyer_name': buyerName.trim(),
          'buyer_contact': buyerContact?.trim().isNotEmpty == true
              ? buyerContact!.trim()
              : null,
          'buyer_unique_id': buyerUniqueId?.trim().isNotEmpty == true
              ? buyerUniqueId!.trim().toUpperCase()
              : null,
          'sale_price': salePrice,
          'sale_date': saleDate,
          'notes': notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        return {'success': true, 'data': CattleSaleModel.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Failed to record cow sale',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<List<CattleSaleModel>> getCattleSales(int cattleId) async {
    final headers = await _getAuthHeaders();
    try {
      final response = await _api.get(
        '/cattle/$cattleId/sales',
        headers: headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((j) => CattleSaleModel.fromJson(j)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // Change / replace cow ear tag (Dairy People, Field Workers, Admin)
  Future<Map<String, dynamic>> changeEarTag({
    required int cattleId,
    required String newTagId,
    required String reason,
    String? notes,
  }) async {
    final headers = await _getAuthHeaders();
    try {
      final response = await _api.post(
        '/cattle/$cattleId/change-tag',
        headers: headers,
        body: jsonEncode({
          'new_tag_id': newTagId.trim().toUpperCase(),
          'reason': reason.trim(),
          'notes': notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        return {'success': true, 'data': TagReplacementModel.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Failed to replace ear tag',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Retrieve chronological history of ear-tag replacements
  Future<List<TagReplacementModel>> getTagHistory(int cattleId) async {
    final headers = await _getAuthHeaders();
    try {
      final response = await _api.get(
        '/cattle/$cattleId/tag-history',
        headers: headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((j) => TagReplacementModel.fromJson(j)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getHealthCertificate(int cattleId) async {
    final headers = await _getAuthHeaders();
    try {
      final response = await _api.get(
        '/cattle/$cattleId/health-certificate',
        headers: headers,
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}