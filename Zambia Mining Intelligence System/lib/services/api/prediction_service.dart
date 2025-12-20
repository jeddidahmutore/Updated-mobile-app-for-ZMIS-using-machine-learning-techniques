import 'package:dio/dio.dart';
import '../../models/api_response.dart';
import '../../constants/api_endpoints.dart';
import '../../utils/api_client.dart';
import '../../utils/logger.dart';

/// Prediction Service
/// Handles all ML prediction-related API calls
class PredictionService {
  final ApiClient _apiClient = ApiClient();

  /// Predict mining revenue
  Future<ApiResponse<Map<String, dynamic>>> predictRevenue({
    required String companyName,
    required String mineralType,
    required double quantityProduced,
    required double marketPrice,
    int predictionPeriod = 30,
  }) async {
    try {
      AppLogger.info('Predicting revenue for $companyName');

      final data = {
        'company_name': companyName,
        'mineral_type': mineralType,
        'quantity_produced': quantityProduced,
        'market_price': marketPrice,
        'prediction_period': predictionPeriod,
      };

      final response = await _apiClient.post(
        ApiEndpoints.predictRevenue,
        data: data,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Predict revenue response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Revenue prediction successful');

        return ApiResponse.success(
          data: responseData as Map<String, dynamic>,
          message: 'Revenue prediction successful',
        );
      } else {
        throw Exception('Failed to predict revenue');
      }
    } on DioException catch (e) {
      AppLogger.error('Error predicting revenue', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to predict revenue',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error predicting revenue', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Detect fraud in production report
  Future<ApiResponse<Map<String, dynamic>>> detectFraud({
    required String companyName,
    required String mineralType,
    required double quantityProduced,
    required double marketPrice,
    required double totalValue,
    required double expectedRoyalty,
    required double actualRoyaltyPaid,
  }) async {
    try {
      AppLogger.info('Detecting fraud for $companyName');

      final data = {
        'company_name': companyName,
        'mineral_type': mineralType,
        'quantity_produced': quantityProduced,
        'market_price': marketPrice,
        'total_value': totalValue,
        'expected_royalty': expectedRoyalty,
        'actual_royalty_paid': actualRoyaltyPaid,
      };

      final response = await _apiClient.post(
        ApiEndpoints.fraudDetection,
        data: data,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Fraud detection response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Fraud detection successful');

        return ApiResponse.success(
          data: responseData as Map<String, dynamic>,
          message: 'Fraud detection successful',
        );
      } else {
        throw Exception('Failed to detect fraud');
      }
    } on DioException catch (e) {
      AppLogger.error('Error detecting fraud', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to detect fraud',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error detecting fraud', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get historical predictions
  Future<ApiResponse<List<Map<String, dynamic>>>> getHistoricalPredictions({
    String? mineralType,
    int limit = 50,
  }) async {
    try {
      AppLogger.info('Fetching historical predictions');

      final queryParams = <String, dynamic>{
        'limit': limit,
      };

      if (mineralType != null && mineralType.isNotEmpty) {
        queryParams['mineral_type'] = mineralType;
      }

      final response = await _apiClient.get(
        ApiEndpoints.predictions,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Historical predictions response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        final predictionsList = (responseData['predictions'] as List?)
            ?.map((p) => p as Map<String, dynamic>)
            .toList() ?? [];

        AppLogger.info('Fetched ${predictionsList.length} predictions');

        return ApiResponse.success(
          data: predictionsList,
          message: 'Predictions fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch predictions');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching predictions', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch predictions',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching predictions', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get model information
  Future<ApiResponse<Map<String, dynamic>>> getModelInfo() async {
    try {
      AppLogger.info('Fetching model information');

      final response = await _apiClient.get(ApiEndpoints.modelInfo);

      if (response.statusCode == 200) {
        AppLogger.debug('Model info response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Model info fetched successfully');

        return ApiResponse.success(
          data: responseData as Map<String, dynamic>,
          message: 'Model info fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch model info');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching model info', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch model info',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching model info', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Batch revenue prediction
  Future<ApiResponse<Map<String, dynamic>>> batchPredict({
    required List<Map<String, dynamic>> scenarios,
  }) async {
    try {
      AppLogger.info('Running batch prediction for ${scenarios.length} scenarios');

      final data = {
        'scenarios': scenarios,
      };

      final response = await _apiClient.post(
        ApiEndpoints.batchPredict,
        data: data,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Batch prediction response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Batch prediction successful');

        return ApiResponse.success(
          data: responseData as Map<String, dynamic>,
          message: 'Batch prediction successful',
        );
      } else {
        throw Exception('Failed to run batch prediction');
      }
    } on DioException catch (e) {
      AppLogger.error('Error running batch prediction', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to run batch prediction',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error running batch prediction', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }
}
