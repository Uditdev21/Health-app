import 'package:flutter/material.dart';
import 'package:health/models/heart_rate_reading.dart';
import 'package:health/models/blood_pressure_reading.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';

// Create a wrapper class to handle both types of readings
class HealthReading {
  final dynamic reading;
  final DateTime timestamp;
  final bool isHeartRate;

  HealthReading({
    required this.reading,
    required this.timestamp,
    required this.isHeartRate,
  });
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _isLoading = true;
  List<HealthReading> _combinedReadings = [];

  @override
  void initState() {
    super.initState();
    _loadReadings();
  }

  Future<void> _loadReadings() async {
    // Just a short delay to show loading state
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isLoading = false;
    });
  }

  List<HealthReading> _getCombinedReadings(BuildContext context) {
    // Get readings from providers
    final heartRateReadings =
        Provider.of<HeartRateReadingsProvider>(context).readings;
    final bloodPressureReadings =
        Provider.of<BloodPressureReadingsProvider>(context).readings;

    // Create combined list
    List<HealthReading> combined = [];

    // Add heart rate readings
    for (var reading in heartRateReadings) {
      combined.add(HealthReading(
        reading: reading,
        timestamp: reading.timestamp,
        isHeartRate: true,
      ));
    }

    // Add blood pressure readings
    for (var reading in bloodPressureReadings) {
      combined.add(HealthReading(
        reading: reading,
        timestamp: reading.timestamp,
        isHeartRate: false,
      ));
    }

    // Sort by timestamp (newest first)
    combined.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return combined;
  }

  @override
  Widget build(BuildContext context) {
    // Get combined readings
    final combinedReadings = _getCombinedReadings(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : combinedReadings.isEmpty
              ? _buildEmptyState()
              : _buildHistoryList(combinedReadings),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No readings yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Your health readings will appear here',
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

  Widget _buildHistoryList(List<HealthReading> readings) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: readings.length,
      itemBuilder: (context, index) {
        final readingWrapper = readings[index];

        // Show different cards based on reading type
        if (readingWrapper.isHeartRate) {
          return _buildHeartRateCard(
              readingWrapper.reading as HeartRateReading);
        } else {
          return _buildBloodPressureCard(
              readingWrapper.reading as BloodPressureReading);
        }
      },
    );
  }

  Widget _buildHeartRateCard(HeartRateReading reading) {
    final dateFormat = DateFormat('MMM d, yyyy • h:mm a');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.favorite,
                  color: Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  dateFormat.format(reading.timestamp),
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
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${reading.bpm}',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    'BPM',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${reading.confidence.toStringAsFixed(1)}% confidence',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
            if (reading.mood != null ||
                (reading.conditions != null && reading.conditions!.isNotEmpty))
              const SizedBox(height: 12),
            if (reading.mood != null) _buildMoodChip(reading.mood!),
            if (reading.conditions != null && reading.conditions!.isNotEmpty)
              const SizedBox(height: 8),
            if (reading.conditions != null && reading.conditions!.isNotEmpty)
              _buildConditionsRow(reading.conditions!),
          ],
        ),
      ),
    );
  }

  Widget _buildBloodPressureCard(BloodPressureReading reading) {
    final dateFormat = DateFormat('MMM d, yyyy • h:mm a');
    final categoryColor = Color(reading.getCategoryColor());

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.favorite_border,
                  color: Colors.blue,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  dateFormat.format(reading.timestamp),
                  style: TextStyle(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Text(
                  'Blood Pressure',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${reading.systolic}/${reading.diastolic}',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    'mmHg',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: categoryColor, width: 1),
                  ),
                  child: Text(
                    reading.getCategory(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: categoryColor,
                    ),
                  ),
                ),
              ],
            ),
            if (reading.pulse != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.favorite,
                    color: Colors.red.withOpacity(0.7),
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Pulse: ${reading.pulse} BPM',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ],
            if (reading.notes != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceVariant
                      .withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.notes,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        reading.notes!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMoodChip(String moodId) {
    // This would normally look up the mood from a list of mood options
    String emoji = '😌';
    String label = 'Calm';
    Color color = Colors.blue;

    // Basic mood mapping for the sample data
    if (moodId == 'energetic') {
      emoji = '⚡';
      label = 'Energetic';
      color = Colors.orange;
    } else if (moodId == 'tired') {
      emoji = '😴';
      label = 'Tired';
      color = Colors.purple;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionsRow(List<String> conditionIds) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: conditionIds.map((id) {
        // This would normally look up the condition from a list
        String label = id.substring(0, 1).toUpperCase() + id.substring(1);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}
