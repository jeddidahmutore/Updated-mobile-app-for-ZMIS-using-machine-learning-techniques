import 'package:equatable/equatable.dart';

/// Fraud Detection Result Model
class FraudDetectionResult extends Equatable {
  final double fraudProbability;
  final String riskLevel;
  final List<String> riskFactors;
  final List<String> recommendations;
  final Map<String, dynamic>? details;
  final Map<String, dynamic>? modelMetrics;
  final DateTime timestamp;

  const FraudDetectionResult({
    required this.fraudProbability,
    required this.riskLevel,
    required this.riskFactors,
    required this.recommendations,
    this.details,
    this.modelMetrics,
    required this.timestamp,
  });

  /// Create from JSON
  factory FraudDetectionResult.fromJson(Map<String, dynamic> json) {
    return FraudDetectionResult(
      fraudProbability: (json['fraud_probability'] as num).toDouble(),
      riskLevel: json['risk_level'] as String,
      riskFactors: (json['risk_factors'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      recommendations: (json['recommendations'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      details: json['details'] as Map<String, dynamic>?,
      modelMetrics: json['model_metrics'] as Map<String, dynamic>?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'fraud_probability': fraudProbability,
      'risk_level': riskLevel,
      'risk_factors': riskFactors,
      'recommendations': recommendations,
      'details': details,
      'model_metrics': modelMetrics,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Get fraud probability percentage
  double get fraudPercentage => fraudProbability * 100;

  /// Check if risk is low (0-25%)
  bool get isLowRisk => fraudProbability <= 0.25;

  /// Check if risk is medium (25-50%)
  bool get isMediumRisk => fraudProbability > 0.25 && fraudProbability <= 0.50;

  /// Check if risk is high (50-75%)
  bool get isHighRisk => fraudProbability > 0.50 && fraudProbability <= 0.75;

  /// Check if risk is critical (75-100%)
  bool get isCriticalRisk => fraudProbability > 0.75;

  /// Get model accuracy
  double? get modelAccuracy {
    if (modelMetrics != null && modelMetrics!.containsKey('accuracy')) {
      return (modelMetrics!['accuracy'] as num).toDouble();
    }
    return null;
  }

  /// Get model precision
  double? get modelPrecision {
    if (modelMetrics != null && modelMetrics!.containsKey('precision')) {
      return (modelMetrics!['precision'] as num).toDouble();
    }
    return null;
  }

  /// Get model recall
  double? get modelRecall {
    if (modelMetrics != null && modelMetrics!.containsKey('recall')) {
      return (modelMetrics!['recall'] as num).toDouble();
    }
    return null;
  }

  /// Copy with
  FraudDetectionResult copyWith({
    double? fraudProbability,
    String? riskLevel,
    List<String>? riskFactors,
    List<String>? recommendations,
    Map<String, dynamic>? details,
    Map<String, dynamic>? modelMetrics,
    DateTime? timestamp,
  }) {
    return FraudDetectionResult(
      fraudProbability: fraudProbability ?? this.fraudProbability,
      riskLevel: riskLevel ?? this.riskLevel,
      riskFactors: riskFactors ?? this.riskFactors,
      recommendations: recommendations ?? this.recommendations,
      details: details ?? this.details,
      modelMetrics: modelMetrics ?? this.modelMetrics,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [
        fraudProbability,
        riskLevel,
        riskFactors,
        recommendations,
        details,
        modelMetrics,
        timestamp,
      ];
}
