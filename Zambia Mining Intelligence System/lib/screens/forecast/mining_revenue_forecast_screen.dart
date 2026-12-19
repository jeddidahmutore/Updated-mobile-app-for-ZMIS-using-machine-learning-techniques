import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/forecast_provider.dart';
import '../../models/forecast.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';
import '../../constants/app_colors.dart';

/// Mining Revenue Forecast Screen
/// Economic forecasting with multi-scenario analysis and charts
class MiningRevenueForecastScreen extends StatefulWidget {
  const MiningRevenueForecastScreen({super.key});

  @override
  State<MiningRevenueForecastScreen> createState() =>
      _MiningRevenueForecastScreenState();
}

class _MiningRevenueForecastScreenState
    extends State<MiningRevenueForecastScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productionController = TextEditingController(text: '1000');
  final _priceController = TextEditingController(text: '8500');

  String _selectedMineralType = 'Copper';
  String _selectedScenario = 'base';
  int _forecastPeriod = 24; // months
  EconomicForecast? _forecastResult;
  Map<String, EconomicForecast>? _multiScenarioResults;
  bool _showMultiScenario = false;

  final List<String> _mineralTypes = ['Copper', 'Cobalt', 'Gold', 'Emerald'];
  final List<String> _scenarios = ['optimistic', 'base', 'pessimistic'];
  final List<int> _periodOptions = [12, 24, 36, 48, 60];

  @override
  void dispose() {
    _productionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _runForecast() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ForecastProvider>();

    if (_showMultiScenario) {
      final result = await provider.generateMultiScenarioForecast(
        mineralType: _selectedMineralType,
        currentProduction: double.parse(_productionController.text),
        currentPrice: double.parse(_priceController.text),
        forecastPeriod: _forecastPeriod,
      );

      if (result != null) {
        setState(() {
          _multiScenarioResults = result;
          _forecastResult = null;
        });
      } else {
        _showError(provider.errorMessage);
      }
    } else {
      final result = await provider.generateForecast(
        mineralType: _selectedMineralType,
        currentProduction: double.parse(_productionController.text),
        currentPrice: double.parse(_priceController.text),
        forecastPeriod: _forecastPeriod,
        scenario: _selectedScenario,
      );

      if (result != null) {
        setState(() {
          _forecastResult = result;
          _multiScenarioResults = null;
        });
      } else {
        _showError(provider.errorMessage);
      }
    }
  }

  void _showError(String? message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message ?? 'Forecast generation failed'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _clearResults() {
    setState(() {
      _forecastResult = null;
      _multiScenarioResults = null;
    });
    context.read<ForecastProvider>().clearAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Economic Forecasting'),
        centerTitle: true,
        actions: [
          if (_forecastResult != null || _multiScenarioResults != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Clear Results',
              onPressed: _clearResults,
            ),
        ],
      ),
      body: Consumer<ForecastProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Card
                _buildInfoCard(),

                const SizedBox(height: 20),

                // Form or Results
                if (_forecastResult == null && _multiScenarioResults == null) ...[
                  _buildForecastForm(provider),
                ] else ...[
                  // Results
                  if (_multiScenarioResults != null)
                    _buildMultiScenarioResults()
                  else if (_forecastResult != null)
                    _buildSingleForecastResults(),

                  const SizedBox(height: 20),

                  // New Forecast Button
                  CustomButton(
                    text: 'New Forecast',
                    onPressed: _clearResults,
                    isOutlined: true,
                    icon: Icons.add,
                    width: double.infinity,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppColors.info.withAlpha(26),
              Colors.teal.withAlpha(26),
            ],
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.trending_up, size: 40, color: AppColors.info),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Economic Forecasting Engine',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Data: World Bank, FRED, Metals-API',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForecastForm(ForecastProvider provider) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Forecast Parameters',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),

          // Mineral Type Dropdown
          _buildMineralDropdown(),

          const SizedBox(height: 16),

          // Current Production
          CustomTextField(
            controller: _productionController,
            label: 'Current Production (MT/month)',
            hint: 'e.g., 1000',
            prefixIcon: Icons.inventory_2,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required';
              if (double.tryParse(value) == null) return 'Invalid number';
              if (double.parse(value) <= 0) return 'Must be > 0';
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Current Price
          CustomTextField(
            controller: _priceController,
            label: 'Current Price (USD per MT)',
            hint: 'e.g., 8500',
            prefixIcon: Icons.attach_money,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required';
              if (double.tryParse(value) == null) return 'Invalid number';
              if (double.parse(value) <= 0) return 'Must be > 0';
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Forecast Period Slider
          _buildPeriodSlider(),

          const SizedBox(height: 16),

          // Multi-scenario toggle
          _buildMultiScenarioToggle(),

          if (!_showMultiScenario) ...[
            const SizedBox(height: 16),
            // Scenario Dropdown
            _buildScenarioDropdown(),
          ],

          const SizedBox(height: 32),

          // Generate Forecast Button
          CustomButton(
            text: _showMultiScenario
                ? 'Generate Multi-Scenario Forecast'
                : 'Generate Forecast',
            onPressed: _runForecast,
            isLoading: provider.isLoading,
            icon: Icons.analytics,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildMineralDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mineral Type',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedMineralType,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.diamond, color: AppColors.info),
            filled: true,
            fillColor: AppColors.surfaceAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          items: _mineralTypes.map((type) {
            return DropdownMenuItem<String>(
              value: type,
              child: Text(type),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedMineralType = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildScenarioDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Scenario',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedScenario,
          decoration: InputDecoration(
            prefixIcon:
                const Icon(Icons.show_chart, color: AppColors.info),
            filled: true,
            fillColor: AppColors.surfaceAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          items: _scenarios.map((scenario) {
            return DropdownMenuItem<String>(
              value: scenario,
              child: Text(
                scenario[0].toUpperCase() + scenario.substring(1),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedScenario = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildPeriodSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Forecast Period',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.info.withAlpha(26),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '$_forecastPeriod months',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.info,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Slider(
          value: _forecastPeriod.toDouble(),
          min: 12,
          max: 60,
          divisions: 4,
          label: '$_forecastPeriod months',
          activeColor: AppColors.info,
          onChanged: (value) {
            setState(() {
              _forecastPeriod = value.toInt();
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _periodOptions.map((period) {
            return Text(
              '$period',
              style: TextStyle(
                fontSize: 12,
                color: period == _forecastPeriod
                    ? AppColors.info
                    : AppColors.textSecondary,
                fontWeight: period == _forecastPeriod
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMultiScenarioToggle() {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.compare_arrows, color: AppColors.info),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Multi-Scenario Analysis',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'Compare Optimistic, Base, and Pessimistic scenarios',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: _showMultiScenario,
              activeColor: AppColors.info,
              onChanged: (value) {
                setState(() {
                  _showMultiScenario = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleForecastResults() {
    if (_forecastResult == null) return const SizedBox.shrink();

    final forecast = _forecastResult!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Forecast Results',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),

        // Main Result Card
        _buildMainResultCard(forecast),

        const SizedBox(height: 16),

        // Revenue Chart
        _buildRevenueChart([forecast]),

        const SizedBox(height: 16),

        // Economic Indicators
        if (forecast.economicIndicators != null)
          _buildEconomicIndicatorsCard(forecast.economicIndicators!),

        const SizedBox(height: 16),

        // Monthly Breakdown
        _buildMonthlyBreakdownCard(forecast),
      ],
    );
  }

  Widget _buildMultiScenarioResults() {
    if (_multiScenarioResults == null) return const SizedBox.shrink();

    final scenarios = _multiScenarioResults!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Multi-Scenario Comparison',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),

        // Scenario Summary Cards
        ...scenarios.entries.map((entry) {
          final scenario = entry.key;
          final forecast = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildScenarioSummaryCard(scenario, forecast),
          );
        }),

        const SizedBox(height: 16),

        // Comparison Chart
        _buildRevenueChart(scenarios.values.toList()),

        const SizedBox(height: 16),

        // Detailed comparison table
        _buildComparisonTable(scenarios),
      ],
    );
  }

  Widget _buildMainResultCard(EconomicForecast forecast) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.info.withAlpha(77), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.analytics, size: 48, color: AppColors.info),
            const SizedBox(height: 12),
            const Text(
              'Total Projected Revenue',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${_formatCurrency(forecast.totalProjectedRevenue)}',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.info,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${forecast.forecastPeriod} months | ${forecast.scenario.toUpperCase()} scenario',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildMiniStat(
                  'Avg Monthly',
                  '\$${_formatCurrency(forecast.averageMonthlyRevenue)}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScenarioSummaryCard(String scenario, EconomicForecast forecast) {
    Color scenarioColor;
    IconData scenarioIcon;

    switch (scenario.toLowerCase()) {
      case 'optimistic':
        scenarioColor = AppColors.success;
        scenarioIcon = Icons.trending_up;
        break;
      case 'pessimistic':
        scenarioColor = AppColors.warning;
        scenarioIcon = Icons.trending_down;
        break;
      default:
        scenarioColor = AppColors.info;
        scenarioIcon = Icons.trending_flat;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scenarioColor.withAlpha(77), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(scenarioIcon, size: 32, color: scenarioColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scenario[0].toUpperCase() + scenario.substring(1),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: scenarioColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total: \$${_formatCurrency(forecast.totalProjectedRevenue)}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Monthly Avg',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '\$${_formatCurrency(forecast.averageMonthlyRevenue)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: scenarioColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart(List<EconomicForecast> forecasts) {
    if (forecasts.isEmpty || forecasts.first.forecastPoints.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Revenue Projection',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: _calculateInterval(forecasts),
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: AppColors.border,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: _calculateXInterval(forecasts),
                        getTitlesWidget: (value, meta) {
                          return Text(
                            'M${value.toInt()}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 60,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            _formatShortCurrency(value),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: _buildLineBarsData(forecasts),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          return LineTooltipItem(
                            'M${spot.x.toInt()}: \$${_formatCurrency(spot.y)}',
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (forecasts.length > 1) ...[
              const SizedBox(height: 12),
              _buildChartLegend(),
            ],
          ],
        ),
      ),
    );
  }

  List<LineChartBarData> _buildLineBarsData(List<EconomicForecast> forecasts) {
    final colors = [AppColors.success, AppColors.info, AppColors.warning];

    return forecasts.asMap().entries.map((entry) {
      final index = entry.key;
      final forecast = entry.value;
      final color = colors[index % colors.length];

      return LineChartBarData(
        spots: forecast.forecastPoints.map((point) {
          return FlSpot(point.month.toDouble(), point.revenue);
        }).toList(),
        isCurved: true,
        color: color,
        barWidth: 3,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
        belowBarData: BarAreaData(
          show: true,
          color: color.withAlpha(26),
        ),
      );
    }).toList();
  }

  Widget _buildChartLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem('Optimistic', AppColors.success),
        const SizedBox(width: 20),
        _buildLegendItem('Base', AppColors.info),
        const SizedBox(width: 20),
        _buildLegendItem('Pessimistic', AppColors.warning),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildEconomicIndicatorsCard(EconomicIndicators indicators) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.public, color: AppColors.info, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Economic Indicators',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (indicators.copperPrice != null)
              _buildIndicatorRow(
                'Copper Price',
                '\$${_formatCurrency(indicators.copperPrice!)} / MT',
                Icons.show_chart,
              ),
            if (indicators.gdpGrowth != null) ...[
              const Divider(),
              _buildIndicatorRow(
                'GDP Growth',
                '${indicators.gdpGrowth!.toStringAsFixed(2)}%',
                Icons.trending_up,
              ),
            ],
            if (indicators.inflationRate != null) ...[
              const Divider(),
              _buildIndicatorRow(
                'Inflation Rate',
                '${indicators.inflationRate!.toStringAsFixed(2)}%',
                Icons.monetization_on,
              ),
            ],
            if (indicators.dataSources != null) ...[
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Sources: ${indicators.dataSources}',
                style: TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIndicatorRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyBreakdownCard(EconomicForecast forecast) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly Breakdown',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: ListView.builder(
                itemCount: forecast.forecastPoints.length,
                itemBuilder: (context, index) {
                  final point = forecast.forecastPoints[index];
                  return ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.info.withAlpha(26),
                      child: Text(
                        '${point.month}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.info,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      'Month ${point.month}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: Text(
                      '\$${_formatCurrency(point.revenue)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.info,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonTable(Map<String, EconomicForecast> scenarios) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Scenario Comparison',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(3),
                2: FlexColumnWidth(3),
              },
              border: TableBorder.all(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(8),
              ),
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                  ),
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'Scenario',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'Total Revenue',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'Monthly Avg',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                ...scenarios.entries.map((entry) {
                  return TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          entry.key[0].toUpperCase() + entry.key.substring(1),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          '\$${_formatCurrency(entry.value.totalProjectedRevenue)}',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          '\$${_formatCurrency(entry.value.averageMonthlyRevenue)}',
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0.00');
    return formatter.format(amount);
  }

  String _formatShortCurrency(double amount) {
    if (amount >= 1000000000) {
      return '\$${(amount / 1000000000).toStringAsFixed(1)}B';
    } else if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '\$${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return '\$${amount.toStringAsFixed(0)}';
    }
  }

  double _calculateInterval(List<EconomicForecast> forecasts) {
    if (forecasts.isEmpty) return 1000000;
    double maxRevenue = 0;
    for (var forecast in forecasts) {
      for (var point in forecast.forecastPoints) {
        if (point.revenue > maxRevenue) maxRevenue = point.revenue;
      }
    }
    return maxRevenue / 5;
  }

  double _calculateXInterval(List<EconomicForecast> forecasts) {
    if (forecasts.isEmpty) return 6;
    final maxMonth = forecasts.first.forecastPeriod;
    if (maxMonth <= 12) return 2;
    if (maxMonth <= 24) return 4;
    if (maxMonth <= 36) return 6;
    return 12;
  }
}
