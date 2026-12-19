import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../constants/app_colors.dart';

/// Production Bar Chart Widget
/// Displays production comparison across companies or time periods
class ProductionBarChart extends StatelessWidget {
  final List<BarChartDataPoint> data;
  final String title;
  final bool showGrid;
  final double height;
  final bool horizontal;

  const ProductionBarChart({
    super.key,
    required this.data,
    this.title = 'Production Comparison',
    this.showGrid = true,
    this.height = 250,
    this.horizontal = false,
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
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _calculateMaxY(),
                  barTouchData: _buildTouchData(),
                  titlesData: _buildTitlesData(),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: showGrid,
                    drawVerticalLine: false,
                    horizontalInterval: _calculateMaxY() / 5,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: AppColors.border,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  barGroups: _buildBarGroups(),
                ),
              ),
            ),
            if (_hasLegend()) ...[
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
            Icon(Icons.bar_chart, size: 48, color: AppColors.textHint),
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
          reservedSize: 40,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index >= 0 && index < data.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: RotatedBox(
                  quarterTurns: data.length > 5 ? 1 : 0,
                  child: Text(
                    _truncateLabel(data[index].label),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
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
          reservedSize: 45,
          getTitlesWidget: (value, meta) {
            return Text(
              _formatValue(value),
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

  List<BarChartGroupData> _buildBarGroups() {
    return data.asMap().entries.map((entry) {
      final index = entry.key;
      final point = entry.value;

      if (point.values.length > 1) {
        // Grouped bar chart
        return BarChartGroupData(
          x: index,
          barRods: point.values.asMap().entries.map((valueEntry) {
            final colorIndex = valueEntry.key;
            final value = valueEntry.value;
            return BarChartRodData(
              toY: value,
              color: point.colors != null && colorIndex < point.colors!.length
                  ? point.colors![colorIndex]
                  : _getDefaultColor(colorIndex),
              width: 16,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            );
          }).toList(),
        );
      } else {
        // Single bar
        return BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: point.values.first,
              color: point.colors?.first ?? point.color ?? AppColors.primary,
              width: 24,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: _calculateMaxY(),
                color: AppColors.surfaceAlt,
              ),
            ),
          ],
        );
      }
    }).toList();
  }

  BarTouchData _buildTouchData() {
    return BarTouchData(
      enabled: true,
      touchTooltipData: BarTouchTooltipData(
        tooltipRoundedRadius: 8,
        getTooltipItem: (group, groupIndex, rod, rodIndex) {
          if (groupIndex >= 0 && groupIndex < data.length) {
            final point = data[groupIndex];
            String label = point.label;
            if (point.seriesNames != null &&
                rodIndex < point.seriesNames!.length) {
              label = '${point.label}\n${point.seriesNames![rodIndex]}';
            }
            return BarTooltipItem(
              '$label\n${_formatValue(rod.toY)} MT',
              const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            );
          }
          return null;
        },
      ),
    );
  }

  Widget _buildLegend() {
    if (data.isEmpty || data.first.seriesNames == null) {
      return const SizedBox.shrink();
    }

    final seriesNames = data.first.seriesNames!;
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: seriesNames.asMap().entries.map((entry) {
        final index = entry.key;
        final name = entry.value;
        final color = data.first.colors != null && index < data.first.colors!.length
            ? data.first.colors![index]
            : _getDefaultColor(index);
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
              name,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        );
      }).toList(),
    );
  }

  bool _hasLegend() {
    return data.isNotEmpty &&
        data.first.seriesNames != null &&
        data.first.seriesNames!.length > 1;
  }

  double _calculateMaxY() {
    if (data.isEmpty) return 100;
    double maxValue = 0;
    for (final point in data) {
      for (final value in point.values) {
        if (value > maxValue) maxValue = value;
      }
    }
    // Prevent zero maxY which causes fl_chart assertion error
    if (maxValue == 0) return 100;
    return maxValue * 1.2; // Add 20% padding
  }

  String _truncateLabel(String label) {
    if (label.length > 10) {
      return '${label.substring(0, 8)}...';
    }
    return label;
  }

  String _formatValue(double value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }

  Color _getDefaultColor(int index) {
    final colors = [
      AppColors.primary,
      AppColors.success,
      AppColors.info,
      AppColors.warning,
      AppColors.error,
    ];
    return colors[index % colors.length];
  }
}

/// Data point for bar chart
class BarChartDataPoint {
  final String label;
  final List<double> values;
  final Color? color;
  final List<Color>? colors;
  final List<String>? seriesNames;

  const BarChartDataPoint({
    required this.label,
    required this.values,
    this.color,
    this.colors,
    this.seriesNames,
  });

  /// Convenience constructor for single value
  factory BarChartDataPoint.single({
    required String label,
    required double value,
    Color? color,
  }) {
    return BarChartDataPoint(
      label: label,
      values: [value],
      color: color,
    );
  }
}
