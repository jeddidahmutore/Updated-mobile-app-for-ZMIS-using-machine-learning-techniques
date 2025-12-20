import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api/auth_service.dart';
import '../utils/logger.dart';

/// Authentication State
enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Authentication Provider
/// Manages authentication state and user data
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthState _state = AuthState.initial;
  User? _user;
  String? _errorMessage;

  // Getters
  AuthState get state => _state;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;
  bool get hasError => _state == AuthState.error;

  /// Initialize auth state (check if user is already logged in)
  Future<void> initialize() async {
    try {
      AppLogger.info('Initializing auth provider...');

      _setState(AuthState.loading);

      final isAuthenticated = await _authService.isAuthenticated();

      if (isAuthenticated) {
        final storedUser = await _authService.getStoredUser();

        if (storedUser != null) {
          _user = storedUser;
          _setState(AuthState.authenticated);
          AppLogger.info('User auto-logged in: ${_user!.email}');
        } else {
          _setState(AuthState.unauthenticated);
        }
      } else {
        _setState(AuthState.unauthenticated);
      }
    } catch (e) {
      AppLogger.error('Auth initialization error', e);
      _setState(AuthState.unauthenticated);
    }
  }

  /// Register new user
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      _setState(AuthState.loading);
      _errorMessage = null;

      final response = await _authService.register(
        username: username,
        email: email,
        password: password,
        role: role,
      );

      if (response.success && response.data != null) {
        _user = response.data!.user;
        _setState(AuthState.authenticated);
        AppLogger.info('User registered successfully: ${_user!.email}');
        return true;
      } else {
        _errorMessage = response.message ?? 'Registration failed';
        _setState(AuthState.error);
        return false;
      }
    } catch (e) {
      AppLogger.error('Registration error in provider', e);
      _errorMessage = 'An unexpected error occurred';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Login user
  Future<bool> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    try {
      _setState(AuthState.loading);
      _errorMessage = null;

      final response = await _authService.login(
        usernameOrEmail: usernameOrEmail,
        password: password,
      );

      if (response.success && response.data != null) {
        _user = response.data!.user;
        _setState(AuthState.authenticated);
        AppLogger.info('User logged in successfully: ${_user!.email}');
        return true;
      } else {
        _errorMessage = response.message ?? 'Login failed';
        _setState(AuthState.error);
        return false;
      }
    } catch (e) {
      AppLogger.error('Login error in provider', e);
      _errorMessage = 'An unexpected error occurred';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      _setState(AuthState.loading);

      await _authService.logout();

      _user = null;
      _errorMessage = null;
      _setState(AuthState.unauthenticated);

      AppLogger.info('User logged out from provider');
    } catch (e) {
      AppLogger.error('Logout error in provider', e);
      // Even if logout fails, clear the local state
      _user = null;
      _setState(AuthState.unauthenticated);
    }
  }

  /// Refresh user profile
  Future<void> refreshProfile() async {
    try {
      final response = await _authService.getProfile();

      if (response.success && response.data != null) {
        _user = response.data;
        notifyListeners();
        AppLogger.info('Profile refreshed successfully');
      }
    } catch (e) {
      AppLogger.error('Profile refresh error', e);
    }
  }

  /// Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      _setState(AuthState.loading);
      _errorMessage = null;

      final response = await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (response.success) {
        _setState(AuthState.authenticated);
        return true;
      } else {
        _errorMessage = response.message ?? 'Password change failed';
        _setState(AuthState.error);
        return false;
      }
    } catch (e) {
      AppLogger.error('Password change error in provider', e);
      _errorMessage = 'An unexpected error occurred';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    if (_state == AuthState.error) {
      _setState(_user != null ? AuthState.authenticated : AuthState.unauthenticated);
    }
  }

  /// Set state and notify listeners
  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }
}
