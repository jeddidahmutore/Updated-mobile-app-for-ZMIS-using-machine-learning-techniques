import 'package:dio/dio.dart';
import '../../models/production_report.dart';
import '../../models/api_response.dart';
import '../../models/pagination.dart';
import '../../constants/api_endpoints.dart';
import '../../utils/api_client.dart';
import '../../utils/logger.dart';

/// Report Service
/// Handles all production report-related API calls
class ReportService {
  final ApiClient _apiClient = ApiClient();

  /// Get paginated list of production reports
  Future<ApiResponse<PaginatedData<ProductionReport>>> getReports({
    int page = 1,
    int perPage = 20,
    String? search,
    String? status,
    int? companyId,
    String? mineralType,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      AppLogger.info('Fetching reports: page=$page, perPage=$perPage');

      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      if (companyId != null) {
        queryParams['company_id'] = companyId;
      }

      if (mineralType != null && mineralType.isNotEmpty) {
        queryParams['mineral_type'] = mineralType;
      }

      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }

      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String();
      }

      final response = await _apiClient.get(
        ApiEndpoints.productionReports,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Reports response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        // Handle different response formats
        final data = responseData['data'] ?? responseData;

        // Extract items - check multiple possible keys
        final List<dynamic> itemsList;
        if (data is List) {
          itemsList = data;
        } else if (data is Map) {
          // Try different possible keys
          if (data.containsKey('reports')) {
            itemsList = data['reports'] as List;
          } else if (data.containsKey('production_reports')) {
            itemsList = data['production_reports'] as List;
          } else if (data.containsKey('items')) {
            itemsList = data['items'] as List;
          } else if (data.containsKey('data') && data['data'] is List) {
            itemsList = data['data'] as List;
          } else {
            // Return empty list if no items found
            itemsList = [];
          }
        } else {
          // Return empty list if data format is unexpected
          itemsList = [];
        }

        final reports = itemsList
            .map((json) =>
                ProductionReport.fromJson(json as Map<String, dynamic>))
            .toList();

        // Extract pagination metadata
        final total = (data is Map ? data['total'] : itemsList.length) as int? ??
            itemsList.length;
        final currentPage =
            (data is Map ? (data['page'] ?? data['current_page']) : page)
                as int? ??
                page;
        final itemsPerPage = (data is Map
                ? (data['per_page'] ?? data['items_per_page'])
                : perPage) as int? ??
            perPage;
        final pages = (data is Map
                ? (data['total_pages'] ?? data['pages'])
                : 1) as int? ??
            ((total / itemsPerPage).ceil());

        final paginatedData = PaginatedData<ProductionReport>(
          items: reports,
          total: total,
          page: currentPage,
          perPage: itemsPerPage,
          totalPages: pages,
        );

        AppLogger.info('Fetched ${reports.length} reports');

        return ApiResponse.success(
          data: paginatedData,
          message: responseData['message'] ?? 'Reports fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch reports');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching reports', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to fetch reports',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching reports', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get report by ID
  Future<ApiResponse<ProductionReport>> getReportById(int id) async {
    try {
      AppLogger.info('Fetching report with ID: $id');

      final response = await _apiClient.get(ApiEndpoints.reportById(id));

      if (response.statusCode == 200) {
        AppLogger.debug('Get report response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        // Extract report data - handle different response formats
        final reportData = responseData['data'] ??
            responseData['report'] ??
            responseData['production_report'] ??
            responseData;

        if (reportData == null) {
          throw Exception('Report data not found in response');
        }

        final report =
            ProductionReport.fromJson(reportData as Map<String, dynamic>);

        AppLogger.info('Fetched report for company: ${report.companyName}');

        return ApiResponse.success(
          data: report,
          message: responseData['message'] ?? 'Report fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch report');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching report', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to fetch report',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching report', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Create new production report
  Future<ApiResponse<ProductionReport>> createReport({
    required int companyId,
    required String mineralType,
    required double quantityProduced,
    required String quantityUnit,
    required double marketPrice,
    required String currency,
    required DateTime reportDate,
    String? notes,
  }) async {
    try {
      AppLogger.info('Creating production report for company: $companyId');

      // Calculate total value and royalty (6% standard rate)
      final totalValue = quantityProduced * marketPrice;
      final royaltyRate = 0.06; // 6%
      final royaltyDue = totalValue * royaltyRate;

      final data = {
        'company_id': companyId,
        'mineral_type': mineralType,
        'quantity_produced': quantityProduced,
        'unit': quantityUnit, // Backend expects 'unit' not 'quantity_unit'
        'market_price': marketPrice,
        'report_date': reportDate.toIso8601String().split('T')[0], // Backend expects date only
        if (notes != null) 'notes': notes,
      };

      final response = await _apiClient.post(
        ApiEndpoints.productionReports,
        data: data,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        AppLogger.debug('Create report response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        // Backend returns: {message, report_id, total_value, royalty_due}
        // We need to construct a minimal report object
        final reportId = responseData['report_id'] as int?;
        final returnedTotalValue = responseData['total_value'] as num?;
        final returnedRoyaltyDue = responseData['royalty_due'] as num?;

        // Create a partial report with available data
        final report = ProductionReport(
          id: reportId ?? 0,
          companyId: companyId,
          companyName: 'Company $companyId', // Will be populated on list refresh
          mineralType: mineralType,
          quantityProduced: quantityProduced,
          quantityUnit: quantityUnit,
          marketPrice: marketPrice,
          currency: currency,
          totalValue: returnedTotalValue?.toDouble() ?? totalValue,
          royaltyRate: royaltyRate,
          royaltyDue: returnedRoyaltyDue?.toDouble() ?? royaltyDue,
          reportDate: reportDate,
          status: 'pending', // New reports start as pending
          createdAt: DateTime.now(),
        );

        AppLogger.info('Report created with ID: $reportId');

        return ApiResponse.success(
          data: report,
          message: responseData['message'] ?? 'Report created successfully',
        );
      } else {
        throw Exception('Failed to create report');
      }
    } on DioException catch (e) {
      AppLogger.error('Error creating report', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to create report',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error creating report', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Update report status (for approvals/rejections)
  Future<ApiResponse<ProductionReport>> updateReportStatus({
    required int id,
    required String status,
  }) async {
    try {
      AppLogger.info('Updating report status: $id -> $status');

      final data = {
        'status': status,
      };

      final response = await _apiClient.put(
        ApiEndpoints.reportById(id),
        data: data,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Update report status response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        // Extract report data - handle different response formats
        final reportData = responseData['data'] ??
            responseData['report'] ??
            responseData['production_report'] ??
            responseData;

        if (reportData == null) {
          throw Exception('Report data not found in response');
        }

        final report =
            ProductionReport.fromJson(reportData as Map<String, dynamic>);

        AppLogger.info('Report status updated: ${report.status}');

        return ApiResponse.success(
          data: report,
          message: responseData['message'] ?? 'Report status updated successfully',
        );
      } else {
        throw Exception('Failed to update report status');
      }
    } on DioException catch (e) {
      AppLogger.error('Error updating report status', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to update report status',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error updating report status', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Delete report
  Future<ApiResponse<void>> deleteReport(int id) async {
    try {
      AppLogger.info('Deleting report with ID: $id');

      final response = await _apiClient.delete(ApiEndpoints.reportById(id));

      if (response.statusCode == 200 || response.statusCode == 204) {
        AppLogger.info('Report deleted');

        return ApiResponse.success(
          message: response.data?['message'] ?? 'Report deleted successfully',
        );
      } else {
        throw Exception('Failed to delete report');
      }
    } on DioException catch (e) {
      AppLogger.error('Error deleting report', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to delete report',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error deleting report', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Bulk upload production reports from CSV
  Future<ApiResponse<Map<String, dynamic>>> bulkUploadReports({
    required String csvData,
  }) async {
    try {
      AppLogger.info('Bulk uploading production reports from CSV');

      final response = await _apiClient.post(
        ApiEndpoints.bulkUploadReports,
        data: {
          'csv_data': csvData,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        AppLogger.debug('Bulk upload response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        final successCount = responseData['success_count'] as int? ?? 0;
        final errorCount = responseData['error_count'] as int? ?? 0;
        final errors = responseData['errors'] as List<dynamic>?;

        AppLogger.info(
            'Bulk upload completed: $successCount succeeded, $errorCount failed');

        return ApiResponse.success(
          data: {
            'success_count': successCount,
            'error_count': errorCount,
            'errors': errors,
          },
          message: responseData['message'] ??
              'Bulk upload completed: $successCount succeeded, $errorCount failed',
        );
      } else {
        throw Exception('Failed to bulk upload reports');
      }
    } on DioException catch (e) {
      AppLogger.error('Error bulk uploading reports', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to bulk upload reports',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error bulk uploading reports', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }
}
