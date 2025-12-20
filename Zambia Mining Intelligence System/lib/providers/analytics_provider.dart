import 'package:flutter/foundation.dart';
import '../services/api/analytics_service.dart';
import '../utils/logger.dart';

/// Analytics Provider
/// Manages analytics and dashboard statistics state
class AnalyticsProvider with ChangeNotifier {
  final AnalyticsService _analyticsService = AnalyticsService();

  // State
  Map<String, dynamic>? _dashboardStats;
  List<Map<String, dynamic>> _mineralBreakdown = [];
  List<Map<String, dynamic>> _monthlyTrends = [];
  List<Map<String, dynamic>> _companyRankings = [];
  Map<String, dynamic>? _complianceOverview;
  Map<String, dynamic>? _royaltiesData;
  Map<String, dynamic>? _revenueData;
  Map<String, dynamic>? _fraudData;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Map<String, dynamic>? get dashboardStats => _dashboardStats;
  List<Map<String, dynamic>> get mineralBreakdown => _mineralBreakdown;
  List<Map<String, dynamic>> get monthlyTrends => _monthlyTrends;
  List<Map<String, dynamic>> get companyRankings => _companyRankings;
  Map<String, dynamic>? get complianceOverview => _complianceOverview;
  Map<String, dynamic>? get royaltiesData => _royaltiesData;
  Map<String, dynamic>? get revenueData => _revenueData;
  Map<String, dynamic>? get fraudData => _fraudData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Convenience getters for dashboard stats
  int get totalCompanies => _dashboardStats?['stats']?['total_companies'] ?? 0;
  int get activeCompanies => _dashboardStats?['stats']?['active_companies'] ?? 0;
  int get totalReports => _dashboardStats?['stats']?['total_reports'] ?? 0;
  int get pendingReports => _dashboardStats?['stats']?['pending_reports'] ?? 0;
  int get approvedReports => _dashboardStats?['stats']?['approved_reports'] ?? 0;
  double get totalRevenue => (_dashboardStats?['stats']?['total_revenue'] ?? 0).toDouble();
  double get totalRoyaltiesDue => (_dashboardStats?['stats']?['total_royalties_due'] ?? 0).toDouble();
  double get totalRoyaltiesPaid => (_dashboardStats?['stats']?['total_royalties_paid'] ?? 0).toDouble();
  int get totalUsers => _dashboardStats?['stats']?['total_users'] ?? 0;
  int get mlPredictions => _dashboardStats?['stats']?['ml_predictions'] ?? 0;
  int get reportsThisMonth => _dashboardStats?['stats']?['reports_this_month'] ?? 0;
  double get revenueThisMonth => (_dashboardStats?['stats']?['revenue_this_month'] ?? 0).toDouble();

  /// Fetch all dashboard data
  Future<void> fetchAllDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Fetch all data in parallel
      await Future.wait([
        fetchDashboardStats(),
        fetchMineralBreakdown(),
        fetchCompanyRankings(),
      ]);

      AppLogger.info('All dashboard data fetched successfully');
    } catch (e) {
      _errorMessage = 'Failed to fetch dashboard data';
      AppLogger.error('Exception fetching dashboard data', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch dashboard statistics
  Future<void> fetchDashboardStats() async {
    try {
      final response = await _analyticsService.getDashboardStats();

      if (response.success && response.data != null) {
        _dashboardStats = response.data;
        AppLogger.info('Dashboard stats fetched successfully');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching dashboard stats: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch dashboard stats';
      AppLogger.error('Exception fetching dashboard stats', e);
    }
    notifyListeners();
  }

  /// Fetch mineral breakdown
  Future<void> fetchMineralBreakdown() async {
    try {
      final response = await _analyticsService.getMineralBreakdown();

      if (response.success && response.data != null) {
        _mineralBreakdown = response.data ?? [];
        AppLogger.info('Mineral breakdown fetched: ${_mineralBreakdown.length} items');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching mineral breakdown: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch mineral breakdown';
      AppLogger.error('Exception fetching mineral breakdown', e);
    }
    notifyListeners();
  }

  /// Fetch monthly trends
  Future<void> fetchMonthlyTrends({int months = 6}) async {
    try {
      final response = await _analyticsService.getMonthlyTrends(months: months);

      if (response.success && response.data != null) {
        _monthlyTrends = response.data ?? [];
        AppLogger.info('Monthly trends fetched: ${_monthlyTrends.length} months');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching monthly trends: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch monthly trends';
      AppLogger.error('Exception fetching monthly trends', e);
    }
    notifyListeners();
  }

  /// Fetch company rankings
  Future<void> fetchCompanyRankings({int limit = 10}) async {
    try {
      final response = await _analyticsService.getCompanyRankings(limit: limit);

      if (response.success && response.data != null) {
        _companyRankings = response.data ?? [];
        AppLogger.info('Company rankings fetched: ${_companyRankings.length} companies');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching company rankings: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch company rankings';
      AppLogger.error('Exception fetching company rankings', e);
    }
    notifyListeners();
  }

  /// Fetch compliance overview
  Future<void> fetchComplianceOverview() async {
    try {
      final response = await _analyticsService.getComplianceOverview();

      if (response.success && response.data != null) {
        _complianceOverview = response.data;
        AppLogger.info('Compliance overview fetched successfully');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching compliance overview: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch compliance overview';
      AppLogger.error('Exception fetching compliance overview', e);
    }
    notifyListeners();
  }

  /// Fetch royalties data from backend
  Future<void> fetchRoyaltiesData(String period, String year) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _analyticsService.getRoyalties(period: period, year: year);

      if (response.success && response.data != null) {
        _royaltiesData = response.data;
        AppLogger.info('Royalties data fetched successfully');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching royalties data: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch royalties data';
      AppLogger.error('Exception fetching royalties data', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch revenue data from backend
  Future<void> fetchRevenueData(String period, String year) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _analyticsService.getRevenue(period: period, year: year);

      if (response.success && response.data != null) {
        _revenueData = response.data;
        AppLogger.info('Revenue data fetched successfully');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching revenue data: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch revenue data';
      AppLogger.error('Exception fetching revenue data', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch fraud statistics from backend
  Future<void> fetchFraudData(String period, String year) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _analyticsService.getFraudStats(period: period, year: year);

      if (response.success && response.data != null) {
        _fraudData = response.data;
        AppLogger.info('Fraud data fetched successfully');
      } else {
        _errorMessage = response.message;
        AppLogger.error('Error fetching fraud data: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch fraud data';
      AppLogger.error('Exception fetching fraud data', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch all analytics data at once
  Future<void> fetchAllAnalyticsData(String period, String year) async {
    await Future.wait([
      fetchRoyaltiesData(period, year),
      fetchRevenueData(period, year),
      fetchFraudData(period, year),
    ]);
  }

  /// Clear all data
  void clearData() {
    _dashboardStats = null;
    _mineralBreakdown = [];
    _monthlyTrends = [];
    _companyRankings = [];
    _complianceOverview = null;
    _royaltiesData = null;
    _revenueData = null;
    _fraudData = null;
    _errorMessage = null;
    notifyListeners();
  }
}
