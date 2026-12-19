import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/analytics_provider.dart';
import '../../widgets/charts/line_chart_widget.dart';
import '../../widgets/charts/bar_chart_widget.dart';
import '../../widgets/charts/pie_chart_widget.dart';
import '../../constants/app_colors.dart';

/// Analytics Reports Screen
/// Comprehensive view of royalties, revenue, and fraud analytics
class AnalyticsReportsScreen extends StatefulWidget {
  const AnalyticsReportsScreen({super.key});

  @override
  State<AnalyticsReportsScreen> createState() => _AnalyticsReportsScreenState();
}

class _AnalyticsReportsScreenState extends State<AnalyticsReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'monthly'; // monthly, yearly
  String _selectedYear = DateTime.now().year.toString();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAnalyticsData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAnalyticsData() async {
    final provider = context.read<AnalyticsProvider>();
    await provider.fetchAllAnalyticsData(_selectedPeriod, _selectedYear);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Reports'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export Report',
            onPressed: _exportReport,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accent,
          labelColor: AppColors.accent,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.attach_money), text: 'Royalties'),
            Tab(icon: Icon(Icons.trending_up), text: 'Revenue'),
            Tab(icon: Icon(Icons.warning_amber), text: 'Fraud Detection'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildPeriodSelector(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRoyaltiesTab(),
                _buildRevenueTab(),
                _buildFraudTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Period:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 16),
                Expanded(
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'monthly',
                        label: Text('Monthly'),
                      ),
                      ButtonSegment(
                        value: 'yearly',
                        label: Text('Yearly'),
                      ),
                    ],
                    selected: {_selectedPeriod},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() {
                        _selectedPeriod = newSelection.first;
                      });
                      _loadAnalyticsData();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Year:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: _selectedYear,
                  items: List.generate(5, (index) {
                    final year = (DateTime.now().year - index).toString();
                    return DropdownMenuItem(value: year, child: Text(year));
                  }),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedYear = value);
                      _loadAnalyticsData();
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ROYALTIES TAB
  Widget _buildRoyaltiesTab() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: _loadAnalyticsData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                _buildRoyaltySummaryCards(),

                const SizedBox(height: 24),

                // Royalties Over Time Chart
                _buildSectionHeader('Royalties Over Time'),
                const SizedBox(height: 12),
                _buildRoyaltiesLineChart(),

                const SizedBox(height: 24),

                // Royalties by Mineral Type
                _buildSectionHeader('Royalties by Mineral Type'),
                const SizedBox(height: 12),
                _buildRoyaltiesPieChart(),

                const SizedBox(height: 24),

                // Royalties by Company
                _buildSectionHeader('Top Companies by Royalties'),
                const SizedBox(height: 12),
                _buildRoyaltiesBarChart(),

                const SizedBox(height: 24),

                // Monthly/Yearly Report Table
                if (_selectedPeriod == 'monthly')
                  _buildMonthlyRoyaltiesTable()
                else
                  _buildYearlyRoyaltiesTable(),
              ],
            ),
          ),
        );
      },
    );
  }

  // REVENUE TAB
  Widget _buildRevenueTab() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        return RefreshIndicator(
          onRefresh: _loadAnalyticsData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                _buildRevenueSummaryCards(),

                const SizedBox(height: 24),

                // Revenue Trend Chart
                _buildSectionHeader('Revenue Trends & Projections'),
                const SizedBox(height: 12),
                _buildRevenueLineChart(),

                const SizedBox(height: 24),

                // Revenue by Mineral
                _buildSectionHeader('Revenue Breakdown by Mineral'),
                const SizedBox(height: 12),
                _buildRevenueBarChart(),

                const SizedBox(height: 24),

                // Monthly/Yearly Revenue Table
                if (_selectedPeriod == 'monthly')
                  _buildMonthlyRevenueTable()
                else
                  _buildYearlyRevenueTable(),
              ],
            ),
          ),
        );
      },
    );
  }

  // FRAUD DETECTION TAB
  Widget _buildFraudTab() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        return RefreshIndicator(
          onRefresh: _loadAnalyticsData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fraud Alert Card
                _buildFraudAlertCard(),

                const SizedBox(height: 24),

                // Fraud Risk Over Time
                _buildSectionHeader('Fraud Risk Trends'),
                const SizedBox(height: 12),
                _buildFraudRiskLineChart(),

                const SizedBox(height: 24),

                // Fraud by Company
                _buildSectionHeader('Companies by Fraud Risk'),
                const SizedBox(height: 12),
                _buildFraudRiskBarChart(),

                const SizedBox(height: 24),

                // Fraud Detection Stats
                _buildSectionHeader('Detection Statistics'),
                const SizedBox(height: 12),
                _buildFraudStatsPieChart(),

                const SizedBox(height: 24),

                // Monthly/Yearly Fraud Report
                if (_selectedPeriod == 'monthly')
                  _buildMonthlyFraudTable()
                else
                  _buildYearlyFraudTable(),
              ],
            ),
          ),
        );
      },
    );
  }

  // HELPER WIDGETS

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildRoyaltySummaryCards() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final royaltiesData = provider.royaltiesData;
        final total = royaltiesData?['total'] ?? 0.0;
        final thisMonth = royaltiesData?['this_month'] ?? 0.0;

        return Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Total Royalties',
                _formatCurrency(total),
                Icons.attach_money,
                AppColors.success,
                '+12.5%',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'This Month',
                _formatCurrency(thisMonth),
                Icons.calendar_month,
                AppColors.primary,
                '+8.2%',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRevenueSummaryCards() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final revenueData = provider.revenueData;
        final total = revenueData?['total'] ?? 0.0;
        final projected = revenueData?['projected'] ?? 0.0;

        return Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Total Revenue',
                _formatCurrency(total),
                Icons.trending_up,
                AppColors.success,
                '+15.3%',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Projected',
                _formatCurrency(projected),
                Icons.show_chart,
                AppColors.info,
                '+16.8%',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color, String change) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.success.withAlpha(26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    change,
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppAppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFraudAlertCard() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final fraudData = provider.fraudData;
        final highRiskCount = fraudData?['high_risk_count'] ?? 0;

        return Card(
          color: AppColors.error.withAlpha(26),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.warning_amber, color: AppColors.error, size: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$highRiskCount High-Risk Reports Detected',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        highRiskCount > 0 ? 'Requires immediate investigation' : 'No issues found',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                if (highRiskCount > 0)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      // Navigate to fraud details
                    },
                    child: const Text('Review'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // CHART WIDGETS

  Widget _buildRoyaltiesLineChart() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final royaltiesData = provider.royaltiesData;

        if (royaltiesData == null || royaltiesData['trend'] == null) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(child: Text('No data available')),
            ),
          );
        }

        final trendData = royaltiesData['trend'] as List;

        // Check if data is empty or all zeros
        if (trendData.isEmpty) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(child: Text('No trend data available')),
            ),
          );
        }

        final dataPoints = trendData.map((item) {
          return LineChartDataPoint(
            label: item['month'] ?? item['year']?.toString() ?? '',
            value: (item['amount'] as num).toDouble(),
            seriesName: 'Actual',
          );
        }).toList();

        // Check if all values are zero
        final hasNonZeroData = dataPoints.any((point) => point.value > 0);
        if (!hasNonZeroData) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No royalties data recorded yet'),
                  ],
                ),
              ),
            ),
          );
        }

        return RevenueLineChart(
          data: dataPoints,
          title: 'Monthly Royalties (USD)',
          height: 300,
        );
      },
    );
  }

  Widget _buildRoyaltiesPieChart() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final royaltiesData = provider.royaltiesData;

        if (royaltiesData == null || royaltiesData['by_mineral'] == null) {
          return Card(
            child: Container(
              height: 250,
              child: const Center(child: Text('No data available')),
            ),
          );
        }

        final mineralData = royaltiesData['by_mineral'] as List;

        if (mineralData.isEmpty) {
          return Card(
            child: Container(
              height: 250,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No mineral data available'),
                  ],
                ),
              ),
            ),
          );
        }

        final colors = [AppColors.primary, AppColors.success, AppColors.warning, AppColors.info, AppColors.error];

        final dataPoints = mineralData.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return PieChartDataPoint(
            label: item['mineral'] ?? 'Unknown',
            value: (item['amount'] as num).toDouble(),
            color: colors[index % colors.length],
          );
        }).toList();

        // Check if all values are zero
        final hasNonZeroData = dataPoints.any((point) => point.value > 0);
        if (!hasNonZeroData) {
          return Card(
            child: Container(
              height: 250,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No royalties by mineral recorded yet'),
                  ],
                ),
              ),
            ),
          );
        }

        return MineralPieChart(
          data: dataPoints,
          title: 'Royalty Distribution',
        );
      },
    );
  }

  Widget _buildRoyaltiesBarChart() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final royaltiesData = provider.royaltiesData;

        if (royaltiesData == null || royaltiesData['by_company'] == null) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(child: Text('No data available')),
            ),
          );
        }

        final companyData = royaltiesData['by_company'] as List;

        if (companyData.isEmpty) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No company data available'),
                  ],
                ),
              ),
            ),
          );
        }

        final dataPoints = companyData.map((item) {
          return BarChartDataPoint(
            label: item['company'] ?? 'Unknown',
            values: [(item['amount'] as num).toDouble()],
          );
        }).toList();

        // Check if all values are zero
        final hasNonZeroData = dataPoints.any((point) => point.values.any((v) => v > 0));
        if (!hasNonZeroData) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No company royalties recorded yet'),
                  ],
                ),
              ),
            ),
          );
        }

        return ProductionBarChart(
          data: dataPoints,
          title: 'Royalties by Company (USD)',
          height: 300,
        );
      },
    );
  }

  Widget _buildRevenueLineChart() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final revenueData = provider.revenueData;

        if (revenueData == null || revenueData['trend'] == null) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(child: Text('No data available')),
            ),
          );
        }

        final trendData = revenueData['trend'] as List;

        if (trendData.isEmpty) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No revenue trend data available'),
                  ],
                ),
              ),
            ),
          );
        }

        final dataPoints = trendData.map((item) {
          return LineChartDataPoint(
            label: item['month'] ?? item['year']?.toString() ?? '',
            value: (item['amount'] as num).toDouble(),
            seriesName: 'Actual',
          );
        }).toList();

        // Check if all values are zero
        final hasNonZeroData = dataPoints.any((point) => point.value > 0);
        if (!hasNonZeroData) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No revenue data recorded yet'),
                  ],
                ),
              ),
            ),
          );
        }

        return RevenueLineChart(
          data: dataPoints,
          title: 'Revenue Trends (USD)',
          height: 300,
        );
      },
    );
  }

  Widget _buildRevenueBarChart() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final revenueData = provider.revenueData;

        if (revenueData == null || revenueData['by_mineral'] == null) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(child: Text('No data available')),
            ),
          );
        }

        final mineralData = revenueData['by_mineral'] as List;

        if (mineralData.isEmpty) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No mineral revenue data available'),
                  ],
                ),
              ),
            ),
          );
        }

        final colors = [AppColors.primary, AppColors.success, AppColors.warning, AppColors.info];

        final dataPoints = mineralData.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return BarChartDataPoint(
            label: item['mineral'] ?? 'Unknown',
            values: [(item['amount'] as num).toDouble()],
            colors: [colors[index % colors.length]],
          );
        }).toList();

        // Check if all values are zero
        final hasNonZeroData = dataPoints.any((point) => point.values.any((v) => v > 0));
        if (!hasNonZeroData) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No revenue by mineral recorded yet'),
                  ],
                ),
              ),
            ),
          );
        }

        return ProductionBarChart(
          data: dataPoints,
          title: 'Revenue by Mineral Type (USD)',
          height: 300,
        );
      },
    );
  }

  Widget _buildFraudRiskLineChart() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final fraudData = provider.fraudData;

        if (fraudData == null || fraudData['trend'] == null) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(child: Text('No data available')),
            ),
          );
        }

        final trendData = fraudData['trend'] as List;

        if (trendData.isEmpty) {
          return Card(
            child: Container(
              height: 300,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: AppAppColors.textSecondary),
                    SizedBox(height: 16),
                    Text('No fraud detection trend data available'),
                  ],
                ),
              ),
            ),
          );
        }

        final dataPoints = trendData.map((item) {
          return LineChartDataPoint(
            label: item['month'] ?? item['year']?.toString() ?? '',
            value: (item['count'] as num).toDouble(),
            seriesName: 'High Risk',
          );
        }).toList();

        return RevenueLineChart(
          data: dataPoints,
          title: 'High-Risk Detections per Month',
          height: 300,
        );
      },
    );
  }

  Widget _buildFraudRiskBarChart() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final fraudData = provider.fraudData;

        if (fraudData == null || fraudData['by_company'] == null) {
          return Card(
            child: Container(
              height: 250,
              child: const Center(child: Text('No data available')),
            ),
          );
        }

        final companyData = fraudData['by_company'] as List;

        if (companyData.isEmpty) {
          return Card(
            child: Container(
              height: 250,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 48, color: AppColors.success),
                    SizedBox(height: 16),
                    Text('No fraud incidents detected'),
                  ],
                ),
              ),
            ),
          );
        }

        final colors = [AppColors.error, AppColors.warning, AppColors.info, AppColors.success];

        final dataPoints = companyData.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return BarChartDataPoint(
            label: item['company'] ?? 'Unknown',
            values: [(item['count'] as num? ?? 0).toDouble()],
            colors: [colors[index % colors.length]],
          );
        }).toList();

        return ProductionBarChart(
          data: dataPoints,
          title: 'Fraud Incidents by Company',
          height: 250,
        );
      },
    );
  }

  Widget _buildFraudStatsPieChart() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        final fraudData = provider.fraudData;

        if (fraudData == null || fraudData['risk_distribution'] == null) {
          return Card(
            child: Container(
              height: 250,
              child: const Center(child: Text('No data available')),
            ),
          );
        }

        final riskDist = fraudData['risk_distribution'] as Map<String, dynamic>;
        final dataPoints = [
          PieChartDataPoint(
            label: 'High Risk',
            value: (riskDist['high'] as num? ?? 0).toDouble(),
            color: AppColors.error,
          ),
          PieChartDataPoint(
            label: 'Medium Risk',
            value: (riskDist['medium'] as num? ?? 0).toDouble(),
            color: AppColors.warning,
          ),
          PieChartDataPoint(
            label: 'Low Risk',
            value: (riskDist['low'] as num? ?? 0).toDouble(),
            color: AppColors.success,
          ),
          PieChartDataPoint(
            label: 'Clean',
            value: (riskDist['clean'] as num? ?? 0).toDouble(),
            color: AppColors.info,
          ),
        ];

        // Check if all values are zero
        final hasNonZeroData = dataPoints.any((point) => point.value > 0);
        if (!hasNonZeroData) {
          return Card(
            child: Container(
              height: 250,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 48, color: AppColors.success),
                    SizedBox(height: 16),
                    Text('No fraud risk data available'),
                  ],
                ),
              ),
            ),
          );
        }

        return MineralPieChart(
          data: dataPoints,
          title: 'Report Risk Distribution',
        );
      },
    );
  }

  // TABLE WIDGETS

  Widget _buildMonthlyRoyaltiesTable() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Monthly Royalties Report - 2024',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Month')),
                DataColumn(label: Text('Royalties')),
                DataColumn(label: Text('Revenue')),
                DataColumn(label: Text('Fraud Cases')),
                DataColumn(label: Text('Status')),
              ],
              rows: List.generate(6, (index) {
                final months = ['January', 'February', 'March', 'April', 'May', 'June'];
                final royalties = [120000, 145000, 135000, 165000, 175000, 185000];
                final revenues = [3200000, 3600000, 3400000, 4100000, 4350000, 4600000];
                final frauds = [5, 8, 4, 6, 3, 3];

                return DataRow(cells: [
                  DataCell(Text(months[index])),
                  DataCell(Text('\$${NumberFormat.compact().format(royalties[index])}')),
                  DataCell(Text('\$${NumberFormat.compact().format(revenues[index])}')),
                  DataCell(Text(frauds[index].toString())),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withAlpha(26),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Complete',
                        style: TextStyle(color: AppColors.success, fontSize: 12),
                      ),
                    ),
                  ),
                ]);
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYearlyRoyaltiesTable() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Yearly Royalties Report',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          DataTable(
            columns: const [
              DataColumn(label: Text('Year')),
              DataColumn(label: Text('Total Royalties')),
              DataColumn(label: Text('Total Revenue')),
              DataColumn(label: Text('Total Fraud Cases')),
            ],
            rows: List.generate(5, (index) {
              final year = 2024 - index;
              return DataRow(cells: [
                DataCell(Text(year.toString())),
                DataCell(Text('\$${(1.8 + index * 0.3).toStringAsFixed(1)}M')),
                DataCell(Text('\$${(38 + index * 5).toStringAsFixed(1)}M')),
                DataCell(Text((29 - index * 3).toString())),
              ]);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyRevenueTable() => _buildMonthlyRoyaltiesTable();
  Widget _buildYearlyRevenueTable() => _buildYearlyRoyaltiesTable();
  Widget _buildMonthlyFraudTable() => _buildMonthlyRoyaltiesTable();
  Widget _buildYearlyFraudTable() => _buildYearlyRoyaltiesTable();

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '\$${(value / 1000).toStringAsFixed(0)}K';
    }
    return '\$${value.toStringAsFixed(0)}';
  }

  void _exportReport() {
    // TODO: Implement PDF export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('PDF export feature coming soon'),
        backgroundColor: AppColors.info,
      ),
    );
  }
}
