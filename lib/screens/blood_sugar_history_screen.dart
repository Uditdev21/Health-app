import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';
import 'package:health/models/blood_sugar_reading.dart';
import 'package:intl/intl.dart';

class BloodSugarHistoryScreen extends StatelessWidget {
  const BloodSugarHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7DC383),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Blood Sugar History',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<BloodSugarReadingsProvider>(
        builder: (context, bsProvider, child) {
          final readings = bsProvider.readings;

          if (readings.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No readings yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start tracking your blood sugar levels',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          // Group readings by date
          final groupedReadings = _groupReadingsByDate(readings);

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groupedReadings.length,
            itemBuilder: (context, index) {
              final date = groupedReadings.keys.elementAt(index);
              final dayReadings = groupedReadings[date]!;

              return _buildDateGroup(date, dayReadings);
            },
          );
        },
      ),
    );
  }

  Map<String, List<BloodSugarReading>> _groupReadingsByDate(
      List<BloodSugarReading> readings) {
    final Map<String, List<BloodSugarReading>> grouped = {};

    // Sort readings by timestamp (newest first)
    final sortedReadings = readings.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    for (final reading in sortedReadings) {
      final dateKey = DateFormat('yyyy-MM-dd').format(reading.timestamp);
      grouped.putIfAbsent(dateKey, () => []).add(reading);
    }

    return grouped;
  }

  Widget _buildDateGroup(String dateKey, List<BloodSugarReading> readings) {
    final date = DateTime.parse(dateKey);
    final isToday = DateFormat('yyyy-MM-dd').format(DateTime.now()) == dateKey;
    final isYesterday = DateFormat('yyyy-MM-dd')
            .format(DateTime.now().subtract(const Duration(days: 1))) ==
        dateKey;

    String dateLabel;
    if (isToday) {
      dateLabel = 'Today';
    } else if (isYesterday) {
      dateLabel = 'Yesterday';
    } else {
      dateLabel = DateFormat('EEEE, MMM d').format(date);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date header
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Text(
                dateLabel,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                DateFormat('yyyy').format(date),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const Spacer(),
              // Average for the day
              if (readings.length > 1)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7DC383).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Avg: ${_calculateDayAverage(readings).toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7DC383),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Readings for this date
        ...readings.map((reading) => _buildReadingCard(reading)).toList(),

        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildReadingCard(BloodSugarReading reading) {
    final category = reading.getCategory();
    final categoryColor = _getCategoryColor(category);

    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Time
            Container(
              width: 60,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('HH:mm').format(reading.timestamp),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                  Text(
                    DateFormat('a').format(reading.timestamp).toLowerCase(),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Value and unit
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: reading.value.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                        TextSpan(
                          text: ' ${reading.unit}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reading.mealType,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // Status and indicator
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: categoryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 4,
                  height: 30,
                  decoration: BoxDecoration(
                    color: categoryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _calculateDayAverage(List<BloodSugarReading> readings) {
    if (readings.isEmpty) return 0.0;
    final sum = readings.fold<double>(0, (sum, reading) => sum + reading.value);
    return sum / readings.length;
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Low':
        return const Color(0xFF3B82F6); // Blue
      case 'Normal':
        return const Color(0xFF10B981); // Green
      case 'Pre-diabetes':
        return const Color(0xFFF59E0B); // Orange
      case 'High':
      case 'Diabetes':
        return const Color(0xFFEF4444); // Red
      default:
        return const Color(0xFF2D3748); // Default dark
    }
  }
}
