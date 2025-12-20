import 'package:dio/dio.dart';
import '../../models/api_response.dart';
import '../../constants/api_endpoints.dart';
import '../../utils/api_client.dart';
import '../../utils/logger.dart';

/// Analytics Service
/// Handles all analytics and dashboard statistics API calls
class AnalyticsService {
  final ApiClient _apiClient = ApiClient();

  /// Get dashboard statistics
  Future<ApiResponse<Map<String, dynamic>>> getDashboardStats() async {
    try {
      AppLogger.info('Fetching dashboard statistics');

      final response = await _apiClient.get(ApiEndpoints.dashboardStats);

      if (response.statusCode == 200) {
        AppLogger.debug('Dashboard stats response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Dashboard statistics fetched successfully');

        return ApiResponse.success(
          data: responseData as Map<String, dynamic>,
          message: 'Dashboard statistics fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch dashboard statistics');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching dashboard statistics', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch dashboard statistics',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching dashboard statistics', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get mineral breakdown
  Future<ApiResponse<List<Map<String, dynamic>>>> getMineralBreakdown() async {
    try {
      AppLogger.info('Fetching mineral breakdown');

      final response = await _apiClient.get(ApiEndpoints.mineralBreakdown);

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        final breakdown = (responseData['breakdown'] as List?)
            ?.map((item) => item as Map<String, dynamic>)
            .toList() ?? [];

        AppLogger.info('Mineral breakdown fetched successfully');

        return ApiResponse.success(
          data: breakdown,
          message: 'Mineral breakdown fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch mineral breakdown');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching mineral breakdown', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch mineral breakdown',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching mineral breakdown', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get monthly trends
  Future<ApiResponse<List<Map<String, dynamic>>>> getMonthlyTrends({
    int months = 6,
  }) async {
    try {
      AppLogger.info('Fetching monthly trends');

      final response = await _apiClient.get(
        ApiEndpoints.monthlyTrends,
        queryParameters: {'months': months},
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        final trends = (responseData['trends'] as List?)
            ?.map((item) => item as Map<String, dynamic>)
            .toList() ?? [];

        AppLogger.info('Monthly trends fetched successfully');

        return ApiResponse.success(
          data: trends,
          message: 'Monthly trends fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch monthly trends');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching monthly trends', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch monthly trends',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching monthly trends', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get company rankings
  Future<ApiResponse<List<Map<String, dynamic>>>> getCompanyRankings({
    int limit = 10,
  }) async {
    try {
      AppLogger.info('Fetching company rankings');

      final response = await _apiClient.get(
        ApiEndpoints.companyRankings,
        queryParameters: {'limit': limit},
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        final rankings = (responseData['rankings'] as List?)
            ?.map((item) => item as Map<String, dynamic>)
            .toList() ?? [];

        AppLogger.info('Company rankings fetched successfully');

        return ApiResponse.success(
          data: rankings,
          message: 'Company rankings fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch company rankings');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching company rankings', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch company rankings',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching company rankings', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get compliance overview
  Future<ApiResponse<Map<String, dynamic>>> getComplianceOverview() async {
    try {
      AppLogger.info('Fetching compliance overview');

      final response = await _apiClient.get(ApiEndpoints.complianceOverview);

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Compliance overview fetched successfully');

        return ApiResponse.success(
          data: responseData as Map<String, dynamic>,
          message: 'Compliance overview fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch compliance overview');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching compliance overview', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch compliance overview',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching compliance overview', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get royalties analytics data
  Future<ApiResponse<Map<String, dynamic>>> getRoyalties({
    required String period,
    required String year,
  }) async {
    try {
      AppLogger.info('Fetching royalties data for period: $period, year: $year');

      final response = await _apiClient.get(
        ApiEndpoints.royalties,
        queryParameters: {
          'period': period,
          'year': year,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Royalties data fetched successfully');

        return ApiResponse.success(
          data: responseData['data'] as Map<String, dynamic>,
          message: 'Royalties data fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch royalties data');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching royalties data', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch royalties data',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching royalties data', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get revenue analytics data
  Future<ApiResponse<Map<String, dynamic>>> getRevenue({
    required String period,
    required String year,
  }) async {
    try {
      AppLogger.info('Fetching revenue data for period: $period, year: $year');

      final response = await _apiClient.get(
        ApiEndpoints.revenue,
        queryParameters: {
          'period': period,
          'year': year,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Revenue data fetched successfully');

        return ApiResponse.success(
          data: responseData['data'] as Map<String, dynamic>,
          message: 'Revenue data fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch revenue data');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching revenue data', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch revenue data',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching revenue data', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get fraud statistics
  Future<ApiResponse<Map<String, dynamic>>> getFraudStats({
    required String period,
    required String year,
  }) async {
    try {
      AppLogger.info('Fetching fraud stats for period: $period, year: $year');

      final response = await _apiClient.get(
        ApiEndpoints.fraudStats,
        queryParameters: {
          'period': period,
          'year': year,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        AppLogger.info('Fraud stats fetched successfully');

        return ApiResponse.success(
          data: responseData['data'] as Map<String, dynamic>,
          message: 'Fraud stats fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch fraud stats');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching fraud stats', e);
      return ApiResponse.error(
        message: e.response?.data['error'] ?? 'Failed to fetch fraud stats',
        errors: e.response?.data,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching fraud stats', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }
}
