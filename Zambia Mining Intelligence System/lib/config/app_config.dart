/// App Configuration
/// App-wide settings and constants
class AppConfig {
  // App Information
  static const String appName = 'ZMIS';
  static const String appFullName = 'Zambia Mining Intelligence System';
  static const String version = '1.0.0';
  static const String buildNumber = '1';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Security
  static const int tokenRefreshThreshold = 300; // 5 minutes in seconds
  static const int maxLoginAttempts = 5;

  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;
  static const double cardElevation = 2.0;

  // Refresh intervals (in seconds)
  static const int dashboardRefreshInterval = 30;
  static const int dataRefreshInterval = 60;

  // Date formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDateFormat = 'MMM dd, yyyy';

  // Mining-specific
  static const double royaltyRate = 0.06; // 6%
  static const String defaultMineralUnit = 'MT'; // Metric Tons

  // Chart configuration
  static const int chartMaxDataPoints = 30;
  static const int forecastMaxMonths = 60;
}
