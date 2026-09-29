class CattleModel {
  final int id;
  final String tagId;
  final String? name;
  final String breed;
  final String gender;
  final String? dateOfBirth;
  final int farmId;
  final String status;
  final String? locationOrShed;
  final String? notes;
  final DateTime? createdAt;

  CattleModel({
    required this.id,
    required this.tagId,
    this.name,
    required this.breed,
    required this.gender,
    this.dateOfBirth,
    required this.farmId,
    required this.status,
    this.locationOrShed,
    this.notes,
    this.createdAt,
  });

  factory CattleModel.fromJson(Map<String, dynamic> json) {
    return CattleModel(
      id: json['id'] as int,
      tagId: json['tag_id'] as String,
      name: json['name'] as String?,
      breed: json['breed'] as String,
      gender: json['gender'] as String,
      dateOfBirth: json['date_of_birth'] as String?,
      farmId: json['farm_id'] as int,
      status: json['status'] as String,
      locationOrShed: json['location_or_shed'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tag_id': tagId,
      'name': name,
      'breed': breed,
      'gender': gender,
      'date_of_birth': dateOfBirth,
      'farm_id': farmId,
      'status': status,
      'location_or_shed': locationOrShed,
      'notes': notes,
    };
  }
}