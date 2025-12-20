import 'package:equatable/equatable.dart';

/// Production Report Model
class ProductionReport extends Equatable {
  final int id;
  final int companyId;
  final String companyName;
  final String mineralType;
  final double quantityProduced;
  final String quantityUnit;
  final double marketPrice;
  final String currency;
  final double totalValue;
  final double royaltyRate;
  final double royaltyDue;
  final DateTime reportDate;
  final String status;
  final String? notes;
  final int? submittedBy;
  final int? approvedBy;
  final DateTime? approvedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const ProductionReport({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.mineralType,
    required this.quantityProduced,
    required this.quantityUnit,
    required this.marketPrice,
    required this.currency,
    required this.totalValue,
    required this.royaltyRate,
    required this.royaltyDue,
    required this.reportDate,
    required this.status,
    this.notes,
    this.submittedBy,
    this.approvedBy,
    this.approvedAt,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create from JSON
  factory ProductionReport.fromJson(Map<String, dynamic> json) {
    return ProductionReport(
      id: _parseInt(json['id']) ?? 0,
      companyId: _parseInt(json['company_id']) ?? 0,
      companyName: json['company_name'] as String? ?? 'Unknown Company',
      mineralType: json['mineral_type'] as String? ?? 'Unknown',
      quantityProduced: _parseDouble(json['quantity_produced']) ?? 0.0,
      quantityUnit: json['quantity_unit'] as String? ?? json['unit'] as String? ?? 'MT',
      marketPrice: _parseDouble(json['market_price']) ?? 0.0,
      currency: json['currency'] as String? ?? 'USD',
      totalValue: _parseDouble(json['total_value']) ?? 0.0,
      royaltyRate: _parseDouble(json['royalty_rate']) ?? 0.06,
      royaltyDue: _parseDouble(json['royalty_due']) ?? 0.0,
      reportDate: _parseDateTime(json['report_date']),
      status: json['status'] as String? ?? 'pending',
      notes: json['notes'] as String?,
      submittedBy: _parseInt(json['submitted_by']),
      approvedBy: _parseInt(json['approved_by']),
      approvedAt: json['approved_at'] != null
          ? _parseDateTime(json['approved_at'])
          : null,
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? _parseDateTime(json['updated_at'])
          : null,
    );
  }

  /// Parse int from various formats (int, String, or null)
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// Parse double from various formats (num, String, or null)
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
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
      'company_id': companyId,
      'company_name': companyName,
      'mineral_type': mineralType,
      'quantity_produced': quantityProduced,
      'quantity_unit': quantityUnit,
      'market_price': marketPrice,
      'currency': currency,
      'total_value': totalValue,
      'royalty_rate': royaltyRate,
      'royalty_due': royaltyDue,
      'report_date': reportDate.toIso8601String(),
      'status': status,
      'notes': notes,
      'submitted_by': submittedBy,
      'approved_by': approvedBy,
      'approved_at': approvedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Check if report is pending
  bool get isPending => status.toLowerCase() == 'pending';

  /// Check if report is approved
  bool get isApproved => status.toLowerCase() == 'approved';

  /// Check if report is rejected
  bool get isRejected => status.toLowerCase() == 'rejected';

  /// Calculate royalty percentage
  double get royaltyPercentage => royaltyRate * 100;

  /// Copy with
  ProductionReport copyWith({
    int? id,
    int? companyId,
    String? companyName,
    String? mineralType,
    double? quantityProduced,
    String? quantityUnit,
    double? marketPrice,
    String? currency,
    double? totalValue,
    double? royaltyRate,
    double? royaltyDue,
    DateTime? reportDate,
    String? status,
    String? notes,
    int? submittedBy,
    int? approvedBy,
    DateTime? approvedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductionReport(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      mineralType: mineralType ?? this.mineralType,
      quantityProduced: quantityProduced ?? this.quantityProduced,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      marketPrice: marketPrice ?? this.marketPrice,
      currency: currency ?? this.currency,
      totalValue: totalValue ?? this.totalValue,
      royaltyRate: royaltyRate ?? this.royaltyRate,
      royaltyDue: royaltyDue ?? this.royaltyDue,
      reportDate: reportDate ?? this.reportDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      submittedBy: submittedBy ?? this.submittedBy,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        companyName,
        mineralType,
        quantityProduced,
        quantityUnit,
        marketPrice,
        currency,
        totalValue,
        royaltyRate,
        royaltyDue,
        reportDate,
        status,
        notes,
        submittedBy,
        approvedBy,
        approvedAt,
        createdAt,
        updatedAt,
      ];
}
