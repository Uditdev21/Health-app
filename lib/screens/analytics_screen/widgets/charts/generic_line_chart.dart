import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class GenericLineChart extends StatelessWidget {
  final List<double> values;
  final List<DateTime> times;
  final Color color;

  const GenericLineChart({
    super.key,
    required this.values,
    required this.times,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    final minY = values.reduce((a, b) => a < b ? a : b) - 1;
    final maxY = values.reduce((a, b) => a > b ? a : b) + 1;
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: values.length - 1.0,
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(
              values.length,
              (i) => FlSpot(i.toDouble(), values[i]),
            ),
            isCurved: true,
            color: color,
            barWidth: 2,
          ),
        ],
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}
