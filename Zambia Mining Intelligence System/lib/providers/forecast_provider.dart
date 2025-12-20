import 'package:flutter/foundation.dart';
import '../models/forecast.dart';
import '../services/api/forecast_service.dart';
import '../utils/logger.dart';

/// Forecast Provider
/// Manages economic forecasting state and API interactions
class ForecastProvider with ChangeNotifier {
  final ForecastService _forecastService = ForecastService();

  // State
  EconomicForecast? _latestForecast;
  Map<String, EconomicForecast>? _multiScenarioForecasts;
  EconomicIndicators? _economicIndicators;
  Map<String, dynamic>? _priceImpactAnalysis;
  Map<String, dynamic>? _copperSensitivity;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  EconomicForecast? get latestForecast => _latestForecast;
  Map<String, EconomicForecast>? get multiScenarioForecasts =>
      _multiScenarioForecasts;
  EconomicIndicators? get economicIndicators => _economicIndicators;
  Map<String, dynamic>? get priceImpactAnalysis => _priceImpactAnalysis;
  Map<String, dynamic>? get copperSensitivity => _copperSensitivity;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Generate mining revenue forecast
  Future<EconomicForecast?> generateForecast({
    required String mineralType,
    required double currentProduction,
    required double currentPrice,
    required int forecastPeriod,
    String scenario = 'base',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _forecastService.getMiningRevenueForecast(
        mineralType: mineralType,
        currentProduction: currentProduction,
        currentPrice: currentPrice,
        forecastPeriod: forecastPeriod,
        scenario: scenario,
      );

      if (response.success && response.data != null) {
        _latestForecast = response.data;
        AppLogger.info('Forecast generated successfully');
        notifyListeners();
        return response.data;
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error generating forecast: ${response.message}');
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = 'Failed to generate forecast';
      AppLogger.error('Exception generating forecast', e);
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Generate multi-scenario forecast
  Future<Map<String, EconomicForecast>?> generateMultiScenarioForecast({
    required String mineralType,
    required double currentProduction,
    required double currentPrice,
    required int forecastPeriod,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _forecastService.getMultiScenarioForecast(
        mineralType: mineralType,
        currentProduction: currentProduction,
        currentPrice: currentPrice,
        forecastPeriod: forecastPeriod,
      );

      if (response.success && response.data != null) {
        _multiScenarioForecasts = response.data;
        AppLogger.info('Multi-scenario forecast generated successfully');
        notifyListeners();
        return response.data;
      } else {
        _errorMessage = response.message;
        AppLogger.error(
            'Error generating multi-scenario forecast: ${response.message}');
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = 'Failed to generate multi-scenario forecast';
      AppLogger.error('Exception generating multi-scenario forecast', e);
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch economic indicators
  Future<void> fetchEconomicIndicators() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _forecastService.getEconomicIndicators();

      if (response.success && response.data != null) {
        _economicIndicators = response.data;
        AppLogger.info('Economic indicators fetched successfully');
      } else {
        _errorMessage = response.message;
        AppLogger.error(
            'Error fetching economic indicators: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch economic indicators';
      AppLogger.error('Exception fetching economic indicators', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Analyze price impact
  Future<Map<String, dynamic>?> analyzePriceImpact({
    required String mineralType,
    required double currentProduction,
    required double currentPrice,
    required double priceChangePercent,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _forecastService.analyzePriceImpact(
        mineralType: mineralType,
        currentProduction: currentProduction,
        currentPrice: currentPrice,
        priceChangePercent: priceChangePercent,
      );

      if (response.success && response.data != null) {
        _priceImpactAnalysis = response.data;
        AppLogger.info('Price impact analysis successful');
        notifyListeners();
        return response.data;
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error analyzing price impact: ${response.message}');
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = 'Failed to analyze price impact';
      AppLogger.error('Exception analyzing price impact', e);
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Run copper sensitivity analysis
  Future<Map<String, dynamic>?> runCopperSensitivityAnalysis({
    required double currentProduction,
    required List<double> priceScenarios,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _forecastService.copperSensitivityAnalysis(
        currentProduction: currentProduction,
        priceScenarios: priceScenarios,
      );

      if (response.success && response.data != null) {
        _copperSensitivity = response.data;
        AppLogger.info('Copper sensitivity analysis successful');
        notifyListeners();
        return response.data;
      } else {
        _errorMessage = response.message;
        AppLogger.error(
            'Error running copper sensitivity analysis: ${response.message}');
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = 'Failed to run copper sensitivity analysis';
      AppLogger.error('Exception running copper sensitivity analysis', e);
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear forecast
  void clearForecast() {
    _latestForecast = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear multi-scenario forecasts
  void clearMultiScenarioForecasts() {
    _multiScenarioForecasts = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear all data
  void clearAll() {
    _latestForecast = null;
    _multiScenarioForecasts = null;
    _economicIndicators = null;
    _priceImpactAnalysis = null;
    _copperSensitivity = null;
    _errorMessage = null;
    notifyListeners();
  }
}
