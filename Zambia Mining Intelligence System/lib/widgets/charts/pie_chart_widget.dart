import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../constants/app_colors.dart';

/// Mineral Distribution Pie Chart Widget
/// Displays percentage breakdown by mineral type or category
class MineralPieChart extends StatefulWidget {
  final List<PieChartDataPoint> data;
  final String title;
  final double height;
  final bool showPercentage;
  final bool animate;

  const MineralPieChart({
    super.key,
    required this.data,
    this.title = 'Mineral Distribution',
    this.height = 250,
    this.showPercentage = true,
    this.animate = true,
  });

  @override
  State<MineralPieChart> createState() => _MineralPieChartState();
}

class _MineralPieChartState extends State<MineralPieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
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
              widget.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: widget.height,
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  response == null ||
                                  response.touchedSection == null) {
                                touchedIndex = -1;
                                return;
                              }
                              touchedIndex = response
                                  .touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: _buildSections(),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: _buildLegend(),
                ),
              ],
            ),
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
        height: widget.height + 80,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pie_chart, size: 48, color: AppColors.textHint),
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

  List<PieChartSectionData> _buildSections() {
    final total = widget.data.fold<double>(0, (sum, item) => sum + item.value);

    return widget.data.asMap().entries.map((entry) {
      final index = entry.key;
      final point = entry.value;
      final isTouched = index == touchedIndex;
      // Prevent division by zero
      final percentage = total > 0 ? (point.value / total * 100) : 0.0;
      final radius = isTouched ? 70.0 : 60.0;
      final fontSize = isTouched ? 14.0 : 12.0;

      return PieChartSectionData(
        color: point.color ?? _getDefaultColor(index),
        value: point.value,
        title: widget.showPercentage ? '${percentage.toStringAsFixed(1)}%' : '',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [
            Shadow(
              color: AppColors.textHint,
              blurRadius: 2,
            ),
          ],
        ),
        badgeWidget: isTouched ? _buildBadge(point) : null,
        badgePositionPercentageOffset: .98,
      );
    }).toList();
  }

  Widget _buildBadge(PieChartDataPoint point) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(51),
            blurRadius: 4,
          ),
        ],
      ),
      child: Text(
        point.label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildLegend() {
    final total = widget.data.fold<double>(0, (sum, item) => sum + item.value);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.data.asMap().entries.map((entry) {
        final index = entry.key;
        final point = entry.value;
        final percentage = (point.value / total * 100);
        final isTouched = index == touchedIndex;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: InkWell(
            onTap: () {
              setState(() {
                touchedIndex = touchedIndex == index ? -1 : index;
              });
            },
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: point.color ?? _getDefaultColor(index),
                    borderRadius: BorderRadius.circular(3),
                    border: isTouched
                        ? Border.all(color: Colors.black, width: 2)
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    point.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isTouched ? FontWeight.bold : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: point.color ?? _getDefaultColor(index),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getDefaultColor(int index) {
    final colors = [
      AppColors.getMineralColor('Copper'),
      AppColors.getMineralColor('Cobalt'),
      AppColors.getMineralColor('Gold'),
      AppColors.getMineralColor('Emerald'),
      AppColors.primary,
      AppColors.info,
    ];
    return colors[index % colors.length];
  }
}

/// Data point for pie chart
class PieChartDataPoint {
  final String label;
  final double value;
  final Color? color;

  const PieChartDataPoint({
    required this.label,
    required this.value,
    this.color,
  });
}
