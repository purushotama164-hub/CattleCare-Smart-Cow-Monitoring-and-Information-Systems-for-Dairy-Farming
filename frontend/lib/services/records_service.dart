import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:frontend/core/constants.dart';
import 'package:frontend/models/records_model.dart';
import 'package:frontend/services/auth_service.dart';

class RecordsService {
  final _authService = AuthService();

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  // ---------------- HEALTH RECORDS ----------------
  Future<List<HealthRecordModel>> getHealthRecords(int cattleId) async {
    final headers = await _getAuthHeaders();
    final res = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/health-records/cattle/$cattleId'),
      headers: headers,
    );
    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((j) => HealthRecordModel.fromJson(j)).toList();
    }
    return [];
  }

  Future<bool> addHealthRecord({
    required int cattleId,
    required String diagnosis,
    String? symptoms,
    String? treatment,
    String? vetName,
    String status = 'under_treatment',
    String? notes,
  }) async {
    final headers = await _getAuthHeaders();
    final res = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/health-records/'),
      headers: headers,
      body: jsonEncode({
        'cattle_id': cattleId,
        'record_date': DateTime.now().toIso8601String().split('T')[0],
        'diagnosis': diagnosis.trim(),
        'symptoms': symptoms?.trim(),
        'treatment': treatment?.trim(),
        'vet_name': vetName?.trim(),
        'status': status,
        'notes': notes?.trim(),
      }),
    );
    return res.statusCode == 201;
  }

  // ---------------- VACCINATIONS ----------------
  Future<List<VaccinationModel>> getVaccinations(int cattleId) async {
    final headers = await _getAuthHeaders();
    final res = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/vaccinations/cattle/$cattleId'),
      headers: headers,
    );
    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((j) => VaccinationModel.fromJson(j)).toList();
    }
    return [];
  }

  Future<bool> addVaccination({
    required int cattleId,
    required String vaccineName,
    required String administeredDate,
    String? nextDueDate,
    String? batchNumber,
    String? administeredBy,
    String? remarks,
  }) async {
    final headers = await _getAuthHeaders();
    final res = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/vaccinations/'),
      headers: headers,
      body: jsonEncode({
        'cattle_id': cattleId,
        'vaccine_name': vaccineName.trim(),
        'administered_date': administeredDate,
        'next_due_date': nextDueDate,
        'batch_number': batchNumber?.trim(),
        'administered_by': administeredBy?.trim(),
        'remarks': remarks?.trim(),
      }),
    );
    return res.statusCode == 201;
  }

  // ---------------- BREEDING ----------------
  Future<List<BreedingRecordModel>> getBreedingRecords(int cattleId) async {
    final headers = await _getAuthHeaders();
    final res = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/breeding/cattle/$cattleId'),
      headers: headers,
    );
    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((j) => BreedingRecordModel.fromJson(j)).toList();
    }
    return [];
  }

  Future<bool> addBreedingRecord({
    required int cattleId,
    required String inseminationDate,
    String breedingType = 'artificial_insemination',
    String? sireDetails,
    String? notes,
  }) async {
    final headers = await _getAuthHeaders();
    final res = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/breeding/'),
      headers: headers,
      body: jsonEncode({
        'cattle_id': cattleId,
        'insemination_date': inseminationDate,
        'breeding_type': breedingType,
        'sire_details': sireDetails?.trim(),
        'notes': notes?.trim(),
      }),
    );
    return res.statusCode == 201;
  }
}