import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../widgets/cards/stats_card.dart';
import '../../constants/app_colors.dart';
import '../../config/routes.dart';

/// Inspector Dashboard
/// Field inspections and compliance checks with real-time data
class InspectorDashboard extends StatefulWidget {
  const InspectorDashboard({super.key});

  @override
  State<InspectorDashboard> createState() => _InspectorDashboardState();
}

class _InspectorDashboardState extends State<InspectorDashboard> {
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
        title: const Text('Inspector Dashboard'),
        centerTitle: true,
        backgroundColor: AppColors.getRoleColor('inspector'),
        foregroundColor: Colors.white,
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
                    Text(
                      'Welcome back, ${user.fullName}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Field Inspector',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.getRoleColor('inspector'),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Stats Grid - Real-time data
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
                        return GridView.count(
                          crossAxisCount: crossAxisCount,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.85,
                          children: [
                            StatsCard(
                              title: 'Total Reports',
                              value: analyticsProvider.totalReports.toString(),
                              icon: Icons.description,
                              color: AppColors.success,
                              subtitle: '${analyticsProvider.reportsThisMonth} this month',
                            ),
                            StatsCard(
                              title: 'Active Sites',
                              value: analyticsProvider.activeCompanies.toString(),
                              icon: Icons.location_on,
                              color: AppColors.getRoleColor('inspector'),
                              subtitle: '${analyticsProvider.totalCompanies} total',
                            ),
                            StatsCard(
                              title: 'Pending Review',
                              value: analyticsProvider.pendingReports.toString(),
                              icon: Icons.pending_actions,
                              color: AppColors.warning,
                              subtitle: 'Awaiting approval',
                            ),
                            StatsCard(
                              title: 'Approved',
                              value: analyticsProvider.approvedReports.toString(),
                              icon: Icons.check_circle,
                              color: AppColors.primary,
                              subtitle: 'Reports approved',
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 32),

                    // Quick Actions
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildActionButton(
                          context,
                          'Submit Report',
                          Icons.add_task,
                          AppColors.getRoleColor('inspector'),
                          () => Navigator.pushNamed(context, AppRoutes.createReport),
                        ),
                        _buildActionButton(
                          context,
                          'View Reports',
                          Icons.description,
                          AppColors.primary,
                          () => Navigator.pushNamed(context, AppRoutes.reports),
                        ),
                        _buildActionButton(
                          context,
                          'View Companies',
                          Icons.business,
                          AppColors.success,
                          () => Navigator.pushNamed(context, AppRoutes.companies),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // System Overview
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'System Overview',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildOverviewItem(
                              'Total Companies',
                              analyticsProvider.totalCompanies,
                              Icons.business,
                              AppColors.primary,
                            ),
                            _buildOverviewItem(
                              'Active Companies',
                              analyticsProvider.activeCompanies,
                              Icons.check_circle,
                              AppColors.success,
                            ),
                            _buildOverviewItem(
                              'Total Reports',
                              analyticsProvider.totalReports,
                              Icons.description,
                              AppColors.info,
                            ),
                            _buildOverviewItem(
                              'Reports This Month',
                              analyticsProvider.reportsThisMonth,
                              Icons.calendar_month,
                              AppColors.warning,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Report Status
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Report Status',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildStatusRow(
                              'Pending',
                              analyticsProvider.pendingReports,
                              AppColors.warning,
                            ),
                            _buildStatusRow(
                              'Approved',
                              analyticsProvider.approvedReports,
                              AppColors.success,
                            ),
                            _buildStatusRow(
                              'Total',
                              analyticsProvider.totalReports,
                              AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Inspector Guidelines
                    Card(
                      elevation: 2,
                      color: AppColors.info.withAlpha(26),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppColors.info,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Inspector Guidelines',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildGuidelineItem(
                              '1. Verify production quantities on-site',
                            ),
                            _buildGuidelineItem(
                              '2. Check mineral quality and purity',
                            ),
                            _buildGuidelineItem(
                              '3. Submit accurate field reports',
                            ),
                            _buildGuidelineItem(
                              '4. Document any discrepancies',
                            ),
                            _buildGuidelineItem(
                              '5. Ensure safety compliance',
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

  Widget _buildDrawer(BuildContext context, user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.getRoleColor('inspector'),
            ),
            accountName: Text(user.fullName),
            accountEmail: Text(user.email),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.search,
                color: AppColors.getRoleColor('inspector'),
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
            leading: const Icon(Icons.add_task),
            title: const Text('Submit Report'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.createReport);
            },
          ),
          const Divider(),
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
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () => _handleLogout(context),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }

  Widget _buildOverviewItem(String label, int value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            value.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, int value, Color color) {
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

  Widget _buildGuidelineItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check,
            color: AppColors.info,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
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
