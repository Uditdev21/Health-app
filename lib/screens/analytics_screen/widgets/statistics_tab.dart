import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:health/models/step_counter.dart';
import 'package:provider/provider.dart';
import 'package:health/models/heart_rate_reading.dart';
import 'package:health/models/blood_pressure_reading.dart';
import 'package:health/providers/health_providers.dart';
import 'package:health/providers/activity_records_provider.dart';
import '../analytics_types.dart';
import 'analytics_helpers.dart';

class StatisticsTab extends StatelessWidget {
  final DataType type;
  final String timeRange;

  const StatisticsTab({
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
        return _buildHeartRateStatistics(context, filtered);
      case DataType.bloodPressure:
        final filtered =
            AnalyticsHelpers.filterReadingsByRange(bp.readings, timeRange);
        if (filtered.isEmpty)
          return const NoDataMessage(type: 'blood pressure');
        return _buildBloodPressureStatistics(context, filtered);
      case DataType.steps:
        final cur = steps.currentSteps;
        final goal = steps.dailyStepGoal;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Steps Statistics',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              StatisticCard(
                icon: Icons.directions_walk,
                title: 'Today',
                value: '$cur steps',
                color: Colors.green,
              ),
              const SizedBox(height: 12),
              StatisticCard(
                icon: Icons.flag,
                title: 'Goal',
                value: '$goal steps',
                color: Colors.blue,
              ),
              const SizedBox(height: 12),
              Text('Progress', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: steps.progressPercentage),
            ],
          ),
        );
      case DataType.water:
        final today = water.todayTotalIntake;
        final goal = water.dailyGoal;
        final entries = water.todayIntakeCount;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Water Statistics',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              StatisticCard(
                icon: Icons.local_drink,
                title: 'Today',
                value: '${today.toStringAsFixed(0)} ml',
                color: Colors.teal,
              ),
              const SizedBox(height: 12),
              StatisticCard(
                icon: Icons.paste,
                title: 'Entries',
                value: '$entries',
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              Text('Goal Progress',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: (today / goal).clamp(0.0, 1.0)),
            ],
          ),
        );
      case DataType.bloodSugar:
        final reads =
            AnalyticsHelpers.filterReadingsByRange(sugar.readings, timeRange);
        if (reads.isEmpty) return const NoDataMessage(type: 'blood sugar');
        final avg7 = sugar.getAverageForDays(7);
        final latest = sugar.latestReading;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Blood Sugar Statistics',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (latest != null)
                StatisticCard(
                  icon: Icons.opacity,
                  title: 'Latest',
                  value: latest.formattedValue,
                  color: Colors.purple,
                ),
              const SizedBox(height: 12),
              if (avg7 != null)
                StatisticCard(
                  icon: Icons.schedule,
                  title: '7-day avg',
                  value: avg7.toStringAsFixed(1),
                  color: Colors.purple,
                ),
            ],
          ),
        );
      case DataType.bmi:
        final filtered =
            AnalyticsHelpers.filterReadingsByRange(bmi.records, timeRange);
        if (filtered.isEmpty) return const NoDataMessage(type: 'BMI');
        final latest = (List.from(filtered)
              ..sort((a, b) => b.timestamp.compareTo(a.timestamp)))
            .first;
        final avg =
            filtered.map((e) => e.bmi).fold<double>(0.0, (a, b) => a + b) /
                filtered.length;
        final min = filtered.map((e) => e.bmi).reduce((a, b) => a < b ? a : b);
        final max = filtered.map((e) => e.bmi).reduce((a, b) => a > b ? a : b);
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('BMI Statistics',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              StatisticCard(
                icon: Icons.monitor_weight,
                title: 'Latest',
                value: latest.bmi.toStringAsFixed(1),
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 12),
              StatisticCard(
                icon: Icons.schedule,
                title: 'Average',
                value: avg.toStringAsFixed(1),
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatisticCard(
                      icon: Icons.arrow_downward,
                      title: 'Min',
                      value: min.toStringAsFixed(1),
                      color: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatisticCard(
                      icon: Icons.arrow_upward,
                      title: 'Max',
                      value: max.toStringAsFixed(1),
                      color: Colors.orange,
                    ),
                  ),
                ],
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
        return _buildActivityRecordsStatistics(context, filtered);
    }
  }

  Widget _buildActivityRecordsStatistics(
      BuildContext context, List<ActivityRecord> records) {
    // Group records by activity type
    final byType = <String, List<ActivityRecord>>{};
    for (final record in records) {
      byType.putIfAbsent(record.activityType, () => []).add(record);
    }

    // Calculate statistics per type
    final stats = byType.entries.map((e) {
      final totalSeconds =
          e.value.fold<int>(0, (sum, r) => sum + r.duration.inSeconds);
      final totalMinutes = totalSeconds ~/ 60;
      final totalCalories =
          e.value.fold<int>(0, (sum, r) => sum + (r.calories ?? 0));
      return {
        'type': e.key,
        'count': e.value.length,
        'duration': totalMinutes,
        'calories': totalCalories,
      };
    }).toList();

    // Calculate totals
    final totalActivities = records.length;
    final totalSeconds =
        records.fold<int>(0, (sum, r) => sum + r.duration.inSeconds);
    final totalMinutes = totalSeconds ~/ 60;
    final totalCalories =
        records.fold<int>(0, (sum, r) => sum + (r.calories ?? 0));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Activity Records Statistics',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          // Summary cards
          Row(
            children: [
              Expanded(
                child: StatisticCard(
                  icon: Icons.sports_gymnastics,
                  title: 'Total',
                  value: totalActivities.toString(),
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatisticCard(
                  icon: Icons.timer,
                  title: 'Duration',
                  value: '${totalMinutes}m',
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatisticCard(
                  icon: Icons.local_fire_department,
                  title: 'Calories',
                  value: totalCalories.toString(),
                  color: Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatisticCard(
                  icon: Icons.category,
                  title: 'Types',
                  value: byType.length.toString(),
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Breakdown by Activity',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.length,
            itemBuilder: (context, index) {
              final stat = stats[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            stat['type'] as String,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${stat['count']} times',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Duration: ${stat['duration']}m',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            'Calories: ${stat['calories']}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeartRateStatistics(
      BuildContext context, List<HeartRateReading> readings) {
    double avgBpm = 0;
    int minBpm = readings.first.bpm;
    int maxBpm = readings.first.bpm;

    for (final reading in readings) {
      avgBpm += reading.bpm;
      if (reading.bpm < minBpm) minBpm = reading.bpm;
      if (reading.bpm > maxBpm) maxBpm = reading.bpm;
    }
    avgBpm /= readings.length;

    final morningReadings = <HeartRateReading>[];
    final afternoonReadings = <HeartRateReading>[];
    final eveningReadings = <HeartRateReading>[];
    final nightReadings = <HeartRateReading>[];

    for (final reading in readings) {
      final hour = reading.timestamp.hour;
      if (hour >= 5 && hour < 12) {
        morningReadings.add(reading);
      } else if (hour >= 12 && hour < 17) {
        afternoonReadings.add(reading);
      } else if (hour >= 17 && hour < 22) {
        eveningReadings.add(reading);
      } else {
        nightReadings.add(reading);
      }
    }

    double avgFor(List<HeartRateReading> rs) => rs.isEmpty
        ? 0
        : rs.map((r) => r.bpm).reduce((a, b) => a + b) / rs.length;

    final morningAvg = avgFor(morningReadings);
    final afternoonAvg = avgFor(afternoonReadings);
    final eveningAvg = avgFor(eveningReadings);
    final nightAvg = avgFor(nightReadings);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Key Statistics', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          StatisticCard(
            icon: Icons.favorite,
            title: 'Average Heart Rate',
            value: '${avgBpm.toStringAsFixed(1)} BPM',
            color: Colors.red,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatisticCard(
                  icon: Icons.arrow_downward,
                  title: 'Minimum',
                  value: '$minBpm BPM',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatisticCard(
                  icon: Icons.arrow_upward,
                  title: 'Maximum',
                  value: '$maxBpm BPM',
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Average by Time of Day',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                maxY: 120,
                minY: 0,
                lineTouchData: LineTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        String text = '';
                        switch (value.toInt()) {
                          case 0:
                            text = 'Morning';
                            break;
                          case 1:
                            text = 'Afternoon';
                            break;
                          case 2:
                            text = 'Evening';
                            break;
                          case 3:
                            text = 'Night';
                            break;
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child:
                              Text(text, style: const TextStyle(fontSize: 12)),
                        );
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      FlSpot(0, morningAvg),
                      FlSpot(1, afternoonAvg),
                      FlSpot(2, eveningAvg),
                      FlSpot(3, nightAvg),
                    ],
                    isCurved: true,
                    color: Theme.of(context).colorScheme.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 5,
                          color: Theme.of(context).colorScheme.primary,
                          strokeWidth: 2,
                          strokeColor: Theme.of(context).colorScheme.surface,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBloodPressureStatistics(
      BuildContext context, List<BloodPressureReading> readings) {
    double avgSystolic = 0;
    double avgDiastolic = 0;
    int minSystolic = readings.first.systolic;
    int maxSystolic = readings.first.systolic;
    int minDiastolic = readings.first.diastolic;
    int maxDiastolic = readings.first.diastolic;

    int normalCount = 0;
    int elevatedCount = 0;
    int hypertension1Count = 0;
    int hypertension2Count = 0;
    int crisisCount = 0;

    for (final reading in readings) {
      avgSystolic += reading.systolic;
      avgDiastolic += reading.diastolic;

      if (reading.systolic < minSystolic) minSystolic = reading.systolic;
      if (reading.systolic > maxSystolic) maxSystolic = reading.systolic;
      if (reading.diastolic < minDiastolic) minDiastolic = reading.diastolic;
      if (reading.diastolic > maxDiastolic) maxDiastolic = reading.diastolic;

      switch (reading.getCategory()) {
        case 'Normal':
          normalCount++;
          break;
        case 'Elevated':
          elevatedCount++;
          break;
        case 'Hypertension Stage 1':
          hypertension1Count++;
          break;
        case 'Hypertension Stage 2':
          hypertension2Count++;
          break;
        case 'Hypertensive Crisis':
          crisisCount++;
          break;
      }
    }

    avgSystolic /= readings.length;
    avgDiastolic /= readings.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Blood Pressure Statistics',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          StatisticCard(
            icon: Icons.favorite_border,
            title: 'Average Blood Pressure',
            value:
                '${avgSystolic.toStringAsFixed(0)}/${avgDiastolic.toStringAsFixed(0)} mmHg',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatisticCard(
                  icon: Icons.arrow_downward,
                  title: 'Min Systolic',
                  value: '$minSystolic mmHg',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatisticCard(
                  icon: Icons.arrow_upward,
                  title: 'Max Systolic',
                  value: '$maxSystolic mmHg',
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatisticCard(
                  icon: Icons.arrow_downward,
                  title: 'Min Diastolic',
                  value: '$minDiastolic mmHg',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatisticCard(
                  icon: Icons.arrow_upward,
                  title: 'Max Diastolic',
                  value: '$maxDiastolic mmHg',
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Blood Pressure Categories',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                maxY: readings.length.toDouble(),
                minY: 0,
                lineTouchData: LineTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        String text = '';
                        switch (value.toInt()) {
                          case 0:
                            text = 'Normal';
                            break;
                          case 1:
                            text = 'Elevated';
                            break;
                          case 2:
                            text = 'Stage 1';
                            break;
                          case 3:
                            text = 'Stage 2';
                            break;
                          case 4:
                            text = 'Crisis';
                            break;
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child:
                              Text(text, style: const TextStyle(fontSize: 10)),
                        );
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      FlSpot(0, normalCount.toDouble()),
                      FlSpot(1, elevatedCount.toDouble()),
                      FlSpot(2, hypertension1Count.toDouble()),
                      FlSpot(3, hypertension2Count.toDouble()),
                      FlSpot(4, crisisCount.toDouble()),
                    ],
                    isCurved: true,
                    color: Colors.red,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        final colors = [
                          Colors.green,
                          Colors.yellow.shade800,
                          Colors.orange,
                          Colors.deepOrange,
                          Colors.red
                        ];
                        return FlDotCirclePainter(
                          radius: 5,
                          color: colors[index],
                          strokeWidth: 2,
                          strokeColor: Theme.of(context).colorScheme.surface,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
