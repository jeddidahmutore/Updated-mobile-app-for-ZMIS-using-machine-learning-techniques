import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger.dart';

/// Storage Service
/// Secure token storage and user data persistence
class StorageService {
  // Secure storage for sensitive data (JWT tokens)
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // Storage keys
  static const String _tokenKey = 'jwt_token';
  static const String _userKey = 'user_data';
  static const String _themeKey = 'theme_mode';
  static const String _apiUrlKey = 'api_url';

  // ============ Token Management (Secure Storage) ============

  /// Save JWT token securely
  static Future<void> saveToken(String token) async {
    try {
      await _secureStorage.write(key: _tokenKey, value: token);
      AppLogger.debug('Token saved successfully');
    } catch (e) {
      AppLogger.error('Error saving token', e);
      rethrow;
    }
  }

  /// Get JWT token
  static Future<String?> getToken() async {
    try {
      final token = await _secureStorage.read(key: _tokenKey);
      return token;
    } catch (e) {
      AppLogger.error('Error reading token', e);
      return null;
    }
  }

  /// Clear JWT token
  static Future<void> clearToken() async {
    try {
      await _secureStorage.delete(key: _tokenKey);
      AppLogger.debug('Token cleared');
    } catch (e) {
      AppLogger.error('Error clearing token', e);
    }
  }

  /// Check if token exists
  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ============ User Data Management (Shared Preferences) ============

  /// Save user data
  static Future<void> saveUser(Map<String, dynamic> user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user));
      AppLogger.debug('User data saved');
    } catch (e) {
      AppLogger.error('Error saving user data', e);
      rethrow;
    }
  }

  /// Get user data
  static Future<Map<String, dynamic>?> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString(_userKey);
      if (userData != null) {
        return jsonDecode(userData) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      AppLogger.error('Error reading user data', e);
      return null;
    }
  }

  /// Clear user data
  static Future<void> clearUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      AppLogger.debug('User data cleared');
    } catch (e) {
      AppLogger.error('Error clearing user data', e);
    }
  }

  /// Check if user data exists
  static Future<bool> hasUser() async {
    final user = await getUser();
    return user != null;
  }

  // ============ Settings Management ============

  /// Save theme mode
  static Future<void> saveThemeMode(String themeMode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, themeMode);
      AppLogger.debug('Theme mode saved: $themeMode');
    } catch (e) {
      AppLogger.error('Error saving theme mode', e);
    }
  }

  /// Get theme mode
  static Future<String?> getThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_themeKey);
    } catch (e) {
      AppLogger.error('Error reading theme mode', e);
      return null;
    }
  }

  /// Save API URL (for testing on different devices)
  static Future<void> saveApiUrl(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_apiUrlKey, url);
      AppLogger.debug('API URL saved: $url');
    } catch (e) {
      AppLogger.error('Error saving API URL', e);
    }
  }

  /// Get API URL
  static Future<String?> getApiUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_apiUrlKey);
    } catch (e) {
      AppLogger.error('Error reading API URL', e);
      return null;
    }
  }

  // ============ Clear All Data ============

  /// Clear all stored data (logout)
  static Future<void> clearAll() async {
    await clearToken();
    await clearUser();
    AppLogger.info('All storage cleared');
  }

  // ============ Generic Key-Value Storage ============

  /// Save string value
  static Future<void> saveString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (e) {
      AppLogger.error('Error saving string for key: $key', e);
    }
  }

  /// Get string value
  static Future<String?> getString(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (e) {
      AppLogger.error('Error reading string for key: $key', e);
      return null;
    }
  }

  /// Save bool value
  static Future<void> saveBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      AppLogger.error('Error saving bool for key: $key', e);
    }
  }

  /// Get bool value
  static Future<bool?> getBool(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(key);
    } catch (e) {
      AppLogger.error('Error reading bool for key: $key', e);
      return null;
    }
  }

  /// Save int value
  static Future<void> saveInt(String key, int value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(key, value);
    } catch (e) {
      AppLogger.error('Error saving int for key: $key', e);
    }
  }

  /// Get int value
  static Future<int?> getInt(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(key);
    } catch (e) {
      AppLogger.error('Error reading int for key: $key', e);
      return null;
    }
  }

  /// Remove specific key
  static Future<void> remove(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (e) {
      AppLogger.error('Error removing key: $key', e);
    }
  }
}
