import 'package:flutter/material.dart';
import '../screens/common/splash_screen.dart';
import '../screens/common/settings_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/admin_dashboard.dart';
import '../screens/dashboard/regulator_dashboard.dart';
import '../screens/dashboard/analyst_dashboard.dart';
import '../screens/dashboard/inspector_dashboard.dart';
import '../screens/companies/companies_list_screen.dart';
import '../screens/companies/company_detail_screen.dart';
import '../screens/companies/create_company_screen.dart';
import '../screens/reports/reports_list_screen.dart';
import '../screens/reports/report_detail_screen.dart';
import '../screens/reports/create_report_screen.dart';
import '../screens/predictions/revenue_prediction_screen.dart';
import '../screens/predictions/fraud_detection_screen.dart';
import '../screens/forecast/mining_revenue_forecast_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/change_password_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/analytics/analytics_reports_screen.dart';
import '../screens/admin/user_management_screen.dart';

/// App Routes - Centralized route configuration
class AppRoutes {
  // Auth routes
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';

  // Dashboard routes
  static const String adminDashboard = '/dashboard/admin';
  static const String regulatorDashboard = '/dashboard/regulator';
  static const String analystDashboard = '/dashboard/analyst';
  static const String inspectorDashboard = '/dashboard/inspector';

  // Companies routes
  static const String companies = '/companies';
  static const String companyDetail = '/companies/detail';
  static const String createCompany = '/companies/create';

  // Reports routes
  static const String reports = '/reports';
  static const String reportDetail = '/reports/detail';
  static const String createReport = '/reports/create';

  // ML Predictions routes
  static const String revenuePrediction = '/predictions/revenue';
  static const String fraudDetection = '/predictions/fraud';

  // Forecasting routes
  static const String forecast = '/forecast';

  // Profile routes
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String changePassword = '/profile/change-password';
  static const String settings = '/settings';

  // Analytics routes
  static const String analyticsReports = '/analytics/reports';

  // Admin routes
  static const String userManagement = '/admin/users';

  /// Get dashboard route based on user role
  static String getDashboardRoute(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return adminDashboard;
      case 'regulator':
        return regulatorDashboard;
      case 'analyst':
        return analystDashboard;
      case 'inspector':
        return inspectorDashboard;
      default:
        return login;
    }
  }

  /// Generate all app routes
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      adminDashboard: (context) => const AdminDashboard(),
      regulatorDashboard: (context) => const RegulatorDashboard(),
      analystDashboard: (context) => const AnalystDashboard(),
      inspectorDashboard: (context) => const InspectorDashboard(),
      companies: (context) => const CompaniesListScreen(),
      companyDetail: (context) => const CompanyDetailScreen(),
      createCompany: (context) => const CreateCompanyScreen(),
      reports: (context) => const ReportsListScreen(),
      reportDetail: (context) => const ReportDetailScreen(),
      createReport: (context) => const CreateReportScreen(),
      revenuePrediction: (context) => const RevenuePredictionScreen(),
      fraudDetection: (context) => const FraudDetectionScreen(),
      forecast: (context) => const MiningRevenueForecastScreen(),
      profile: (context) => const ProfileScreen(),
      editProfile: (context) => const EditProfileScreen(),
      changePassword: (context) => const ChangePasswordScreen(),
      settings: (context) => const SettingsScreen(),
      analyticsReports: (context) => const AnalyticsReportsScreen(),
      userManagement: (context) => const UserManagementScreen(),
    };
  }

  /// Custom page route with slide transition
  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    Widget page;
    final routeName = routeSettings.name;

    if (routeName == splash) {
      page = const SplashScreen();
    } else if (routeName == login) {
      page = const LoginScreen();
    } else if (routeName == register) {
      page = const RegisterScreen();
    } else if (routeName == adminDashboard) {
      page = const AdminDashboard();
    } else if (routeName == regulatorDashboard) {
      page = const RegulatorDashboard();
    } else if (routeName == analystDashboard) {
      page = const AnalystDashboard();
    } else if (routeName == inspectorDashboard) {
      page = const InspectorDashboard();
    } else if (routeName == companies) {
      page = const CompaniesListScreen();
    } else if (routeName == companyDetail) {
      page = const CompanyDetailScreen();
    } else if (routeName == createCompany) {
      page = const CreateCompanyScreen();
    } else if (routeName == reports) {
      page = const ReportsListScreen();
    } else if (routeName == reportDetail) {
      page = const ReportDetailScreen();
    } else if (routeName == createReport) {
      page = const CreateReportScreen();
    } else if (routeName == revenuePrediction) {
      page = const RevenuePredictionScreen();
    } else if (routeName == fraudDetection) {
      page = const FraudDetectionScreen();
    } else if (routeName == forecast) {
      page = const MiningRevenueForecastScreen();
    } else if (routeName == profile) {
      page = const ProfileScreen();
    } else if (routeName == editProfile) {
      page = const EditProfileScreen();
    } else if (routeName == changePassword) {
      page = const ChangePasswordScreen();
    } else if (routeName == settings) {
      page = const SettingsScreen();
    } else if (routeName == analyticsReports) {
      page = const AnalyticsReportsScreen();
    } else if (routeName == userManagement) {
      page = const UserManagementScreen();
    } else {
      page = const SplashScreen();
    }

    return PageRouteBuilder(
      settings: routeSettings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}

/// Navigation item model
class NavItem {
  final String label;
  final IconData icon;
  final IconData? activeIcon;
  final String route;
  final List<String> allowedRoles;

  const NavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    required this.route,
    this.allowedRoles = const ['admin', 'regulator', 'analyst', 'inspector'],
  });
}

/// Get navigation items based on user role
List<NavItem> getNavigationItems(String role) {
  final allItems = [
    NavItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      route: AppRoutes.getDashboardRoute(role),
    ),
    const NavItem(
      label: 'Companies',
      icon: Icons.business_outlined,
      activeIcon: Icons.business,
      route: AppRoutes.companies,
    ),
    const NavItem(
      label: 'Reports',
      icon: Icons.description_outlined,
      activeIcon: Icons.description,
      route: AppRoutes.reports,
    ),
    const NavItem(
      label: 'Predictions',
      icon: Icons.auto_graph_outlined,
      activeIcon: Icons.auto_graph,
      route: AppRoutes.revenuePrediction,
      allowedRoles: ['admin', 'regulator', 'analyst'],
    ),
    const NavItem(
      label: 'Forecast',
      icon: Icons.show_chart_outlined,
      activeIcon: Icons.show_chart,
      route: AppRoutes.forecast,
      allowedRoles: ['admin', 'regulator', 'analyst'],
    ),
  ];

  // Filter items based on role
  return allItems.where((item) {
    return item.allowedRoles.contains(role.toLowerCase());
  }).toList();
}

/// Get drawer menu items based on user role
List<NavItem> getDrawerItems(String role) {
  final items = <NavItem>[
    NavItem(
      label: 'Dashboard',
      icon: Icons.dashboard,
      route: AppRoutes.getDashboardRoute(role),
    ),
    const NavItem(
      label: 'Companies',
      icon: Icons.business,
      route: AppRoutes.companies,
    ),
    const NavItem(
      label: 'Production Reports',
      icon: Icons.description,
      route: AppRoutes.reports,
    ),
  ];

  // ML features for analysts, regulators, and admins
  if (['admin', 'regulator', 'analyst'].contains(role.toLowerCase())) {
    items.addAll([
      const NavItem(
        label: 'Revenue Prediction',
        icon: Icons.trending_up,
        route: AppRoutes.revenuePrediction,
      ),
      const NavItem(
        label: 'Fraud Detection',
        icon: Icons.security,
        route: AppRoutes.fraudDetection,
      ),
      const NavItem(
        label: 'Economic Forecast',
        icon: Icons.show_chart,
        route: AppRoutes.forecast,
      ),
    ]);
  }

  return items;
}
