import 'package:flutter/material.dart';
import '../../widgets/futuristic/command_header.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../widgets/cards/stats_card.dart';
import '../../constants/app_colors.dart';
import '../../config/routes.dart';

/// Regulator Dashboard
/// Compliance monitoring and company approvals
class RegulatorDashboard extends StatefulWidget {
  const RegulatorDashboard({super.key});

  @override
  State<RegulatorDashboard> createState() => _RegulatorDashboardState();
}

class _RegulatorDashboardState extends State<RegulatorDashboard> {
  @override
  void initState() {
    super.initState();
    // Fetch analytics data when dashboard loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>().fetchAllDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final analyticsProvider = Provider.of<AnalyticsProvider>(context);
    final user = authProvider.user;

    // If user is null, show loading or error
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Regulator Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Data',
            onPressed: () {
              analyticsProvider.fetchAllDashboardData();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      drawer: _buildDrawer(context, user),
      body: analyticsProvider.isLoading && analyticsProvider.dashboardStats == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => analyticsProvider.fetchAllDashboardData(),
              child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            CommandHeader(
                      name: user.fullName,
                      role: 'Mining Regulator',
                      color: AppColors.getRoleColor('regulator'),
                      icon: Icons.gavel_rounded,
                    ),
            const SizedBox(height: 24),

            // Stats Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.0,
                  children: [
                    StatsCard(
                      title: 'Licensed Companies',
                      value: analyticsProvider.activeCompanies.toString(),
                      icon: Icons.verified,
                      color: AppColors.getRoleColor('regulator'),
                      subtitle: '${analyticsProvider.totalCompanies} total',
                    ),
                    StatsCard(
                      title: 'Pending Approvals',
                      value: analyticsProvider.pendingReports.toString(),
                      icon: Icons.pending_actions,
                      color: AppColors.warning,
                      subtitle: 'Require review',
                    ),
                    StatsCard(
                      title: 'Total Reports',
                      value: analyticsProvider.totalReports.toString(),
                      icon: Icons.description,
                      color: AppColors.success,
                      subtitle: '${analyticsProvider.approvedReports} approved',
                    ),
                    StatsCard(
                      title: 'This Month',
                      value: analyticsProvider.reportsThisMonth.toString(),
                      icon: Icons.calendar_month,
                      color: AppColors.info,
                      subtitle: 'Reports submitted',
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 32),

            // Compliance Overview
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Compliance Overview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildComplianceItem(
                      'Approved Reports',
                      analyticsProvider.approvedReports,
                      AppColors.success,
                    ),
                    _buildComplianceItem(
                      'Pending Reports',
                      analyticsProvider.pendingReports,
                      AppColors.warning,
                    ),
                    _buildComplianceItem(
                      'Total Revenue',
                      _formatCurrency(analyticsProvider.totalRevenue),
                      AppColors.info,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '\$${(value / 1000).toStringAsFixed(0)}K';
    }
    return '\$${value.toStringAsFixed(0)}';
  }

  Widget _buildDrawer(BuildContext context, user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.getRoleColor('regulator').withAlpha(150), const Color(0xFF0A1030)],
              ),
              border: Border(bottom: BorderSide(color: AppColors.getRoleColor('regulator').withAlpha(120))),
            ),
            accountName: Text(user.fullName),
            accountEmail: Text(user.email),
            currentAccountPicture: CircleAvatar(
              backgroundColor: AppColors.surface,
              child: Icon(
                Icons.verified_user,
                color: AppColors.getRoleColor('regulator'),
                size: 40,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            selected: true,
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.business),
            title: const Text('Companies'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.companies);
            },
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Reports'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.reports);
            },
          ),
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Fraud Detection'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.fraudDetection);
            },
          ),
          ListTile(
            leading: const Icon(Icons.show_chart),
            title: const Text('Economic Forecast'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.forecast);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.profile);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.settings);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () => _handleLogout(context),
          ),
        ],
      ),
    );
  }

  Widget _buildComplianceItem(String label, dynamic value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(
            value.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }
}
