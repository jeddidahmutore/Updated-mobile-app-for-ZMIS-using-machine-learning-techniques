import 'package:equatable/equatable.dart';

/// Mining License Model
class MiningLicense extends Equatable {
  final int id;
  final int companyId;
  final String licenseNumber;
  final String licenseType;
  final String mineralType;
  final String status;
  final DateTime issueDate;
  final DateTime expiryDate;
  final String? location;
  final double? area;
  final String? areaUnit;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const MiningLicense({
    required this.id,
    required this.companyId,
    required this.licenseNumber,
    required this.licenseType,
    required this.mineralType,
    required this.status,
    required this.issueDate,
    required this.expiryDate,
    this.location,
    this.area,
    this.areaUnit,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create from JSON
  factory MiningLicense.fromJson(Map<String, dynamic> json) {
    return MiningLicense(
      id: json['id'] as int,
      companyId: json['company_id'] as int,
      licenseNumber: json['license_number'] as String,
      licenseType: json['license_type'] as String,
      mineralType: json['mineral_type'] as String,
      status: json['status'] as String,
      issueDate: DateTime.parse(json['issue_date'] as String),
      expiryDate: DateTime.parse(json['expiry_date'] as String),
      location: json['location'] as String?,
      area: json['area'] != null ? (json['area'] as num).toDouble() : null,
      areaUnit: json['area_unit'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'license_number': licenseNumber,
      'license_type': licenseType,
      'mineral_type': mineralType,
      'status': status,
      'issue_date': issueDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
      'location': location,
      'area': area,
      'area_unit': areaUnit,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Check if license is active
  bool get isActive => status.toLowerCase() == 'active';

  /// Check if license is expired
  bool get isExpired => DateTime.now().isAfter(expiryDate);

  /// Check if license is expiring soon (within 30 days)
  bool get isExpiringSoon {
    final daysUntilExpiry = expiryDate.difference(DateTime.now()).inDays;
    return daysUntilExpiry <= 30 && daysUntilExpiry > 0;
  }

  /// Days until expiry
  int get daysUntilExpiry {
    return expiryDate.difference(DateTime.now()).inDays;
  }

  /// Copy with
  MiningLicense copyWith({
    int? id,
    int? companyId,
    String? licenseNumber,
    String? licenseType,
    String? mineralType,
    String? status,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? location,
    double? area,
    String? areaUnit,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MiningLicense(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseType: licenseType ?? this.licenseType,
      mineralType: mineralType ?? this.mineralType,
      status: status ?? this.status,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      location: location ?? this.location,
      area: area ?? this.area,
      areaUnit: areaUnit ?? this.areaUnit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        licenseNumber,
        licenseType,
        mineralType,
        status,
        issueDate,
        expiryDate,
        location,
        area,
        areaUnit,
        createdAt,
        updatedAt,
      ];
}
