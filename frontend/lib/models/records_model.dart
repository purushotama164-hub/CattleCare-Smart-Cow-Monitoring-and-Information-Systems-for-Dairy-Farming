class HealthRecordModel {
  final int id;
  final int cattleId;
  final String recordDate;
  final String diagnosis;
  final String? symptoms;
  final String? treatment;
  final String? vetName;
  final String status;
  final String? notes;

  HealthRecordModel({
    required this.id,
    required this.cattleId,
    required this.recordDate,
    required this.diagnosis,
    this.symptoms,
    this.treatment,
    this.vetName,
    required this.status,
    this.notes,
  });

  factory HealthRecordModel.fromJson(Map<String, dynamic> json) {
    return HealthRecordModel(
      id: json['id'] as int,
      cattleId: json['cattle_id'] as int,
      recordDate: json['record_date'] as String,
      diagnosis: json['diagnosis'] as String,
      symptoms: json['symptoms'] as String?,
      treatment: json['treatment'] as String?,
      vetName: json['vet_name'] as String?,
      status: json['status'] as String,
      notes: json['notes'] as String?,
    );
  }
}

class VaccinationModel {
  final int id;
  final int cattleId;
  final String vaccineName;
  final String administeredDate;
  final String? nextDueDate;
  final String? batchNumber;
  final String? administeredBy;
  final String? remarks;

  VaccinationModel({
    required this.id,
    required this.cattleId,
    required this.vaccineName,
    required this.administeredDate,
    this.nextDueDate,
    this.batchNumber,
    this.administeredBy,
    this.remarks,
  });

  factory VaccinationModel.fromJson(Map<String, dynamic> json) {
    return VaccinationModel(
      id: json['id'] as int,
      cattleId: json['cattle_id'] as int,
      vaccineName: json['vaccine_name'] as String,
      administeredDate: json['administered_date'] as String,
      nextDueDate: json['next_due_date'] as String?,
      batchNumber: json['batch_number'] as String?,
      administeredBy: json['administered_by'] as String?,
      remarks: json['remarks'] as String?,
    );
  }
}

class BreedingRecordModel {
  final int id;
  final int cattleId;
  final String inseminationDate;
  final String breedingType;
  final String? sireDetails;
  final bool? isPregnant;
  final String? expectedCalvingDate;
  final String? calvingDate;
  final String? calvingOutcome;
  final String? notes;

  BreedingRecordModel({
    required this.id,
    required this.cattleId,
    required this.inseminationDate,
    required this.breedingType,
    this.sireDetails,
    this.isPregnant,
    this.expectedCalvingDate,
    this.calvingDate,
    this.calvingOutcome,
    this.notes,
  });

  factory BreedingRecordModel.fromJson(Map<String, dynamic> json) {
    return BreedingRecordModel(
      id: json['id'] as int,
      cattleId: json['cattle_id'] as int,
      inseminationDate: json['insemination_date'] as String,
      breedingType: json['breeding_type'] as String,
      sireDetails: json['sire_details'] as String?,
      isPregnant: json['is_pregnant'] as bool?,
      expectedCalvingDate: json['expected_calving_date'] as String?,
      calvingDate: json['calving_date'] as String?,
      calvingOutcome: json['calving_outcome'] as String?,
      notes: json['notes'] as String?,
    );
  }
}

class InsurancePolicyModel {
  final int id;
  final int cattleId;
  final String providerName;
  final String policyNumber;
  final String startDate;
  final String expiryDate;
  final double sumInsured;
  final double? premiumAmount;
  final bool isActive;

  InsurancePolicyModel({
    required this.id,
    required this.cattleId,
    required this.providerName,
    required this.policyNumber,
    required this.startDate,
    required this.expiryDate,
    required this.sumInsured,
    this.premiumAmount,
    required this.isActive,
  });

  static double _parseNum(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  factory InsurancePolicyModel.fromJson(Map<String, dynamic> json) {
    return InsurancePolicyModel(
      id: json['id'] as int,
      cattleId: json['cattle_id'] as int,
      providerName: json['provider_name'] as String,
      policyNumber: json['policy_number'] as String,
      startDate: json['start_date'] as String,
      expiryDate: json['expiry_date'] as String,
      sumInsured: _parseNum(json['sum_insured']),
      premiumAmount: json['premium_amount'] != null ? _parseNum(json['premium_amount']) : null,
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

class CattleSaleModel {
  final int id;
  final int cattleId;
  final String buyerName;
  final String? buyerContact;
  final String? buyerUniqueId;
  final double salePrice;
  final String saleDate;
  final String? notes;

  CattleSaleModel({
    required this.id,
    required this.cattleId,
    required this.buyerName,
    this.buyerContact,
    this.buyerUniqueId,
    required this.salePrice,
    required this.saleDate,
    this.notes,
  });

  factory CattleSaleModel.fromJson(Map<String, dynamic> json) {
    return CattleSaleModel(
      id: json['id'] as int,
      cattleId: json['cattle_id'] as int,
      buyerName: json['buyer_name'] as String,
      buyerContact: json['buyer_contact'] as String?,
      buyerUniqueId: json['buyer_unique_id'] as String?,
      salePrice: double.tryParse(json['sale_price'].toString()) ?? 0.0,
      saleDate: json['sale_date'] as String,
      notes: json['notes'] as String?,
    );
  }
}