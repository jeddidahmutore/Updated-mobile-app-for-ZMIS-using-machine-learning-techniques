import 'package:equatable/equatable.dart';
import 'dart:io' show HttpDate;

/// User Model
/// Represents authenticated user data
class User extends Equatable {
  final int id;
  final String username;
  final String email;
  final String role;
  final String? firstName;
  final String? lastName;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLogin;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    this.firstName,
    this.lastName,
    required this.isActive,
    required this.createdAt,
    this.lastLogin,
  });

  /// Create from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: _parseDate(json['created_at'] as String),
      lastLogin: json['last_login'] != null
          ? _parseDate(json['last_login'] as String)
          : null,
    );
  }

  /// Parse date from either ISO 8601 or RFC 2822 format
  static DateTime _parseDate(String dateStr) {
    try {
      // Try ISO 8601 format first
      return DateTime.parse(dateStr);
    } catch (e) {
      // Try RFC 2822 format (e.g., "Fri, 14 Nov 2025 14:50:53 GMT")
      try {
        return HttpDate.parse(dateStr);
      } catch (e2) {
        // If both fail, return current time as fallback
        return DateTime.now();
      }
    }
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'role': role,
      'first_name': firstName,
      'last_name': lastName,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
    };
  }

  /// Get full name
  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    } else if (firstName != null) {
      return firstName!;
    } else if (lastName != null) {
      return lastName!;
    }
    return username;
  }

  /// Check if user is admin
  bool get isAdmin => role.toLowerCase() == 'admin';

  /// Check if user is regulator
  bool get isRegulator => role.toLowerCase() == 'regulator';

  /// Check if user is analyst
  bool get isAnalyst => role.toLowerCase() == 'analyst';

  /// Check if user is inspector
  bool get isInspector => role.toLowerCase() == 'inspector';

  /// Copy with
  User copyWith({
    int? id,
    String? username,
    String? email,
    String? role,
    String? firstName,
    String? lastName,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      role: role ?? this.role,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        role,
        firstName,
        lastName,
        isActive,
        createdAt,
        lastLogin,
      ];
}

/// Login Response
/// Response from login API
class LoginResponse extends Equatable {
  final String accessToken;
  final String tokenType;
  final User user;

  const LoginResponse({
    required this.accessToken,
    required this.tokenType,
    required this.user,
  });

  /// Create from JSON
  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String? ?? 'Bearer',
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
      'user': user.toJson(),
    };
  }

  @override
  List<Object?> get props => [accessToken, tokenType, user];
}
