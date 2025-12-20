import 'package:equatable/equatable.dart';

/// Mining Company Model
class Company extends Equatable {
  final int id;
  final String name;
  final String registrationNumber;
  final String status;
  final String? contactEmail;
  final String? contactPhone;
  final String? address;
  final String? website;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Company({
    required this.id,
    required this.name,
    required this.registrationNumber,
    required this.status,
    this.contactEmail,
    this.contactPhone,
    this.address,
    this.website,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create from JSON
  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] as int,
      name: json['name'] as String,
      registrationNumber: json['registration_number'] as String,
      status: json['status'] as String,
      contactEmail: json['contact_email'] as String?,
      contactPhone: json['contact_phone'] as String?,
      address: json['address'] as String?,
      website: json['website'] as String?,
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? _parseDateTime(json['updated_at'])
          : null,
    );
  }

  /// Parse DateTime from various formats
  static DateTime _parseDateTime(dynamic dateValue) {
    if (dateValue == null) {
      return DateTime.now();
    }

    if (dateValue is DateTime) {
      return dateValue;
    }

    try {
      // Try to parse the date string
      return DateTime.parse(dateValue.toString());
    } catch (e) {
      // If parsing fails, return current time
      return DateTime.now();
    }
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'registration_number': registrationNumber,
      'status': status,
      'contact_email': contactEmail,
      'contact_phone': contactPhone,
      'address': address,
      'website': website,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Check if company is active
  bool get isActive => status.toLowerCase() == 'active';

  /// Check if company is inactive
  bool get isInactive => status.toLowerCase() == 'inactive';

  /// Check if company is suspended
  bool get isSuspended => status.toLowerCase() == 'suspended';

  /// Copy with
  Company copyWith({
    int? id,
    String? name,
    String? registrationNumber,
    String? status,
    String? contactEmail,
    String? contactPhone,
    String? address,
    String? website,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Company(
      id: id ?? this.id,
      name: name ?? this.name,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      status: status ?? this.status,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      address: address ?? this.address,
      website: website ?? this.website,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        registrationNumber,
        status,
        contactEmail,
        contactPhone,
        address,
        website,
        createdAt,
        updatedAt,
      ];
}
