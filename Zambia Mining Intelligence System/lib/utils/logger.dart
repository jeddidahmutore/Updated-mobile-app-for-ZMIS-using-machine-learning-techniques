import 'package:logger/logger.dart';

/// App Logger
/// Centralized logging utility
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0, // Number of method calls to be displayed
      errorMethodCount: 5, // Number of method calls if stacktrace is provided
      lineLength: 50, // Width of the output
      colors: true, // Colorful log messages
      printEmojis: true, // Print an emoji for each log message
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    level: Level.debug, // Set the minimum log level
  );

  /// Debug log (for development debugging)
  static void debug(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  /// Info log (general information)
  static void info(String message) {
    _logger.i(message);
  }

  /// Warning log (something unexpected but not an error)
  static void warning(String message, [dynamic error]) {
    _logger.w(message, error: error);
  }

  /// Error log (errors that need attention)
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Fatal log (critical errors)
  static void fatal(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  /// Trace log (verbose logging for troubleshooting)
  static void trace(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.t(message, error: error, stackTrace: stackTrace);
  }

  // ============ API Logging ============

  /// Log API request
  static void apiRequest(String method, String url, [dynamic data]) {
    _logger.i('API REQUEST [$method] => $url');
    if (data != null) {
      _logger.d('Request Data: $data');
    }
  }

  /// Log API response
  static void apiResponse(int statusCode, String url, [dynamic data]) {
    _logger.i('API RESPONSE [$statusCode] => $url');
    if (data != null) {
      _logger.d('Response Data: $data');
    }
  }

  /// Log API error
  static void apiError(String url, dynamic error, [StackTrace? stackTrace]) {
    _logger.e('API ERROR => $url', error: error, stackTrace: stackTrace);
  }

  // ============ Navigation Logging ============

  /// Log navigation
  static void navigation(String from, String to) {
    _logger.i('NAVIGATION: $from => $to');
  }

  // ============ Auth Logging ============

  /// Log login attempt
  static void loginAttempt(String username) {
    _logger.i('LOGIN ATTEMPT: $username');
  }

  /// Log login success
  static void loginSuccess(String username, String role) {
    _logger.i('LOGIN SUCCESS: $username (Role: $role)');
  }

  /// Log login failure
  static void loginFailure(String username, String reason) {
    _logger.w('LOGIN FAILURE: $username - $reason');
  }

  /// Log logout
  static void logout(String username) {
    _logger.i('LOGOUT: $username');
  }

  // ============ Data Logging ============

  /// Log data fetch
  static void dataFetch(String dataType, {int? count}) {
    final countStr = count != null ? ' (Count: $count)' : '';
    _logger.i('DATA FETCH: $dataType$countStr');
  }

  /// Log data create
  static void dataCreate(String dataType, {String? id}) {
    final idStr = id != null ? ' (ID: $id)' : '';
    _logger.i('DATA CREATE: $dataType$idStr');
  }

  /// Log data update
  static void dataUpdate(String dataType, {String? id}) {
    final idStr = id != null ? ' (ID: $id)' : '';
    _logger.i('DATA UPDATE: $dataType$idStr');
  }

  /// Log data delete
  static void dataDelete(String dataType, {String? id}) {
    final idStr = id != null ? ' (ID: $id)' : '';
    _logger.i('DATA DELETE: $dataType$idStr');
  }

  // ============ ML Logging ============

  /// Log ML prediction
  static void mlPrediction(String type, {String? model}) {
    final modelStr = model != null ? ' (Model: $model)' : '';
    _logger.i('ML PREDICTION: $type$modelStr');
  }

  /// Log ML prediction result
  static void mlPredictionResult(String type, dynamic result) {
    _logger.i('ML PREDICTION RESULT: $type');
    _logger.d('Result: $result');
  }

  // ============ Performance Logging ============

  /// Log performance metric
  static void performance(String operation, Duration duration) {
    _logger.i('PERFORMANCE: $operation took ${duration.inMilliseconds}ms');
  }
}
