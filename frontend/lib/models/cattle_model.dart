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
  final double? valuationAmount;
  final double? lastSalePrice;
  final String? lastSaleDate;
  final String? buyerName;
  final String? buyerContact;
  final String? imageUrl;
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
    this.valuationAmount,
    this.lastSalePrice,
    this.lastSaleDate,
    this.buyerName,
    this.buyerContact,
    this.imageUrl,
    this.createdAt,
  });

  static double? _parseNum(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString());
  }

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
      valuationAmount: _parseNum(json['valuation_amount']),
      lastSalePrice: _parseNum(json['last_sale_price']),
      lastSaleDate: json['last_sale_date'] as String?,
      buyerName: json['buyer_name'] as String?,
      buyerContact: json['buyer_contact'] as String?,
      imageUrl: json['image_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  String? getFullImageUrl(String apiBase) {
    if (imageUrl == null || imageUrl!.isEmpty) return null;
    if (imageUrl!.startsWith('http://') ||
        imageUrl!.startsWith('https://') ||
        imageUrl!.startsWith('data:')) {
      return imageUrl;
    }
    final hostRoot = apiBase.replaceAll(RegExp(r'/api/v1/?$'), '');
    return '$hostRoot$imageUrl';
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
      'valuation_amount': valuationAmount,
      'image_url': imageUrl,
    };
  }
}

class TagReplacementModel {
  final int id;
  final int cattleId;
  final String oldTagId;
  final String newTagId;
  final String reason;
  final String? notes;
  final int? replacedByUserId;
  final String? replacedByName;
  final String? replacedByRole;
  final DateTime? createdAt;

  TagReplacementModel({
    required this.id,
    required this.cattleId,
    required this.oldTagId,
    required this.newTagId,
    required this.reason,
    this.notes,
    this.replacedByUserId,
    this.replacedByName,
    this.replacedByRole,
    this.createdAt,
  });

  factory TagReplacementModel.fromJson(Map<String, dynamic> json) {
    return TagReplacementModel(
      id: json['id'] as int,
      cattleId: json['cattle_id'] as int,
      oldTagId: json['old_tag_id'] as String,
      newTagId: json['new_tag_id'] as String,
      reason: json['reason'] as String,
      notes: json['notes'] as String?,
      replacedByUserId: json['replaced_by_user_id'] as int?,
      replacedByName: json['replaced_by_name'] as String?,
      replacedByRole: json['replaced_by_role'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}