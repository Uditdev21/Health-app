import 'package:flutter/material.dart';
import 'package:health/models/step_counter.dart';
import 'package:health/models/bmi_record.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:health/models/heart_rate_reading.dart';
import 'package:health/models/blood_pressure_reading.dart';
import 'package:health/providers/health_providers.dart';
import 'package:health/providers/activity_records_provider.dart';
import 'charts/generic_line_chart.dart';
import '../analytics_types.dart';
import 'analytics_helpers.dart';

class SummaryTab extends StatelessWidget {
  final DataType type;
  final String timeRange;

  const SummaryTab({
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
        final reads =
            AnalyticsHelpers.filterReadingsByRange(hr.readings, timeRange);
        if (reads.isEmpty) return const NoDataMessage(type: 'heart rate');
        final sorted = List<HeartRateReading>.from(reads)
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return _buildHeartRateSummary(context, sorted, timeRange);
      case DataType.bloodPressure:
        final reads =
            AnalyticsHelpers.filterReadingsByRange(bp.readings, timeRange);
        if (reads.isEmpty) return const NoDataMessage(type: 'blood pressure');
        final sorted = List<BloodPressureReading>.from(reads)
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return _buildBloodPressureSummary(context, sorted, timeRange);
      case DataType.bmi:
        final reads =
            AnalyticsHelpers.filterReadingsByRange(bmi.records, timeRange);
        if (reads.isEmpty) return const NoDataMessage(type: 'BMI');
        final sorted = List<BmiRecord>.from(reads)
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return _buildBmiSummary(context, sorted, timeRange);
      case DataType.steps:
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Today Steps',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              StatisticCard(
                icon: Icons.directions_walk,
                title: 'Steps',
                value: '${steps.currentSteps}',
                color: Colors.green,
              ),
              const SizedBox(height: 12),
              StatisticCard(
                icon: Icons.flag,
                title: 'Goal',
                value: '${steps.dailyStepGoal}',
                color: Colors.blue,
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
              Text('Water Today',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...today.map((w) => ListTile(
                    title: Text(w.formattedAmount),
                    subtitle: Text(w.drinkTypeDisplayName),
                    trailing: Text(DateFormat('h:mm a').format(w.timestamp)),
                  )),
            ],
          ),
        );
      case DataType.bloodSugar:
        final reads =
            AnalyticsHelpers.filterReadingsByRange(sugar.readings, timeRange);
        if (reads.isEmpty) return const NoDataMessage(type: 'blood sugar');
        final latest = sugar.latestReading!;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Latest Blood Sugar',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              StatisticCard(
                icon: Icons.opacity,
                title: 'Value',
                value: latest.formattedValue,
                color: Colors.purple,
              ),
              const SizedBox(height: 12),
              Text(
                'Measured: ${DateFormat('MMM d, h:mm a').format(latest.timestamp)}',
                style: Theme.of(context).textTheme.bodySmall,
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
        return _buildActivityRecordsSummary(context, filtered);
    }
  }

  Widget _buildActivityRecordsSummary(
      BuildContext context, List<ActivityRecord> records) {
    if (records.isEmpty) {
      return const Center(child: Text('No activity records'));
    }

    // Sort by timestamp descending (most recent first)
    final sorted = List.from(records)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        final record = sorted[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primaryContainer
                  .withOpacity(0.4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Icon(
                      _getActivityIcon(record.activityType),
                      color: Colors.orange,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.activityType,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM d, h:mm a').format(record.timestamp),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withOpacity(0.7),
                            ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      record.formattedDuration,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    if (record.calories != null)
                      Text(
                        '${record.calories} kcal',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getActivityIcon(String activity) {
    switch (activity.toLowerCase()) {
      case 'running':
        return Icons.directions_run;
      case 'cycling':
        return Icons.two_wheeler;
      case 'swimming':
        return Icons.pool;
      case 'yoga':
        return Icons.self_improvement;
      case 'walking':
        return Icons.directions_walk;
      default:
        return Icons.sports_gymnastics;
    }
  }

  String _perDaySummaryTitle(String range) {
    return range == 'Day' ? 'Today Summary' : 'Per-Day Summary ($range)';
  }

  Widget _buildHeartRateSummary(
      BuildContext context, List<HeartRateReading> readings, String range) {
    final latest = readings.first;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Latest Heart Rate Reading',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${latest.bpm} BPM',
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.red)),
                      Text(
                        DateFormat('MMM d, h:mm a').format(latest.timestamp),
                        style: TextStyle(
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (latest.mood != null)
                    Chip(
                      label: Text(
                        latest.mood!.substring(0, 1).toUpperCase() +
                            latest.mood!.substring(1),
                      ),
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceVariant,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(_perDaySummaryTitle(range),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          ...readings.map((reading) {
            final dateStr = DateFormat('yyyy-MM-dd').format(reading.timestamp);
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(dateStr),
                subtitle: Text('Heart Rate: ${reading.bpm} BPM'),
                trailing: const Icon(Icons.favorite, color: Colors.red),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildBloodPressureSummary(
      BuildContext context, List<BloodPressureReading> readings, String range) {
    final latest = readings.first;
    final categoryColor = Color(latest.getCategoryColor());

    final Map<String, List<BloodPressureReading>> byDate = {};
    for (final r in readings) {
      final key = DateFormat('yyyy-MM-dd').format(r.timestamp);
      byDate.putIfAbsent(key, () => []).add(r);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Latest Blood Pressure Reading',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${latest.systolic}/${latest.diastolic}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      Text(
                        DateFormat('MMM d, h:mm a').format(latest.timestamp),
                        style: TextStyle(
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: categoryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: categoryColor, width: 1),
                    ),
                    child: Text(
                      latest.getCategory(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: categoryColor,
                      ),
                    ),
                  ),
                  if (latest.pulse != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.favorite,
                            color: Colors.red.withOpacity(0.7), size: 16),
                        const SizedBox(width: 4),
                        Text('Pulse: ${latest.pulse} BPM',
                            style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyMedium?.color,
                            )),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(_perDaySummaryTitle(range),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          ...byDate.entries.map((entry) {
            final date = DateFormat('yyyy-MM-dd').parse(entry.key);
            final formatted = DateFormat('MMMM d, yyyy').format(date);
            final list = entry.value;

            final avgSys = list.map((r) => r.systolic).reduce((a, b) => a + b) /
                list.length;
            final avgDia =
                list.map((r) => r.diastolic).reduce((a, b) => a + b) /
                    list.length;
            final minSys =
                list.map((r) => r.systolic).reduce((a, b) => a < b ? a : b);
            final maxSys =
                list.map((r) => r.systolic).reduce((a, b) => a > b ? a : b);
            final minDia =
                list.map((r) => r.diastolic).reduce((a, b) => a < b ? a : b);
            final maxDia =
                list.map((r) => r.diastolic).reduce((a, b) => a > b ? a : b);

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Text(formatted),
                subtitle: Text('${list.length} readings'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildBPStat(context, 'Avg Systolic',
                                '${avgSys.toStringAsFixed(0)}'),
                            _buildBPStat(context, 'Min Systolic', '$minSys'),
                            _buildBPStat(context, 'Max Systolic', '$maxSys'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildBPStat(context, 'Avg Diastolic',
                                '${avgDia.toStringAsFixed(0)}'),
                            _buildBPStat(context, 'Min Diastolic', '$minDia'),
                            _buildBPStat(context, 'Max Diastolic', '$maxDia'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBPStat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color:
                Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildBmiSummary(
      BuildContext context, List<BmiRecord> readings, String range) {
    final latest = readings.first;
    final categoryColor = Color(latest.categoryColor);
    final chron = List<BmiRecord>.from(readings)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final Map<String, List<BmiRecord>> byDate = {};
    for (final r in readings) {
      final key = DateFormat('yyyy-MM-dd').format(r.timestamp);
      byDate.putIfAbsent(key, () => []).add(r);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Latest BMI', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        latest.bmi.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      Text(
                        DateFormat('MMM d, h:mm a').format(latest.timestamp),
                        style: TextStyle(
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: categoryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: categoryColor, width: 1),
                    ),
                    child: Text(
                      latest.category,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: categoryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.height,
                          color: Colors.blueGrey.withOpacity(0.7), size: 16),
                      const SizedBox(width: 4),
                      Text('Height: ${latest.heightCm.toStringAsFixed(0)} cm',
                          style: TextStyle(
                            color:
                                Theme.of(context).textTheme.bodyMedium?.color,
                          )),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.monitor_weight,
                          color: Colors.blueGrey.withOpacity(0.7), size: 16),
                      const SizedBox(width: 4),
                      Text('Weight: ${latest.weightKg.toStringAsFixed(1)} kg',
                          style: TextStyle(
                            color:
                                Theme.of(context).textTheme.bodyMedium?.color,
                          )),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('BMI Trend', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: GenericLineChart(
                  values: chron.map((e) => e.bmi).toList(),
                  times: chron.map((e) => e.timestamp).toList(),
                  color: AnalyticsHelpers.colorForDataType(DataType.bmi),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(_perDaySummaryTitle(range),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          ...byDate.entries.map((entry) {
            final date = DateFormat('yyyy-MM-dd').parse(entry.key);
            final formatted = DateFormat('MMMM d, yyyy').format(date);
            final list = entry.value;

            final avgBmi =
                list.map((r) => r.bmi).reduce((a, b) => a + b) / list.length;
            final minBmi =
                list.map((r) => r.bmi).reduce((a, b) => a < b ? a : b);
            final maxBmi =
                list.map((r) => r.bmi).reduce((a, b) => a > b ? a : b);

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Text(formatted),
                subtitle: Text('${list.length} records'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildBPStat(
                                context, 'Avg BMI', avgBmi.toStringAsFixed(1)),
                            _buildBPStat(
                                context, 'Min BMI', minBmi.toStringAsFixed(1)),
                            _buildBPStat(
                                context, 'Max BMI', maxBmi.toStringAsFixed(1)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
