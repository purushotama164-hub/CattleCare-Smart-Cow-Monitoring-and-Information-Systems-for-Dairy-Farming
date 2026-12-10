import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/constants.dart';
import 'package:frontend/models/user_model.dart';

class AuthService {
  final _api = ApiClient();

  Map<String, dynamic> _decodeMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }

  // Register a new staff user (Vet Doctor, Field Worker, Insurance People, Dairy People)
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
    required String role,
    String? uniqueId,
  }) async {
    try {
      final token = await getToken();
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await _api.post(
        '/auth/register',
        headers: headers,
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'password': password,
          'full_name': fullName.trim(),
          'phone_number': phoneNumber?.trim(),
          'role': role,
          'unique_id': uniqueId?.trim().isNotEmpty == true
              ? uniqueId!.trim().toUpperCase()
              : null,
        }),
      );

      final data = _decodeMap(response.body);

      if (response.statusCode == 201 && data.isNotEmpty) {
        return {'success': true, 'data': UserModel.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Registration failed (${response.statusCode})',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message':
            'Cannot reach CattleCare server (${AppConstants.apiBaseUrl}). Ensure FastAPI is running on port 8000 and phone is on the same Wi-Fi.',
      };
    }
  }

  // Register a Farmer (Restricted exclusively to Dairy People)
  Future<Map<String, dynamic>> registerFarmerByDairy({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
    String? uniqueId,
  }) async {
    try {
      final token = await getToken();
      final response = await _api.post(
        '/auth/register-farmer',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'password': password,
          'full_name': fullName.trim(),
          'phone_number': phoneNumber?.trim(),
          'role': 'farmer',
          'unique_id': uniqueId?.trim().isNotEmpty == true
              ? uniqueId!.trim().toUpperCase()
              : null,
        }),
      );

      final data = _decodeMap(response.body);
      if (response.statusCode == 201 && data.isNotEmpty) {
        return {'success': true, 'data': UserModel.fromJson(data)};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Failed to register farmer (${response.statusCode})',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message':
            'Cannot reach CattleCare server (${AppConstants.apiBaseUrl}). Ensure FastAPI is running on port 8000.',
      };
    }
  }

  // Login using JSON endpoint (accepts Unique ID e.g. VET-001, FRM-001 or Email)
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String? role,
  }) async {
    try {
      final bodyMap = <String, dynamic>{
        'email': email.trim(),
        'password': password,
      };
      if (role != null && role.isNotEmpty) {
        bodyMap['role'] = role;
      }

      final response = await _api.post(
        '/auth/login/json',
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(bodyMap),
      );

      final data = _decodeMap(response.body);

      if (response.statusCode == 200 && data['access_token'] != null) {
        final token = data['access_token'] as String;
        final user = UserModel.fromJson(data['user']);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, token);
        await prefs.setString(AppConstants.userEmailKey, user.email);
        await prefs.setString(AppConstants.userNameKey, user.fullName);
        await prefs.setString(AppConstants.userRoleKey, user.role);
        await prefs.setString(AppConstants.userUniqueIdKey, user.uniqueId ?? '');

        return {'success': true, 'user': user, 'token': token};
      } else {
        return {
          'success': false,
          'message': data['detail'] ??
              (data.isEmpty
                  ? 'Unexpected server response (${response.statusCode}) at ${AppConstants.apiBaseUrl}. Ensure CattleCare API is running on port 8000.'
                  : 'Invalid Unique ID/email or password'),
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message':
            'Cannot reach CattleCare server at ${AppConstants.apiBaseUrl}. Tap "Server IP" to set your PC Wi-Fi IP (port 8000).',
      };
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.userNameKey) ?? 'Farmer';
  }

  Future<String> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.userRoleKey) ?? 'farmer';
  }

  Future<String> getUserUniqueId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.userUniqueIdKey) ?? '';
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userEmailKey);
    await prefs.remove(AppConstants.userNameKey);
    await prefs.remove(AppConstants.userRoleKey);
    await prefs.remove(AppConstants.userUniqueIdKey);
  }

  // Get all registered users and statistics (Dairy People exclusive)
  Future<Map<String, dynamic>> getUsersDirectory() async {
    try {
      final token = await getToken();
      final response = await _api.get(
        '/auth/users',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Failed to load users directory',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Update a Farmer's details (Dairy People exclusive)
  Future<Map<String, dynamic>> updateFarmerDetails({
    required int farmerId,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? farmName,
    String? farmLocation,
    bool? isActive,
    String? newPassword,
  }) async {
    try {
      final token = await getToken();
      final bodyMap = <String, dynamic>{};
      if (fullName != null && fullName.trim().isNotEmpty) {
        bodyMap['full_name'] = fullName.trim();
      }
      if (phoneNumber != null) {
        bodyMap['phone_number'] = phoneNumber.trim();
      }
      if (email != null && email.trim().isNotEmpty) {
        bodyMap['email'] = email.trim().toLowerCase();
      }
      if (farmName != null && farmName.trim().isNotEmpty) {
        bodyMap['farm_name'] = farmName.trim();
      }
      if (farmLocation != null && farmLocation.trim().isNotEmpty) {
        bodyMap['farm_location'] = farmLocation.trim();
      }
      if (isActive != null) {
        bodyMap['is_active'] = isActive;
      }
      if (newPassword != null && newPassword.trim().isNotEmpty) {
        bodyMap['password'] = newPassword.trim();
      }

      final response = await _api.put(
        '/auth/farmers/$farmerId',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
        body: jsonEncode(bodyMap),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['detail'] ?? 'Failed to update farmer details',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
}