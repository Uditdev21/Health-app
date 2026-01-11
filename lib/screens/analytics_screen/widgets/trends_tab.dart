import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:health/models/step_counter.dart';
import 'package:health/models/bmi_record.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:health/models/heart_rate_reading.dart';
import 'package:health/models/blood_pressure_reading.dart';
import 'package:health/providers/health_providers.dart';
import 'package:health/providers/activity_records_provider.dart';
import '../analytics_types.dart';
import 'analytics_helpers.dart';
import 'charts/heart_rate_line_chart.dart';
import 'charts/blood_pressure_line_chart.dart';
import 'charts/generic_line_chart.dart';

class TrendsTab extends StatelessWidget {
  final DataType type;
  final String timeRange;

  const TrendsTab({
    super.key,
    required this.type,
    required this.timeRange,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer6<
        HeartRateReadingsProvider,
        BloodPressureReadingsProvider,
        WaterIntakeProvider,
        StepCounterProvider,
        BloodSugarReadingsProvider,
        BmiProvider>(
      builder: (context, hr, bp, water, steps, sugar, bmi, child) {
        return Consumer<ActivityRecordsProvider>(
          builder: (context, records, _) {
            return _buildContent(
                context, hr, bp, water, steps, sugar, bmi, records);
          },
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    HeartRateReadingsProvider hr,
    BloodPressureReadingsProvider bp,
    WaterIntakeProvider water,
    StepCounterProvider steps,
    BloodSugarReadingsProvider sugar,
    BmiProvider bmi,
    ActivityRecordsProvider records,
  ) {
    switch (type) {
      case DataType.heartRate:
        final filtered =
            AnalyticsHelpers.filterReadingsByRange(hr.readings, timeRange);
        if (filtered.isEmpty) return const NoDataMessage(type: 'heart rate');
        return _buildHeartRateTrendsContent(context, filtered);
      case DataType.bloodPressure:
        final filtered =
            AnalyticsHelpers.filterReadingsByRange(bp.readings, timeRange);
        if (filtered.isEmpty)
          return const NoDataMessage(type: 'blood pressure');
        return _buildBloodPressureTrendsContent(context, filtered);
      case DataType.steps:
        final week = steps.getWeeklyData();
        if (week.isEmpty) return const NoDataMessage(type: 'steps');
        final values = week.map<double>((v) => v.steps.toDouble()).toList();
        final barGroups = List.generate(values.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: values[i],
                color: Theme.of(context).colorScheme.primary,
                width: 16,
              ),
            ],
          );
        });
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Steps ($timeRange)',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: BarChart(BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  borderData: FlBorderData(show: false),
                  barGroups: barGroups,
                )),
              ),
            ],
          ),
        );
      case DataType.water:
        final today = water.todayIntakes;
        if (today.isEmpty) return const NoDataMessage(type: 'water intake');
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Water Intake ($timeRange)',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (timeRange == 'Day')
                ...today.map((w) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text((w as dynamic).formattedAmount ?? ''),
                        subtitle:
                            Text((w as dynamic).drinkTypeDisplayName ?? ''),
                        trailing:
                            Text(DateFormat('h:mm a').format(w.timestamp)),
                      ),
                    ))
              else
                ...today.map((w) => ListTile(
                      title: Text((w as dynamic).formattedAmount ?? ''),
                      subtitle: Text((w as dynamic).drinkTypeDisplayName ?? ''),
                      trailing: Text(DateFormat('MMM d, h:mm a')
                          .format((w as dynamic).timestamp)),
                    )),
            ],
          ),
        );
      case DataType.bloodSugar:
        final reads =
            AnalyticsHelpers.filterReadingsByRange(sugar.readings, timeRange);
        if (reads.isEmpty) return const NoDataMessage(type: 'blood sugar');
        final sorted = List.from(reads)
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
        final values =
            sorted.map<double>((r) => (r as dynamic).value as double).toList();
        final times =
            sorted.map<DateTime>((r) => (r as dynamic).timestamp).toList();
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Blood Sugar ($timeRange)',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: GenericLineChart(
                  values: values,
                  times: times,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
        );
      case DataType.bmi:
        final records =
            AnalyticsHelpers.filterReadingsByRange(bmi.records, timeRange);
        if (records.isEmpty) return const NoDataMessage(type: 'BMI');
        final sorted = List<BmiRecord>.from(records)
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
        final values = sorted.map((e) => e.bmi).toList();
        final times = sorted.map((e) => e.timestamp).toList();
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('BMI ($timeRange)',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: GenericLineChart(
                  values: values,
                  times: times,
                  color: Colors.deepPurple,
                ),
              ),
            ],
          ),
        );
      case DataType.activityRecords:
        final filtered = AnalyticsHelpers.filterReadingsByRange<ActivityRecord>(
            records.records, timeRange);
        if (filtered.isEmpty) {
          return const NoDataMessage(type: 'activity records');
        }
        return _buildActivityRecordsTrendsContent(context, filtered, timeRange);
    }
  }

  Widget _buildActivityRecordsTrendsContent(
      BuildContext context, List<ActivityRecord> records, String timeRange) {
    // Group records by activity type
    final byType = <String, List<ActivityRecord>>{};
    for (final record in records) {
      byType.putIfAbsent(record.activityType, () => []).add(record);
    }

    // Calculate total duration per type
    final typeData = byType.entries.map((e) {
      final totalSeconds =
          e.value.fold<int>(0, (sum, r) => sum + r.duration.inSeconds);
      final minutes = totalSeconds ~/ 60;
      return {'type': e.key, 'duration': minutes, 'count': e.value.length};
    }).toList();

    // Create bar groups for chart
    final barGroups = List.generate(typeData.length, (i) {
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: (typeData[i]['duration'] as int).toDouble(),
            color: Colors.orange,
            width: 20,
          ),
        ],
      );
    });

    final maxDuration = typeData.isEmpty
        ? 0
        : ((typeData
                    .map((d) => d['duration'] as int)
                    .reduce((a, b) => a > b ? a : b) *
                1.1)
            .toInt());

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Activity Trends ($timeRange)',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Total activities: ${records.length}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.color
                      ?.withOpacity(0.7),
                ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxDuration.toDouble(),
                borderData: FlBorderData(show: false),
                barGroups: barGroups,
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < typeData.length) {
                          return Text(typeData[index]['type'] as String,
                              style: const TextStyle(fontSize: 10));
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text('${value.toInt()}m',
                            style: const TextStyle(fontSize: 10));
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeartRateTrendsContent(
      BuildContext context, List<HeartRateReading> readings) {
    if (readings.length < 2) {
      return Center(
        child: Text(
          'Need at least 2 readings to show trends',
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
      );
    }

    final sorted = List<HeartRateReading>.from(readings)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Heart Rate Trend',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Based on ${readings.length} readings',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.color
                      ?.withOpacity(0.7),
                ),
          ),
          const SizedBox(height: 24),
          Expanded(child: HeartRateLineChart(readings: sorted)),
        ],
      ),
    );
  }

  Widget _buildBloodPressureTrendsContent(
      BuildContext context, List<BloodPressureReading> readings) {
    if (readings.length < 2) {
      return Center(
        child: Text(
          'Need at least 2 readings to show trends',
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
      );
    }

    final sorted = List<BloodPressureReading>.from(readings)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Blood Pressure Trend',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Based on ${readings.length} readings',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.color
                      ?.withOpacity(0.7),
                ),
          ),
          const SizedBox(height: 24),
          Expanded(child: BloodPressureLineChart(readings: sorted)),
        ],
      ),
    );
  }
}
