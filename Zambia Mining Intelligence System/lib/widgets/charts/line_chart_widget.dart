import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../constants/app_colors.dart';

/// Revenue Line Chart Widget
/// Displays revenue trends over time with multiple series support
class RevenueLineChart extends StatelessWidget {
  final List<LineChartDataPoint> data;
  final String title;
  final bool showGrid;
  final bool animate;
  final double height;

  const RevenueLineChart({
    super.key,
    required this.data,
    this.title = 'Revenue Trends',
    this.showGrid = true,
    this.animate = true,
    this.height = 250,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return _buildEmptyState();
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: height,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: showGrid,
                    drawVerticalLine: false,
                    horizontalInterval: _calculateYInterval(),
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: AppColors.border,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: _buildTitlesData(),
                  borderData: FlBorderData(show: false),
                  lineBarsData: _buildLineBarsData(),
                  lineTouchData: _buildTouchData(),
                  minY: 0,
                ),
                duration: animate
                    ? const Duration(milliseconds: 500)
                    : Duration.zero,
              ),
            ),
            if (_hasMultipleSeries()) ...[
              const SizedBox(height: 12),
              _buildLegend(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        height: height + 80,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart, size: 48, color: AppColors.textHint),
            const SizedBox(height: 12),
            Text(
              'No data available',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  FlTitlesData _buildTitlesData() {
    return FlTitlesData(
      show: true,
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 30,
          interval: _calculateXInterval(),
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index >= 0 && index < data.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  data[index].label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 50,
          getTitlesWidget: (value, meta) {
            return Text(
              _formatYValue(value),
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
    );
  }

  List<LineChartBarData> _buildLineBarsData() {
    // Group data by series
    final seriesMap = <String, List<FlSpot>>{};
    final seriesColors = <String, Color>{};

    for (int i = 0; i < data.length; i++) {
      final point = data[i];
      final seriesName = point.seriesName ?? 'Default';

      if (!seriesMap.containsKey(seriesName)) {
        seriesMap[seriesName] = [];
        seriesColors[seriesName] = point.color ?? AppColors.primary;
      }

      seriesMap[seriesName]!.add(FlSpot(i.toDouble(), point.value));
    }

    return seriesMap.entries.map((entry) {
      final color = seriesColors[entry.key]!;
      return LineChartBarData(
        spots: entry.value,
        isCurved: true,
        color: color,
        barWidth: 3,
        isStrokeCapRound: true,
        dotData: FlDotData(
          show: entry.value.length <= 12,
          getDotPainter: (spot, percent, barData, index) {
            return FlDotCirclePainter(
              radius: 4,
              color: color,
              strokeWidth: 2,
              strokeColor: Colors.white,
            );
          },
        ),
        belowBarData: BarAreaData(
          show: true,
          color: color.withAlpha(51),
        ),
      );
    }).toList();
  }

  LineTouchData _buildTouchData() {
    return LineTouchData(
      enabled: true,
      touchTooltipData: LineTouchTooltipData(
        tooltipRoundedRadius: 8,
        getTooltipItems: (touchedSpots) {
          return touchedSpots.map((spot) {
            final index = spot.x.toInt();
            if (index >= 0 && index < data.length) {
              return LineTooltipItem(
                '${data[index].label}\n\$${_formatNumber(spot.y)}',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            }
            return null;
          }).toList();
        },
      ),
      handleBuiltInTouches: true,
    );
  }

  Widget _buildLegend() {
    final seriesNames = data.map((d) => d.seriesName ?? 'Default').toSet();
    final seriesColors = <String, Color>{};

    for (final point in data) {
      final name = point.seriesName ?? 'Default';
      if (!seriesColors.containsKey(name)) {
        seriesColors[name] = point.color ?? AppColors.primary;
      }
    }

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: seriesNames.map((name) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: seriesColors[name],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              name,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        );
      }).toList(),
    );
  }

  bool _hasMultipleSeries() {
    final seriesNames = data.map((d) => d.seriesName).toSet();
    return seriesNames.length > 1;
  }

  double _calculateYInterval() {
    if (data.isEmpty) return 1000;
    final maxValue = data.map((d) => d.value).reduce((a, b) => a > b ? a : b);
    // Prevent zero interval which causes fl_chart assertion error
    if (maxValue == 0) return 1000;
    final interval = maxValue / 5;
    // Ensure interval is never zero
    return interval > 0 ? interval : 1000;
  }

  double _calculateXInterval() {
    if (data.length <= 6) return 1;
    if (data.length <= 12) return 2;
    return (data.length / 6).ceil().toDouble();
  }

  String _formatYValue(double value) {
    if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '\$${(value / 1000).toStringAsFixed(0)}K';
    }
    return '\$${value.toStringAsFixed(0)}';
  }

  String _formatNumber(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }
}

/// Data point for line chart
class LineChartDataPoint {
  final String label;
  final double value;
  final String? seriesName;
  final Color? color;

  const LineChartDataPoint({
    required this.label,
    required this.value,
    this.seriesName,
    this.color,
  });
}
