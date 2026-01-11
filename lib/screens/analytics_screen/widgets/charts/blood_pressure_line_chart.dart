import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health/models/blood_pressure_reading.dart';

class BloodPressureLineChart extends StatelessWidget {
  final List<BloodPressureReading> readings;

  const BloodPressureLineChart({super.key, required this.readings});

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) return const SizedBox.shrink();

    final sortedReadings = List<BloodPressureReading>.from(readings)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    int minDiastolic =
        sortedReadings.map((r) => r.diastolic).reduce((a, b) => a < b ? a : b);
    int maxSystolic =
        sortedReadings.map((r) => r.systolic).reduce((a, b) => a > b ? a : b);

    minDiastolic = mathMax(30, minDiastolic - 10);
    maxSystolic = mathMin(220, maxSystolic + 10);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: sortedReadings.length - 1.0,
        minY: minDiastolic.toDouble(),
        maxY: maxSystolic.toDouble(),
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
                  index.toDouble(), sortedReadings[index].systolic.toDouble());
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
            belowBarData: BarAreaData(show: false),
          ),
          LineChartBarData(
            spots: List.generate(sortedReadings.length, (index) {
              return FlSpot(
                  index.toDouble(), sortedReadings[index].diastolic.toDouble());
            }),
            isCurved: true,
            color: Colors.blue,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: Colors.blue,
                  strokeWidth: 1,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(show: false),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (List<LineBarSpot> touchedSpots) {
              return touchedSpots.map((spot) {
                final isSystemic = spot.barIndex == 0;
                return LineTooltipItem(
                  '${isSystemic ? "Systolic" : "Diastolic"}: ${spot.y.toInt()}',
                  TextStyle(
                    color: isSystemic ? Colors.red : Colors.blue,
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
