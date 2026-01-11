import 'package:flutter/material.dart';
import '../analytics_types.dart';

class AnalyticsHelpers {
  const AnalyticsHelpers._();

  static DateTime cutoffForRange(String range) {
    final now = DateTime.now();
    switch (range) {
      case 'Day':
        return now.subtract(const Duration(days: 1));
      case 'Week':
        return now.subtract(const Duration(days: 7));
      case 'Month':
        return now.subtract(const Duration(days: 30));
      case 'Year':
        return now.subtract(const Duration(days: 365));
      default:
        return now.subtract(const Duration(days: 7));
    }
  }

  static List<T> filterReadingsByRange<T>(List<T> readings, String range) {
    final cutoff = cutoffForRange(range);
    try {
      return readings.where((r) {
        final ts = (r as dynamic).timestamp as DateTime;
        return ts.isAfter(cutoff);
      }).toList();
    } catch (_) {
      return readings;
    }
  }

  static IconData iconForDataType(DataType t) {
    switch (t) {
      case DataType.heartRate:
        return Icons.favorite;
      case DataType.bloodPressure:
        return Icons.monitor_heart;
      case DataType.water:
        return Icons.local_drink;
      case DataType.bloodSugar:
        return Icons.opacity;
      case DataType.steps:
        return Icons.directions_walk;
      case DataType.bmi:
        return Icons.monitor_weight;
      case DataType.activityRecords:
        return Icons.sports_gymnastics;
    }
  }

  static Color colorForDataType(DataType t) {
    switch (t) {
      case DataType.heartRate:
        return Colors.red;
      case DataType.bloodPressure:
        return Colors.blue;
      case DataType.water:
        return Colors.teal;
      case DataType.bloodSugar:
        return Colors.purple;
      case DataType.steps:
        return Colors.green;
      case DataType.bmi:
        return Colors.deepPurple;
      case DataType.activityRecords:
        return Colors.orange;
    }
  }

  static String tooltipForDataType(DataType t) {
    switch (t) {
      case DataType.heartRate:
        return 'Heart Rate (tap to cycle)';
      case DataType.bloodPressure:
        return 'Blood Pressure (tap to cycle)';
      case DataType.water:
        return 'Water Intake (tap to cycle)';
      case DataType.bloodSugar:
        return 'Blood Sugar (tap to cycle)';
      case DataType.steps:
        return 'Steps / Walk (tap to cycle)';
      case DataType.bmi:
        return 'BMI (tap to cycle)';
      case DataType.activityRecords:
        return 'Activity Records (tap to cycle)';
    }
  }
}

class NoDataMessage extends StatelessWidget {
  final String type;

  const NoDataMessage({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            type == 'heart rate' ? Icons.favorite : Icons.favorite_border,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No $type data to analyze',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Take $type readings to see analytics',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.color
                      ?.withOpacity(0.7),
                ),
          ),
        ],
      ),
    );
  }
}

class StatisticCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const StatisticCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
