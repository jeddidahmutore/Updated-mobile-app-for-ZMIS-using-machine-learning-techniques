import 'package:equatable/equatable.dart';

/// Economic Forecast Model
class EconomicForecast extends Equatable {
  final String mineralType;
  final String scenario;
  final int forecastPeriod;
  final double totalProjectedRevenue;
  final double averageMonthlyRevenue;
  final List<ForecastPoint> forecastPoints;
  final EconomicIndicators? economicIndicators;
  final Map<String, dynamic>? confidence;
  final DateTime timestamp;

  const EconomicForecast({
    required this.mineralType,
    required this.scenario,
    required this.forecastPeriod,
    required this.totalProjectedRevenue,
    required this.averageMonthlyRevenue,
    required this.forecastPoints,
    this.economicIndicators,
    this.confidence,
    required this.timestamp,
  });

  /// Create from JSON
  factory EconomicForecast.fromJson(Map<String, dynamic> json) {
    return EconomicForecast(
      mineralType: json['mineral_type'] as String,
      scenario: json['scenario'] as String,
      forecastPeriod: json['forecast_period'] as int,
      totalProjectedRevenue: (json['total_projected_revenue'] as num).toDouble(),
      averageMonthlyRevenue: (json['average_monthly_revenue'] as num).toDouble(),
      forecastPoints: (json['forecast_points'] as List<dynamic>)
          .map((e) => ForecastPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      economicIndicators: json['economic_indicators'] != null
          ? EconomicIndicators.fromJson(json['economic_indicators'] as Map<String, dynamic>)
          : null,
      confidence: json['confidence'] as Map<String, dynamic>?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'mineral_type': mineralType,
      'scenario': scenario,
      'forecast_period': forecastPeriod,
      'total_projected_revenue': totalProjectedRevenue,
      'average_monthly_revenue': averageMonthlyRevenue,
      'forecast_points': forecastPoints.map((e) => e.toJson()).toList(),
      'economic_indicators': economicIndicators?.toJson(),
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Check if scenario is optimistic
  bool get isOptimistic => scenario.toLowerCase() == 'optimistic';

  /// Check if scenario is base
  bool get isBase => scenario.toLowerCase() == 'base';

  /// Check if scenario is pessimistic
  bool get isPessimistic => scenario.toLowerCase() == 'pessimistic';

  /// Copy with
  EconomicForecast copyWith({
    String? mineralType,
    String? scenario,
    int? forecastPeriod,
    double? totalProjectedRevenue,
    double? averageMonthlyRevenue,
    List<ForecastPoint>? forecastPoints,
    EconomicIndicators? economicIndicators,
    Map<String, dynamic>? confidence,
    DateTime? timestamp,
  }) {
    return EconomicForecast(
      mineralType: mineralType ?? this.mineralType,
      scenario: scenario ?? this.scenario,
      forecastPeriod: forecastPeriod ?? this.forecastPeriod,
      totalProjectedRevenue: totalProjectedRevenue ?? this.totalProjectedRevenue,
      averageMonthlyRevenue: averageMonthlyRevenue ?? this.averageMonthlyRevenue,
      forecastPoints: forecastPoints ?? this.forecastPoints,
      economicIndicators: economicIndicators ?? this.economicIndicators,
      confidence: confidence ?? this.confidence,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [
        mineralType,
        scenario,
        forecastPeriod,
        totalProjectedRevenue,
        averageMonthlyRevenue,
        forecastPoints,
        economicIndicators,
        confidence,
        timestamp,
      ];
}

/// Forecast Point
/// Individual data point in forecast timeline
class ForecastPoint extends Equatable {
  final int month;
  final double revenue;
  final double? upperBound;
  final double? lowerBound;
  final String? date;

  const ForecastPoint({
    required this.month,
    required this.revenue,
    this.upperBound,
    this.lowerBound,
    this.date,
  });

  /// Create from JSON
  factory ForecastPoint.fromJson(Map<String, dynamic> json) {
    return ForecastPoint(
      month: json['month'] as int,
      revenue: (json['revenue'] as num).toDouble(),
      upperBound: json['upper_bound'] != null
          ? (json['upper_bound'] as num).toDouble()
          : null,
      lowerBound: json['lower_bound'] != null
          ? (json['lower_bound'] as num).toDouble()
          : null,
      date: json['date'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'revenue': revenue,
      'upper_bound': upperBound,
      'lower_bound': lowerBound,
      'date': date,
    };
  }

  @override
  List<Object?> get props => [month, revenue, upperBound, lowerBound, date];
}

/// Economic Indicators
/// External economic data used in forecast
class EconomicIndicators extends Equatable {
  final double? copperPrice;
  final double? gdpGrowth;
  final double? inflationRate;
  final String? dataSources;

  const EconomicIndicators({
    this.copperPrice,
    this.gdpGrowth,
    this.inflationRate,
    this.dataSources,
  });

  /// Create from JSON
  factory EconomicIndicators.fromJson(Map<String, dynamic> json) {
    return EconomicIndicators(
      copperPrice: json['copper_price'] != null
          ? (json['copper_price'] as num).toDouble()
          : null,
      gdpGrowth: json['gdp_growth'] != null
          ? (json['gdp_growth'] as num).toDouble()
          : null,
      inflationRate: json['inflation_rate'] != null
          ? (json['inflation_rate'] as num).toDouble()
          : null,
      dataSources: json['data_sources'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'copper_price': copperPrice,
      'gdp_growth': gdpGrowth,
      'inflation_rate': inflationRate,
      'data_sources': dataSources,
    };
  }

  @override
  List<Object?> get props => [copperPrice, gdpGrowth, inflationRate, dataSources];
}
