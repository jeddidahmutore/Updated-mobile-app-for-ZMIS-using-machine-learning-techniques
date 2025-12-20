import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../widgets/cards/stats_card.dart';
import '../../widgets/charts/line_chart_widget.dart';
import '../../widgets/charts/bar_chart_widget.dart';
import '../../widgets/charts/pie_chart_widget.dart';
import '../../constants/app_colors.dart';
import '../../config/routes.dart';

/// Admin Dashboard
/// System management and user administration
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    // Fetch analytics data when dashboard loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>().fetchAllDashboardData();
    });
  }

  String _formatNumber(num value) {
    if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '\$${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toString();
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
        title: const Text('Admin Dashboard'),
        centerTitle: true,
        backgroundColor: AppColors.getRoleColor('admin'),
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
                      'System Administrator',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.getRoleColor('admin'),
                        fontWeight: FontWeight.w600,
                      ),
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
                          childAspectRatio: 0.85,
                          children: [
                            StatsCard(
                              title: 'Total Users',
                              value: analyticsProvider.totalUsers.toString(),
                              icon: Icons.people,
                              color: AppColors.getRoleColor('admin'),
                              subtitle: 'Registered users',
                            ),
                            StatsCard(
                              title: 'Companies',
                              value: analyticsProvider.totalCompanies.toString(),
                              icon: Icons.business,
                              color: AppColors.primary,
                              subtitle: '${analyticsProvider.activeCompanies} active',
                            ),
                            StatsCard(
                              title: 'Reports',
                              value: analyticsProvider.totalReports.toString(),
                              icon: Icons.description,
                              color: AppColors.success,
                              subtitle: '${analyticsProvider.reportsThisMonth} this month',
                            ),
                            StatsCard(
                              title: 'Pending',
                              value: analyticsProvider.pendingReports.toString(),
                              icon: Icons.pending_actions,
                              color: AppColors.warning,
                              subtitle: 'Require action',
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Revenue Stats
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Revenue Overview',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildRevenueItem(
                                    'Total Revenue',
                                    _formatNumber(analyticsProvider.totalRevenue),
                                    Icons.trending_up,
                                    AppColors.success,
                                  ),
                                ),
                                Expanded(
                                  child: _buildRevenueItem(
                                    'Royalties Due',
                                    _formatNumber(analyticsProvider.totalRoyaltiesDue),
                                    Icons.account_balance,
                                    AppColors.info,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildRevenueItem(
                                    'Royalties Paid',
                                    _formatNumber(analyticsProvider.totalRoyaltiesPaid),
                                    Icons.check_circle,
                                    AppColors.success,
                                  ),
                                ),
                                Expanded(
                                  child: _buildRevenueItem(
                                    'ML Predictions',
                                    analyticsProvider.mlPredictions.toString(),
                                    Icons.psychology,
                                    AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Recent Activity
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Recent System Activity',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildActivityItem(
                              'New user registered',
                              'analyst@zmis.gov.zm',
                              '5 minutes ago',
                              Icons.person_add,
                              AppColors.success,
                            ),
                            _buildActivityItem(
                              'Company license renewed',
                              'Konkola Copper Mines',
                              '1 hour ago',
                              Icons.refresh,
                              AppColors.primary,
                            ),
                            _buildActivityItem(
                              'Report submitted',
                              'Monthly Production - October',
                              '3 hours ago',
                              Icons.upload_file,
                              AppColors.info,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Revenue Trends Chart
                    _buildRevenueChart(analyticsProvider),

                    const SizedBox(height: 24),

                    // Production Comparison Chart
                    _buildProductionChart(analyticsProvider),

                    const SizedBox(height: 24),

                    // Mineral Distribution Chart
                    _buildMineralChart(analyticsProvider),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRevenueChart(AnalyticsProvider provider) {
    final monthlyTrends = provider.monthlyTrends;

    if (monthlyTrends.isEmpty) {
      return Card(
        elevation: 2,
        child: Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.show_chart, size: 48, color: AppColors.grey),
                SizedBox(height: 16),
                Text('No revenue trend data available'),
              ],
            ),
          ),
        ),
      );
    }

    final dataPoints = monthlyTrends.map((item) {
      return LineChartDataPoint(
        label: item['month'] ?? '',
        value: (item['total_revenue'] as num?)?.toDouble() ?? 0.0,
        seriesName: 'Revenue',
      );
    }).toList();

    // Check if all values are zero
    final hasNonZeroData = dataPoints.any((point) => point.value > 0);
    if (!hasNonZeroData) {
      return Card(
        elevation: 2,
        child: Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, size: 48, color: AppColors.grey),
                SizedBox(height: 16),
                Text('No revenue data recorded yet'),
              ],
            ),
          ),
        ),
      );
    }

    return RevenueLineChart(
      title: 'Revenue Trends (Last 6 Months)',
      data: dataPoints,
    );
  }

  Widget _buildProductionChart(AnalyticsProvider provider) {
    final companyRankings = provider.companyRankings;

    if (companyRankings.isEmpty) {
      return Card(
        elevation: 2,
        child: Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bar_chart, size: 48, color: AppColors.grey),
                SizedBox(height: 16),
                Text('No company production data available'),
              ],
            ),
          ),
        ),
      );
    }

    final colors = [AppColors.success, AppColors.primary, AppColors.info, AppColors.warning, AppColors.error];

    final dataPoints = companyRankings.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      return BarChartDataPoint.single(
        label: item['company_name'] ?? 'Unknown',
        value: (item['total_production'] as num?)?.toDouble() ?? 0.0,
        color: colors[index % colors.length],
      );
    }).toList();

    // Check if all values are zero
    final hasNonZeroData = dataPoints.any((point) => point.values.any((v) => v > 0));
    if (!hasNonZeroData) {
      return Card(
        elevation: 2,
        child: Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, size: 48, color: AppColors.grey),
                SizedBox(height: 16),
                Text('No company production recorded yet'),
              ],
            ),
          ),
        ),
      );
    }

    return ProductionBarChart(
      title: 'Top Companies by Production (MT)',
      data: dataPoints,
    );
  }

  Widget _buildMineralChart(AnalyticsProvider provider) {
    final mineralBreakdown = provider.mineralBreakdown;

    if (mineralBreakdown.isEmpty) {
      return Card(
        elevation: 2,
        child: Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pie_chart, size: 48, color: AppColors.grey),
                SizedBox(height: 16),
                Text('No mineral distribution data available'),
              ],
            ),
          ),
        ),
      );
    }

    final dataPoints = mineralBreakdown.map((item) {
      return PieChartDataPoint(
        label: item['mineral_type'] ?? 'Unknown',
        value: (item['percentage'] as num?)?.toDouble() ?? 0.0,
        color: AppColors.getMineralColor(item['mineral_type'] ?? ''),
      );
    }).toList();

    // Check if all values are zero
    final hasNonZeroData = dataPoints.any((point) => point.value > 0);
    if (!hasNonZeroData) {
      return Card(
        elevation: 2,
        child: Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, size: 48, color: AppColors.grey),
                SizedBox(height: 16),
                Text('No mineral distribution recorded yet'),
              ],
            ),
          ),
        ),
      );
    }

    return MineralPieChart(
      title: 'Mineral Distribution',
      data: dataPoints,
    );
  }

  Widget _buildRevenueItem(String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context, user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.getRoleColor('admin'),
            ),
            accountName: Text(user.fullName),
            accountEmail: Text(user.email),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.admin_panel_settings,
                color: AppColors.getRoleColor('admin'),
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
              Navigator.pop(context); // Close drawer
              Navigator.pushNamed(context, AppRoutes.companies);
            },
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Reports'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              Navigator.pushNamed(context, AppRoutes.reports);
            },
          ),
          ListTile(
            leading: const Icon(Icons.trending_up),
            title: const Text('ML Predictions'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.revenuePrediction);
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
            leading: const Icon(Icons.assessment, color: AppColors.success),
            title: const Text('Analytics & Reports'),
            subtitle: const Text('View graphs and reports'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.analyticsReports);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.manage_accounts, color: AppColors.error),
            title: const Text('User Management'),
            subtitle: const Text('Manage users and reset passwords'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.userManagement);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.settings);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('My Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.profile);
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

  Widget _buildActivityItem(
    String title,
    String subtitle,
    String time,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(51),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 11,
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
