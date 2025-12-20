import 'package:dio/dio.dart';
import '../../models/api_response.dart';
import '../../models/forecast.dart';
import '../../constants/api_endpoints.dart';
import '../../utils/api_client.dart';
import '../../utils/logger.dart';

/// Forecast Service
/// Handles all economic forecasting API calls
class ForecastService {
  final ApiClient _apiClient = ApiClient();

  /// Get mining revenue forecast
  Future<ApiResponse<EconomicForecast>> getMiningRevenueForecast({
    required String mineralType,
    required double currentProduction,
    required double currentPrice,
    required int forecastPeriod,
    String scenario = 'base',
  }) async {
    try {
      AppLogger.info('Fetching mining revenue forecast for $mineralType');

      final data = {
        'mineral_type': mineralType,
        'current_production_mt': currentProduction,
        'current_price_usd': currentPrice,
        'months_ahead': forecastPeriod,
        'scenario': scenario,
      };

      final response = await _apiClient.post(
        ApiEndpoints.miningRevenueForecast,
        data: data,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Forecast response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        // Parse backend response into EconomicForecast model
        final forecastData = responseData['forecast'] as Map<String, dynamic>;
        final forecast = _parseForecastResponse(forecastData);

        AppLogger.info('Mining revenue forecast successful');

        return ApiResponse.success(
          data: forecast,
          message: 'Forecast generated successfully',
        );
      } else {
        throw Exception('Failed to generate forecast');
      }
    } on DioException catch (e) {
      AppLogger.error('Error generating forecast', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to generate forecast',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error generating forecast', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Parse backend forecast response into EconomicForecast model
  EconomicForecast _parseForecastResponse(Map<String, dynamic> data) {
    final summary = data['forecast_summary'] as Map<String, dynamic>;
    final monthlyForecasts = data['monthly_forecasts'] as List<dynamic>;
    final economicContext = data['economic_context'] as Map<String, dynamic>?;

    // Convert monthly forecasts to ForecastPoint list
    final forecastPoints = <ForecastPoint>[];
    for (int i = 0; i < monthlyForecasts.length; i++) {
      final monthData = monthlyForecasts[i] as Map<String, dynamic>;
      forecastPoints.add(ForecastPoint(
        month: i + 1,
        revenue: (monthData['revenue_usd'] as num).toDouble(),
        date: monthData['month'] as String?,
      ));
    }

    // Parse economic indicators
    EconomicIndicators? indicators;
    if (economicContext != null) {
      final indicatorsData =
          economicContext['economic_indicators'] as Map<String, dynamic>?;
      if (indicatorsData != null && indicatorsData.isNotEmpty) {
        indicators = EconomicIndicators(
          copperPrice: summary['current_price_usd_per_mt'] != null
              ? (summary['current_price_usd_per_mt'] as num).toDouble()
              : null,
          gdpGrowth: indicatorsData['gdp_growth_rate'] != null
              ? (indicatorsData['gdp_growth_rate'] as num).toDouble()
              : null,
          inflationRate: indicatorsData['inflation_rate'] != null
              ? (indicatorsData['inflation_rate'] as num).toDouble()
              : null,
          dataSources: economicContext['copper_price_source'] as String?,
        );
      }
    }

    return EconomicForecast(
      mineralType: summary['mineral_type'] as String,
      scenario: summary['scenario'] as String,
      forecastPeriod: summary['forecast_horizon_months'] as int,
      totalProjectedRevenue:
          (summary['total_forecast_revenue_usd'] as num).toDouble(),
      averageMonthlyRevenue:
          (summary['average_monthly_revenue_usd'] as num).toDouble(),
      forecastPoints: forecastPoints,
      economicIndicators: indicators,
      confidence: null,
      timestamp: data['generated_at'] != null
          ? DateTime.parse(data['generated_at'] as String)
          : DateTime.now(),
    );
  }

  /// Get multi-scenario forecast comparison
  Future<ApiResponse<Map<String, EconomicForecast>>> getMultiScenarioForecast({
    required String mineralType,
    required double currentProduction,
    required double currentPrice,
    required int forecastPeriod,
  }) async {
    try {
      AppLogger.info('Fetching multi-scenario forecast for $mineralType');

      final data = {
        'mineral_type': mineralType,
        'current_production_mt': currentProduction,
        'current_price_usd': currentPrice,
        'months_ahead': forecastPeriod,
      };

      final response = await _apiClient.post(
        ApiEndpoints.multiScenario,
        data: data,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Multi-scenario response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        final scenarios = <String, EconomicForecast>{};
        final scenariosData = responseData['scenarios'] as Map<String, dynamic>?;

        if (scenariosData != null) {
          for (final entry in scenariosData.entries) {
            // Parse each scenario using the same parser
            scenarios[entry.key] = _parseForecastResponse(
              entry.value as Map<String, dynamic>,
            );
          }
        }

        AppLogger.info('Multi-scenario forecast successful');

        return ApiResponse.success(
          data: scenarios,
          message: 'Multi-scenario forecast generated successfully',
        );
      } else {
        throw Exception('Failed to generate multi-scenario forecast');
      }
    } on DioException catch (e) {
      AppLogger.error('Error generating multi-scenario forecast', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ??
            'Failed to generate multi-scenario forecast',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error generating multi-scenario forecast', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get economic indicators
  Future<ApiResponse<EconomicIndicators>> getEconomicIndicators() async {
    try {
      AppLogger.info('Fetching economic indicators');

      final response = await _apiClient.get(ApiEndpoints.economicIndicators);

      if (response.statusCode == 200) {
        AppLogger.debug('Economic indicators response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        final indicators = EconomicIndicators.fromJson(
          responseData as Map<String, dynamic>,
        );

        AppLogger.info('Economic indicators fetched successfully');

        return ApiResponse.success(
          data: indicators,
          message: 'Economic indicators fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch economic indicators');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching economic indicators', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ??
            'Failed to fetch economic indicators',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching economic indicators', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Analyze price impact on revenue
  Future<ApiResponse<Map<String, dynamic>>> analyzePriceImpact({
    required String mineralType,
    required double currentProduction,
    required double currentPrice,
    required double priceChangePercent,
  }) async {
    try {
      AppLogger.info('Analyzing price impact for $mineralType');

      final data = {
        'mineral_type': mineralType,
        'current_production': currentProduction,
        'current_price': currentPrice,
        'price_change_percent': priceChangePercent,
      };

      final response = await _apiClient.post(
        ApiEndpoints.priceImpact,
        data: data,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Price impact response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Price impact analysis successful');

        return ApiResponse.success(
          data: responseData as Map<String, dynamic>,
          message: 'Price impact analysis successful',
        );
      } else {
        throw Exception('Failed to analyze price impact');
      }
    } on DioException catch (e) {
      AppLogger.error('Error analyzing price impact', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to analyze price impact',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error analyzing price impact', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Copper price sensitivity analysis
  Future<ApiResponse<Map<String, dynamic>>> copperSensitivityAnalysis({
    required double currentProduction,
    required List<double> priceScenarios,
  }) async {
    try {
      AppLogger.info('Running copper sensitivity analysis');

      final data = {
        'current_production': currentProduction,
        'price_scenarios': priceScenarios,
      };

      final response = await _apiClient.post(
        ApiEndpoints.copperSensitivity,
        data: data,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Copper sensitivity response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Copper sensitivity analysis successful');

        return ApiResponse.success(
          data: responseData as Map<String, dynamic>,
          message: 'Copper sensitivity analysis successful',
        );
      } else {
        throw Exception('Failed to run copper sensitivity analysis');
      }
    } on DioException catch (e) {
      AppLogger.error('Error running copper sensitivity analysis', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ??
            'Failed to run copper sensitivity analysis',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error running copper sensitivity analysis', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }
}
