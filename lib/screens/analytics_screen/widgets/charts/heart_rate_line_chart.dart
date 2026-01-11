import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health/models/heart_rate_reading.dart';

class HeartRateLineChart extends StatelessWidget {
  final List<HeartRateReading> readings;

  const HeartRateLineChart({super.key, required this.readings});

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) return const SizedBox.shrink();

    final sortedReadings = List<HeartRateReading>.from(readings)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    int minBpm =
        sortedReadings.map((r) => r.bpm).reduce((a, b) => a < b ? a : b);
    int maxBpm =
        sortedReadings.map((r) => r.bpm).reduce((a, b) => a > b ? a : b);

    minBpm = mathMax(40, minBpm - 10);
    maxBpm = mathMin(200, maxBpm + 10);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: sortedReadings.length - 1.0,
        minY: minBpm.toDouble(),
        maxY: maxBpm.toDouble(),
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            left: BorderSide(color: Colors.grey.withOpacity(0.5)),
            bottom: BorderSide(color: Colors.grey.withOpacity(0.5)),
          ),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value % 1 != 0 ||
                    value < 0 ||
                    value >= sortedReadings.length) {
                  return const SizedBox.shrink();
                }
                final index = value.toInt();
                if (index % (sortedReadings.length ~/ 5 + 1) != 0 &&
                    index != sortedReadings.length - 1) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    DateFormat('MMM d').format(sortedReadings[index].timestamp),
                    style: const TextStyle(fontSize: 10),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10),
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(sortedReadings.length, (index) {
              return FlSpot(
                  index.toDouble(), sortedReadings[index].bpm.toDouble());
            }),
            isCurved: true,
            color: Colors.red,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: Colors.red,
                  strokeWidth: 1,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData:
                BarAreaData(show: true, color: Colors.red.withOpacity(0.1)),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (List<LineBarSpot> touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  'Heart Rate: ${spot.y.toInt()} BPM',
                  const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  int mathMax(int a, int b) => a > b ? a : b;
  int mathMin(int a, int b) => a < b ? a : b;
}
