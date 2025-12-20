import 'package:equatable/equatable.dart';

/// Revenue Prediction Model
/// Result from ML revenue prediction
class RevenuePrediction extends Equatable {
  final double dailyRevenue;
  final double totalRevenue;
  final double confidence;
  final int predictionPeriod;
  final String mineralType;
  final String companyName;
  final Map<String, dynamic>? modelInfo;
  final DateTime timestamp;

  const RevenuePrediction({
    required this.dailyRevenue,
    required this.totalRevenue,
    required this.confidence,
    required this.predictionPeriod,
    required this.mineralType,
    required this.companyName,
    this.modelInfo,
    required this.timestamp,
  });

  /// Create from JSON
  factory RevenuePrediction.fromJson(Map<String, dynamic> json) {
    return RevenuePrediction(
      dailyRevenue: (json['daily_revenue'] as num).toDouble(),
      totalRevenue: (json['total_revenue'] as num).toDouble(),
      confidence: (json['confidence'] as num).toDouble(),
      predictionPeriod: json['prediction_period'] as int,
      mineralType: json['mineral_type'] as String,
      companyName: json['company_name'] as String,
      modelInfo: json['model_info'] as Map<String, dynamic>?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'daily_revenue': dailyRevenue,
      'total_revenue': totalRevenue,
      'confidence': confidence,
      'prediction_period': predictionPeriod,
      'mineral_type': mineralType,
      'company_name': companyName,
      'model_info': modelInfo,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Get confidence percentage
  double get confidencePercentage => confidence * 100;

  /// Check if prediction is highly confident (>95%)
  bool get isHighlyConfident => confidence > 0.95;

  /// Get model accuracy
  double? get modelAccuracy {
    if (modelInfo != null && modelInfo!.containsKey('accuracy')) {
      return (modelInfo!['accuracy'] as num).toDouble();
    }
    return null;
  }

  /// Get model name
  String? get modelName {
    return modelInfo?['model_name'] as String?;
  }

  /// Copy with
  RevenuePrediction copyWith({
    double? dailyRevenue,
    double? totalRevenue,
    double? confidence,
    int? predictionPeriod,
    String? mineralType,
    String? companyName,
    Map<String, dynamic>? modelInfo,
    DateTime? timestamp,
  }) {
    return RevenuePrediction(
      dailyRevenue: dailyRevenue ?? this.dailyRevenue,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      confidence: confidence ?? this.confidence,
      predictionPeriod: predictionPeriod ?? this.predictionPeriod,
      mineralType: mineralType ?? this.mineralType,
      companyName: companyName ?? this.companyName,
      modelInfo: modelInfo ?? this.modelInfo,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [
        dailyRevenue,
        totalRevenue,
        confidence,
        predictionPeriod,
        mineralType,
        companyName,
        modelInfo,
        timestamp,
      ];
}
