/// API Endpoints
/// All backend API endpoints in one place
class ApiEndpoints {
  // Base
  static const String base = '/api';

  // ============ Authentication Endpoints ============
  static const String register = '$base/auth/register';
  static const String login = '$base/auth/login';
  static const String profile = '$base/auth/profile';
  static const String changePassword = '$base/auth/change-password';
  static const String adminResetPassword = '$base/auth/admin/reset-user-password';
  static const String adminGetUsers = '$base/auth/admin/users';

  // ============ Mining Companies Endpoints ============
  static const String companies = '$base/mining/companies';

  // Get company by ID
  static String companyById(int id) => '$companies/$id';

  // ============ Production Reports Endpoints ============
  static const String productionReports = '$base/mining/production-reports';
  static const String bulkUploadReports = '$productionReports/bulk-upload';

  // Get report by ID
  static String reportById(int id) => '$productionReports/$id';

  // ============ ML Prediction Endpoints ============
  static const String predictRevenue = '$base/ml/predict-revenue';
  static const String fraudDetection = '$base/ml/fraud-detection';
  static const String predictions = '$base/ml/predictions';
  static const String modelInfo = '$base/ml/model-info';
  static const String batchPredict = '$base/ml/batch-predict';

  // ============ Economic Forecasting Endpoints ============
  static const String miningRevenueForecast = '$base/forecast/mining-revenue';
  static const String priceImpact = '$base/forecast/price-impact';
  static const String multiScenario = '$base/forecast/multi-scenario';
  static const String economicIndicators = '$base/forecast/economic-indicators';
  static const String copperSensitivity = '$base/forecast/copper-sensitivity';

  // ============ Analytics Endpoints ============
  static const String dashboardStats = '$base/analytics/dashboard-stats';
  static const String mineralBreakdown = '$base/analytics/mineral-breakdown';
  static const String monthlyTrends = '$base/analytics/monthly-trends';
  static const String companyRankings = '$base/analytics/company-rankings';
  static const String complianceOverview = '$base/analytics/compliance-overview';
  static const String royalties = '$base/analytics/royalties';
  static const String revenue = '$base/analytics/revenue';
  static const String fraudStats = '$base/analytics/fraud-stats';

  // ============ Health Check ============
  static const String health = '/health';
}

