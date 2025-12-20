import 'package:dio/dio.dart';
import '../../models/user.dart';
import '../../models/api_response.dart';
import '../../utils/api_client.dart';
import '../../utils/logger.dart';
import '../../constants/api_endpoints.dart';
import '../storage_service.dart';

/// Authentication Service
/// Handles user registration, login, logout, and profile operations
class AuthService {
  final ApiClient _apiClient = ApiClient();

  /// Register new user
  Future<ApiResponse<LoginResponse>> register({
    required String username,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      AppLogger.info('Registering new user: $email');

      final response = await _apiClient.post(
        ApiEndpoints.register,
        data: {
          'username': username,
          'email': email,
          'password': password,
          'role': role,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data['data']);

        // Save token and user data
        await StorageService.saveToken(loginResponse.accessToken);
        await StorageService.saveUser(loginResponse.user.toJson());

        AppLogger.loginSuccess(email, loginResponse.user.role);

        return ApiResponse.success(
          data: loginResponse,
          message: response.data['message'] ?? 'Registration successful',
        );
      } else {
        throw Exception('Registration failed with status ${response.statusCode}');
      }
    } on DioException catch (e) {
      AppLogger.error('Registration failed', e);

      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Registration failed',
        errors: e.response?.data['errors'],
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.error('Unexpected registration error', e);

      return ApiResponse.error(
        message: 'An unexpected error occurred during registration',
      );
    }
  }

  /// Login user
  Future<ApiResponse<LoginResponse>> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    try {
      AppLogger.loginAttempt(usernameOrEmail);

      final response = await _apiClient.post(
        ApiEndpoints.login,
        data: {
          'username_or_email': usernameOrEmail,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data['data']);

        // Save token and user data
        await StorageService.saveToken(loginResponse.accessToken);
        await StorageService.saveUser(loginResponse.user.toJson());

        AppLogger.loginSuccess(usernameOrEmail, loginResponse.user.role);

        return ApiResponse.success(
          data: loginResponse,
          message: response.data['message'] ?? 'Login successful',
        );
      } else {
        throw Exception('Login failed with status ${response.statusCode}');
      }
    } on DioException catch (e) {
      AppLogger.loginFailure(usernameOrEmail, e.response?.data['message'] ?? 'Unknown error');

      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Invalid credentials',
        errors: e.response?.data['errors'],
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.error('Unexpected login error', e);

      return ApiResponse.error(
        message: 'An unexpected error occurred during login',
      );
    }
  }

  /// Logout user
  Future<ApiResponse<void>> logout() async {
    try {
      AppLogger.info('Logging out user...');

      // Call logout endpoint if it exists (optional - backend may not have one)
      // Note: ApiEndpoints.logout not defined yet, so skipping for now
      // try {
      //   await _apiClient.post(ApiEndpoints.logout);
      // } catch (e) {
      //   AppLogger.debug('Logout endpoint call failed (continuing with local cleanup)');
      // }

      // Clear local storage
      await StorageService.clearAll();

      AppLogger.logout('User logged out successfully');

      return ApiResponse.success(
        message: 'Logout successful',
      );
    } catch (e) {
      AppLogger.error('Logout error', e);

      // Still clear storage even if API call fails
      await StorageService.clearAll();

      return ApiResponse.error(
        message: 'Logout completed with errors',
      );
    }
  }

  /// Get current user profile
  Future<ApiResponse<User>> getProfile() async {
    try {
      AppLogger.info('Fetching user profile...');

      final response = await _apiClient.get(ApiEndpoints.profile);

      if (response.statusCode == 200) {
        final user = User.fromJson(response.data['data']);

        // Update stored user data
        await StorageService.saveUser(user.toJson());

        AppLogger.info('Profile fetched successfully');

        return ApiResponse.success(
          data: user,
          message: 'Profile retrieved successfully',
        );
      } else {
        throw Exception('Failed to fetch profile');
      }
    } on DioException catch (e) {
      AppLogger.error('Profile fetch failed', e);

      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to fetch profile',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.error('Unexpected profile fetch error', e);

      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Change password
  Future<ApiResponse<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      AppLogger.info('Changing password...');

      final response = await _apiClient.put(
        ApiEndpoints.changePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );

      if (response.statusCode == 200) {
        AppLogger.info('Password changed successfully');

        return ApiResponse.success(
          message: response.data['message'] ?? 'Password changed successfully',
        );
      } else {
        throw Exception('Password change failed');
      }
    } on DioException catch (e) {
      AppLogger.error('Password change failed', e);

      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to change password',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.error('Unexpected password change error', e);

      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final hasToken = await StorageService.hasToken();
    final hasUser = await StorageService.hasUser();
    return hasToken && hasUser;
  }

  /// Get stored user
  Future<User?> getStoredUser() async {
    try {
      final userData = await StorageService.getUser();
      if (userData != null) {
        return User.fromJson(userData);
      }
      return null;
    } catch (e) {
      AppLogger.error('Error getting stored user', e);
      return null;
    }
  }

  /// Get all users (Admin only)
  Future<ApiResponse<List<User>>> getAllUsers() async {
    try {
      AppLogger.info('Fetching all users...');

      final response = await _apiClient.get(ApiEndpoints.adminGetUsers);

      if (response.statusCode == 200) {
        final List<dynamic> usersData = response.data['data'];
        final users = usersData.map((json) => User.fromJson(json)).toList();

        AppLogger.info('Fetched ${users.length} users');

        return ApiResponse.success(
          data: users,
          message: 'Users retrieved successfully',
        );
      } else {
        throw Exception('Failed to fetch users');
      }
    } on DioException catch (e) {
      AppLogger.error('Failed to fetch users', e);

      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to fetch users',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching users', e);

      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Reset user password (Admin only)
  Future<ApiResponse<void>> adminResetPassword({
    required int userId,
    required String newPassword,
  }) async {
    try {
      AppLogger.info('Admin resetting password for user $userId...');

      final response = await _apiClient.post(
        ApiEndpoints.adminResetPassword,
        data: {
          'user_id': userId,
          'new_password': newPassword,
        },
      );

      if (response.statusCode == 200) {
        AppLogger.info('Password reset successfully for user $userId');

        return ApiResponse.success(
          message: response.data['message'] ?? 'Password reset successfully',
        );
      } else {
        throw Exception('Password reset failed');
      }
    } on DioException catch (e) {
      AppLogger.error('Password reset failed', e);

      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to reset password',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.error('Unexpected password reset error', e);

      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }
}
