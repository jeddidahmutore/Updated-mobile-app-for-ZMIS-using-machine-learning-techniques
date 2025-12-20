import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../widgets/cards/stats_card.dart';
import '../../constants/app_colors.dart';
import '../../config/routes.dart';

/// Analyst Dashboard
/// Data analysis and reporting with real-time insights
class AnalystDashboard extends StatefulWidget {
  const AnalystDashboard({super.key});

  @override
  State<AnalystDashboard> createState() => _AnalystDashboardState();
}

class _AnalystDashboardState extends State<AnalystDashboard> {
  @override
  void initState() {
    super.initState();
    // Fetch analytics data when dashboard loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>().fetchAllDashboardData();
    });
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(2)}M';
    } else if (value >= 1000) {
      return '\$${(value / 1000).toStringAsFixed(0)}K';
    }
    return '\$${value.toStringAsFixed(0)}';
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
        title: const Text('Analyst Dashboard'),
        centerTitle: true,
        backgroundColor: AppColors.getRoleColor('analyst'),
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
                      'Data Analyst',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.getRoleColor('analyst'),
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
                              title: 'Total Revenue',
                              value: _formatCurrency(analyticsProvider.totalRevenue),
                              icon: Icons.attach_money,
                              color: AppColors.success,
                              subtitle: 'All time',
                            ),
                            StatsCard(
                              title: 'Production Reports',
                              value: analyticsProvider.totalReports.toString(),
                              icon: Icons.description,
                              color: AppColors.getRoleColor('analyst'),
                              subtitle: '${analyticsProvider.reportsThisMonth} this month',
                            ),
                            StatsCard(
                              title: 'Royalties Due',
                              value: _formatCurrency(analyticsProvider.totalRoyaltiesDue),
                              icon: Icons.account_balance,
                              color: AppColors.primary,
                              subtitle: _formatCurrency(analyticsProvider.totalRoyaltiesPaid) + ' paid',
                            ),
                            StatsCard(
                              title: 'ML Predictions',
                              value: analyticsProvider.mlPredictions.toString(),
                              icon: Icons.auto_graph,
                              color: AppColors.info,
                              subtitle: 'Total predictions made',
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 32),

                    // Quick Analytics
                    const Text(
                      'Quick Analytics',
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
                        _buildAnalyticsButton(
                          context,
                          'Revenue Prediction',
                          Icons.trending_up,
                          AppColors.success,
                        ),
                        _buildAnalyticsButton(
                          context,
                          'Fraud Detection',
                          Icons.security,
                          AppColors.error,
                        ),
                        _buildAnalyticsButton(
                          context,
                          'Economic Forecast',
                          Icons.show_chart,
                          AppColors.getRoleColor('analyst'),
                        ),
                        _buildAnalyticsButton(
                          context,
                          'View Reports',
                          Icons.description,
                          AppColors.primary,
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Revenue Summary Card
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Revenue Summary',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildSummaryItem(
                              'Total Revenue',
                              _formatCurrency(analyticsProvider.totalRevenue),
                              Icons.trending_up,
                              AppColors.success,
                            ),
                            _buildSummaryItem(
                              'This Month Revenue',
                              _formatCurrency(analyticsProvider.revenueThisMonth),
                              Icons.calendar_month,
                              AppColors.info,
                            ),
                            _buildSummaryItem(
                              'Royalties Due',
                              _formatCurrency(analyticsProvider.totalRoyaltiesDue),
                              Icons.account_balance,
                              AppColors.warning,
                            ),
                            _buildSummaryItem(
                              'Royalties Paid',
                              _formatCurrency(analyticsProvider.totalRoyaltiesPaid),
                              Icons.check_circle,
                              AppColors.success,
                            ),
                            _buildSummaryItem(
                              'Outstanding',
                              _formatCurrency(
                                analyticsProvider.totalRoyaltiesDue -
                                    analyticsProvider.totalRoyaltiesPaid,
                              ),
                              Icons.warning,
                              AppColors.error,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Report Status Overview
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Report Status Overview',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildStatusItem(
                              'Total Reports',
                              analyticsProvider.totalReports,
                              AppColors.primary,
                            ),
                            _buildStatusItem(
                              'Approved',
                              analyticsProvider.approvedReports,
                              AppColors.success,
                            ),
                            _buildStatusItem(
                              'Pending Review',
                              analyticsProvider.pendingReports,
                              AppColors.warning,
                            ),
                            _buildStatusItem(
                              'This Month',
                              analyticsProvider.reportsThisMonth,
                              AppColors.info,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Company Statistics
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Company Statistics',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildStatusItem(
                              'Total Companies',
                              analyticsProvider.totalCompanies,
                              AppColors.primary,
                            ),
                            _buildStatusItem(
                              'Active Companies',
                              analyticsProvider.activeCompanies,
                              AppColors.success,
                            ),
                            _buildStatusItem(
                              'Total Users',
                              analyticsProvider.totalUsers,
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

  Widget _buildDrawer(BuildContext context, user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.getRoleColor('analyst'),
            ),
            accountName: Text(user.fullName),
            accountEmail: Text(user.email),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.analytics,
                color: AppColors.getRoleColor('analyst'),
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
            leading: const Icon(Icons.auto_graph),
            title: const Text('ML Predictions'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.revenuePrediction);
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

  Widget _buildAnalyticsButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
  ) {
    return ElevatedButton.icon(
      onPressed: () {
        if (label == 'Revenue Prediction') {
          Navigator.pushNamed(context, AppRoutes.revenuePrediction);
        } else if (label == 'Fraud Detection') {
          Navigator.pushNamed(context, AppRoutes.fraudDetection);
        } else if (label == 'Economic Forecast') {
          Navigator.pushNamed(context, AppRoutes.forecast);
        } else if (label == 'View Reports') {
          Navigator.pushNamed(context, AppRoutes.reports);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$label - Coming soon')),
          );
        }
      },
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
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
            value,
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

  Widget _buildStatusItem(String label, int value, Color color) {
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
