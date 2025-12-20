/// User Roles
/// Constants for user role management matching backend
class UserRoles {
  // Role constants
  static const String admin = 'admin';
  static const String regulator = 'regulator';
  static const String analyst = 'analyst';
  static const String inspector = 'inspector';

  // All roles list
  static const List<String> allRoles = [
    admin,
    regulator,
    analyst,
    inspector,
  ];

  // Role display names
  static const Map<String, String> roleDisplayNames = {
    admin: 'Administrator',
    regulator: 'Regulator',
    analyst: 'Analyst',
    inspector: 'Inspector',
  };

  // Role descriptions
  static const Map<String, String> roleDescriptions = {
    admin: 'Full system access and user management',
    regulator: 'Regulatory oversight and compliance monitoring',
    analyst: 'Data analysis and reporting',
    inspector: 'Field inspection and data verification',
  };

  // Get role display name
  static String getDisplayName(String role) {
    return roleDisplayNames[role.toLowerCase()] ?? 'Unknown';
  }

  // Get role description
  static String getDescription(String role) {
    return roleDescriptions[role.toLowerCase()] ?? 'No description available';
  }

  // Check if role is valid
  static bool isValidRole(String role) {
    return allRoles.contains(role.toLowerCase());
  }

  // Check if role has admin privileges
  static bool isAdmin(String role) {
    return role.toLowerCase() == admin;
  }

  // Check if role has regulator privileges
  static bool isRegulator(String role) {
    return role.toLowerCase() == regulator;
  }

  // Check if role can create companies
  static bool canCreateCompanies(String role) {
    return [admin, regulator].contains(role.toLowerCase());
  }

  // Check if role can approve reports
  static bool canApproveReports(String role) {
    return [admin, regulator].contains(role.toLowerCase());
  }

  // Check if role can access ML predictions
  static bool canAccessMLPredictions(String role) {
    // All roles can access ML predictions
    return true;
  }

  // Check if role can access economic forecasting
  static bool canAccessForecasting(String role) {
    // Admin, Regulator, and Analyst can access forecasting
    return [admin, regulator, analyst].contains(role.toLowerCase());
  }

  // Check if role can manage users
  static bool canManageUsers(String role) {
    return role.toLowerCase() == admin;
  }
}
