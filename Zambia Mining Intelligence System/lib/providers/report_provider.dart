import 'package:flutter/foundation.dart';
import '../models/production_report.dart';
import '../models/api_response.dart';
import '../services/api/report_service.dart';
import '../utils/logger.dart';

/// Report Provider
/// Manages production reports state and API interactions
class ReportProvider with ChangeNotifier {
  final ReportService _reportService = ReportService();

  // State
  List<ProductionReport> _reports = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  // Pagination
  int _currentPage = 1;
  int _totalPages = 1;
  int _perPage = 20;
  bool _hasMore = true;

  // Filters
  String? _searchQuery;
  String? _statusFilter;
  int? _companyIdFilter;
  String? _mineralTypeFilter;
  DateTime? _startDateFilter;
  DateTime? _endDateFilter;

  // Getters
  List<ProductionReport> get reports => _reports;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  String? get searchQuery => _searchQuery;
  String? get statusFilter => _statusFilter;
  int? get companyIdFilter => _companyIdFilter;
  String? get mineralTypeFilter => _mineralTypeFilter;
  DateTime? get startDateFilter => _startDateFilter;
  DateTime? get endDateFilter => _endDateFilter;

  /// Fetch reports with current filters
  Future<void> fetchReports() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _currentPage = 1;
    notifyListeners();

    try {
      final response = await _reportService.getReports(
        page: _currentPage,
        perPage: _perPage,
        search: _searchQuery,
        status: _statusFilter,
        companyId: _companyIdFilter,
        mineralType: _mineralTypeFilter,
        startDate: _startDateFilter,
        endDate: _endDateFilter,
      );

      if (response.success && response.data != null) {
        _reports = response.data!.items;
        _currentPage = response.data!.page;
        _totalPages = response.data!.totalPages;
        _hasMore = _currentPage < _totalPages;
        AppLogger.info('Fetched ${_reports.length} reports');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching reports: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch reports';
      AppLogger.error('Exception fetching reports', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load more reports (pagination)
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final response = await _reportService.getReports(
        page: nextPage,
        perPage: _perPage,
        search: _searchQuery,
        status: _statusFilter,
        companyId: _companyIdFilter,
        mineralType: _mineralTypeFilter,
        startDate: _startDateFilter,
        endDate: _endDateFilter,
      );

      if (response.success && response.data != null) {
        _reports.addAll(response.data!.items);
        _currentPage = response.data!.page;
        _totalPages = response.data!.totalPages;
        _hasMore = _currentPage < _totalPages;
        AppLogger.info('Loaded ${response.data!.items.length} more reports');
      } else {
        AppLogger.error('Error loading more reports: ${response.message}');
      }
    } catch (e) {
      AppLogger.error('Exception loading more reports', e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Refresh reports (pull-to-refresh)
  Future<void> refreshReports() async {
    _currentPage = 1;
    _hasMore = true;
    await fetchReports();
  }

  /// Search reports
  Future<void> searchReports(String query) async {
    _searchQuery = query.isEmpty ? null : query;
    await fetchReports();
  }

  /// Filter by status
  Future<void> filterByStatus(String? status) async {
    _statusFilter = status;
    await fetchReports();
  }

  /// Filter by company
  Future<void> filterByCompany(int? companyId) async {
    _companyIdFilter = companyId;
    await fetchReports();
  }

  /// Filter by mineral type
  Future<void> filterByMineralType(String? mineralType) async {
    _mineralTypeFilter = mineralType;
    await fetchReports();
  }

  /// Filter by date range
  Future<void> filterByDateRange(DateTime? startDate, DateTime? endDate) async {
    _startDateFilter = startDate;
    _endDateFilter = endDate;
    await fetchReports();
  }

  /// Clear all filters
  Future<void> clearFilters() async {
    _searchQuery = null;
    _statusFilter = null;
    _companyIdFilter = null;
    _mineralTypeFilter = null;
    _startDateFilter = null;
    _endDateFilter = null;
    await fetchReports();
  }

  /// Create new report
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
      final response = await _reportService.createReport(
        companyId: companyId,
        mineralType: mineralType,
        quantityProduced: quantityProduced,
        quantityUnit: quantityUnit,
        marketPrice: marketPrice,
        currency: currency,
        reportDate: reportDate,
        notes: notes,
      );

      if (response.success) {
        AppLogger.info('Report created successfully');
        // Refresh the list to include the new report
        await fetchReports();
      }

      return response;
    } catch (e) {
      AppLogger.error('Exception creating report', e);
      return ApiResponse.error(message: 'Failed to create report');
    }
  }

  /// Update report status (approve/reject)
  Future<ApiResponse<ProductionReport>> updateReportStatus({
    required int id,
    required String status,
  }) async {
    try {
      final response = await _reportService.updateReportStatus(
        id: id,
        status: status,
      );

      if (response.success) {
        AppLogger.info('Report status updated successfully');
        // Update the report in the list
        final index = _reports.indexWhere((r) => r.id == id);
        if (index != -1 && response.data != null) {
          _reports[index] = response.data!;
          notifyListeners();
        }
      }

      return response;
    } catch (e) {
      AppLogger.error('Exception updating report status', e);
      return ApiResponse.error(message: 'Failed to update report status');
    }
  }

  /// Delete report
  Future<ApiResponse<void>> deleteReport(int id) async {
    try {
      final response = await _reportService.deleteReport(id);

      if (response.success) {
        AppLogger.info('Report deleted successfully');
        // Remove from list
        _reports.removeWhere((r) => r.id == id);
        notifyListeners();
      }

      return response;
    } catch (e) {
      AppLogger.error('Exception deleting report', e);
      return ApiResponse.error(message: 'Failed to delete report');
    }
  }

  /// Get report by ID
  Future<ApiResponse<ProductionReport>> getReportById(int id) async {
    try {
      return await _reportService.getReportById(id);
    } catch (e) {
      AppLogger.error('Exception getting report by ID', e);
      return ApiResponse.error(message: 'Failed to get report');
    }
  }
}
