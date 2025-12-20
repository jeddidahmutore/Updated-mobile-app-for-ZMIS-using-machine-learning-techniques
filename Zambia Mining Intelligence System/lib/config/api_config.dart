/// API Configuration
/// Centralize all API-related configuration here
class ApiConfig {
  // Backend base URL
  // Change this to your backend server URL
  // For Android emulator: http://10.0.2.2:5000
  // For iOS simulator: http://localhost:5000
  // For physical device: http://YOUR_IP_ADDRESS:5000 (use 172.20.10.3:5000)
  // For web: http://localhost:5000

  // IMPORTANT: Update this based on where you're testing:
  // Using ngrok URL for public access
  static const String baseUrl = 'https://nonrealistic-felicia-ethnohistorical.ngrok-free.dev';

  // API version prefix
  static const String apiPrefix = '/api';

  // Timeout configurations (in milliseconds)
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  static const int sendTimeout = 30000; // 30 seconds

  // Environment
  static const bool isProduction = false;

  // Enable logging
  static const bool enableLogging = true;

  // Full API base URL
  static String get fullBaseUrl => '$baseUrl$apiPrefix';
}
