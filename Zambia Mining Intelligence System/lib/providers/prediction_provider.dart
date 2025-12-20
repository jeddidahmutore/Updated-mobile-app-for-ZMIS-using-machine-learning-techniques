import 'package:flutter/foundation.dart';
import '../services/api/prediction_service.dart';
import '../utils/logger.dart';

/// Prediction Provider
/// Manages ML prediction state and API interactions
class PredictionProvider with ChangeNotifier {
  final PredictionService _predictionService = PredictionService();

  // State
  Map<String, dynamic>? _latestPrediction;
  Map<String, dynamic>? _latestFraudAnalysis;
  Map<String, dynamic>? _modelInfo;
  List<Map<String, dynamic>> _historicalPredictions = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Map<String, dynamic>? get latestPrediction => _latestPrediction;
  Map<String, dynamic>? get latestFraudAnalysis => _latestFraudAnalysis;
  Map<String, dynamic>? get modelInfo => _modelInfo;
  List<Map<String, dynamic>> get historicalPredictions => _historicalPredictions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Predict revenue
  Future<Map<String, dynamic>?> predictRevenue({
    required String companyName,
    required String mineralType,
    required double quantityProduced,
    required double marketPrice,
    int predictionPeriod = 30,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _predictionService.predictRevenue(
        companyName: companyName,
        mineralType: mineralType,
        quantityProduced: quantityProduced,
        marketPrice: marketPrice,
        predictionPeriod: predictionPeriod,
      );

      if (response.success && response.data != null) {
        _latestPrediction = response.data;
        AppLogger.info('Revenue prediction successful');
        notifyListeners();
        return response.data;
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error predicting revenue: ${response.message}');
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = 'Failed to predict revenue';
      AppLogger.error('Exception predicting revenue', e);
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Detect fraud
  Future<Map<String, dynamic>?> detectFraud({
    required String companyName,
    required String mineralType,
    required double quantityProduced,
    required double marketPrice,
    required double totalValue,
    required double expectedRoyalty,
    required double actualRoyaltyPaid,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _predictionService.detectFraud(
        companyName: companyName,
        mineralType: mineralType,
        quantityProduced: quantityProduced,
        marketPrice: marketPrice,
        totalValue: totalValue,
        expectedRoyalty: expectedRoyalty,
        actualRoyaltyPaid: actualRoyaltyPaid,
      );

      if (response.success && response.data != null) {
        _latestFraudAnalysis = response.data;
        AppLogger.info('Fraud detection successful');
        notifyListeners();
        return response.data;
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error detecting fraud: ${response.message}');
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = 'Failed to detect fraud';
      AppLogger.error('Exception detecting fraud', e);
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch historical predictions
  Future<void> fetchHistoricalPredictions({
    String? mineralType,
    int limit = 50,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _predictionService.getHistoricalPredictions(
        mineralType: mineralType,
        limit: limit,
      );

      if (response.success && response.data != null) {
        _historicalPredictions = response.data ?? [];
        AppLogger.info('Fetched ${_historicalPredictions.length} historical predictions');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching historical predictions: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch historical predictions';
      AppLogger.error('Exception fetching historical predictions', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch model info
  Future<void> fetchModelInfo() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _predictionService.getModelInfo();

      if (response.success && response.data != null) {
        _modelInfo = response.data;
        AppLogger.info('Model info fetched successfully');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching model info: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch model info';
      AppLogger.error('Exception fetching model info', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear prediction results
  void clearPrediction() {
    _latestPrediction = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear fraud analysis
  void clearFraudAnalysis() {
    _latestFraudAnalysis = null;
    _errorMessage = null;
    notifyListeners();
  }
}
