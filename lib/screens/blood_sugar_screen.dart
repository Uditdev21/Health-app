import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';
import 'package:health/models/blood_sugar_reading.dart';
import 'package:health/screens/blood_sugar_new_record_screen.dart';
import 'package:health/screens/blood_sugar_history_screen.dart';
import 'package:health/widgets/sound_buttons.dart';
import 'package:intl/intl.dart';

class BloodSugarScreen extends StatelessWidget {
  const BloodSugarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF7DC383), // Light green at top
              Color(0xFFF8FAF9), // Light white at bottom
            ],
            stops: [0.0, 0.3],
          ),
        ),
        child: Column(
          children: [
            // Custom Header
            Container(
              color: Colors.transparent,
              child: SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      SoundIconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Text(
                          'Blood Sugar',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Content
            Expanded(
              child: Container(
                color: Colors.transparent,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Consumer<BloodSugarReadingsProvider>(
                    builder: (context, bsProvider, child) {
                      final latestReading = bsProvider.latestReading;
                      final recentValue = latestReading?.value ?? 0.0;
                      final average3Days =
                          bsProvider.getAverageForDays(3) ?? 0.0;
                      final average7Days =
                          bsProvider.getAverageForDays(7) ?? 0.0;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Detail section with filter

                          const SizedBox(height: 20),

                          // Three value cards
                          Row(
                            children: [
                              Expanded(
                                child: _buildValueCard('Recent', recentValue),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildValueCard(
                                    'Average (3days)', average3Days),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildValueCard(
                                    'Average (7days)', average7Days),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // Chart Section
                          _buildChartSection(recentValue),

                          const SizedBox(height: 24),

                          // Reading Result Card
                          if (latestReading != null)
                            _buildResultCard(latestReading),

                          const SizedBox(height: 16),

                          // All History Button
                          _buildAllHistoryCard(context),

                          const SizedBox(height: 16),

                          // Blood Sugar Ranges Info
                          _buildRangesInfoCard(),

                          const SizedBox(height: 16),

                          // Statistics Section Title

                          const SizedBox(height: 24),

                          // Add Record Button
                          _buildAddRecordButton(context),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValueCard(String title, double value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value == 0.0 ? '--' : value.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                if (value > 0.0)
                  TextSpan(
                    text: 'mmol/L',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection(double recentValue) {
    return Consumer<BloodSugarReadingsProvider>(
      builder: (context, bsProvider, child) {
        final readings = bsProvider.readings;

        return Card(
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.1),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Chart with multiple readings
                Container(
                  height: 200,
                  child: Stack(
                    children: [
                      // Y-axis labels
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 30,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('8',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                            Text('7',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                            Text('6',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                            Text('5',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                            Text('4',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                            Text('3',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                            Text('2',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),

                      // Chart area
                      Positioned(
                        left: 30,
                        right: 0,
                        top: 0,
                        bottom: 30,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Stack(
                            children: [
                              // Grid lines
                              ...List.generate(7, (index) {
                                return Positioned(
                                  top: (index * (170 / 6)),
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 1,
                                    color: Colors.grey[200],
                                  ),
                                );
                              }),

                              // Readings chart
                              if (readings.isNotEmpty)
                                _buildReadingsChart(readings)
                              else
                                // Show "No data" when no readings
                                Positioned.fill(
                                  child: Center(
                                    child: Text(
                                      'No readings yet',
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 16,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      // X-axis dates
                      if (readings.isNotEmpty)
                        Positioned(
                          bottom: 0,
                          left: 30,
                          right: 0,
                          child: _buildXAxisLabels(readings),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReadingsChart(List<BloodSugarReading> readings) {
    // Get last 7 days of readings
    final now = DateTime.now();
    final last7Days = List.generate(
        7,
        (index) => DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: 6 - index)));

    return CustomPaint(
      size: const Size(double.infinity, 170),
      painter: SimpleBloodSugarChartPainter(readings: readings, dates: last7Days),
    );
  }

  Widget _buildXAxisLabels(List<BloodSugarReading> readings) {
    final now = DateTime.now();
    final last7Days = List.generate(
        7,
        (index) => DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: 6 - index)));

    return Row(
      children: last7Days.map((date) {
        return Expanded(
          child: Center(
            child: Text(
              DateFormat('M/d').format(date),
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildResultCard(BloodSugarReading reading) {
    final category = reading.getCategory();
    final colorHex = reading.getCategoryColor();
    final categoryColor = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Dynamic color indicator line
            Container(
              width: 4,
              height: 60,
              decoration: BoxDecoration(
                color: categoryColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 16),

            // Blood sugar value
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reading.value.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                Text(
                  reading.unit,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Status and details
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: categoryColor, width: 1.5),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: categoryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      size: 16,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Default',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('yyyy-MM-dd HH:mm').format(reading.timestamp),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 8),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangesInfoCard() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                const SizedBox(width: 8),
                Text(
                  'Blood Sugar Ranges',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Fasting ranges
            Text(
              'Fasting (Before Meals):',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            _buildRangeRow('Normal', '< 5.6 mmol/L (100 mg/dL)', const Color(0xFF10B981)),
            _buildRangeRow('Prediabetes', '5.6-6.9 mmol/L (100-125 mg/dL)', const Color(0xFFF59E0B)),
            _buildRangeRow('Diabetes', '≥ 7.0 mmol/L (126 mg/dL)', const Color(0xFFEF4444)),
            
            const SizedBox(height: 12),
            
            // After meal ranges
            Text(
              'After Meals (2 hours):',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            _buildRangeRow('Normal', '< 7.8 mmol/L (140 mg/dL)', const Color(0xFF10B981)),
            _buildRangeRow('Prediabetes', '7.8-11.0 mmol/L (140-199 mg/dL)', const Color(0xFFF59E0B)),
            _buildRangeRow('Diabetes', '≥ 11.1 mmol/L (200 mg/dL)', const Color(0xFFEF4444)),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeRow(String label, String range, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label: $range',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllHistoryCard(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SoundInkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BloodSugarHistoryScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'All History',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddRecordButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SoundElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BloodSugarNewRecordScreen(),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF7DC383),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 2,
        ),
        child: const Text(
          '+ Add Record',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class SimpleBloodSugarChartPainter extends CustomPainter {
  final List<BloodSugarReading> readings;
  final List<DateTime> dates;

  SimpleBloodSugarChartPainter({required this.readings, required this.dates});

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final width = size.width;
    final height = size.height;
    final barWidth = width / dates.length;

    // Draw bars for each day
    for (int i = 0; i < dates.length; i++) {
      final date = dates[i];

      // Find readings for this date
      final dayReadings = readings
          .where((reading) =>
              reading.timestamp.year == date.year &&
              reading.timestamp.month == date.month &&
              reading.timestamp.day == date.day)
          .toList();

      if (dayReadings.isNotEmpty) {
        // Use average value for the day if multiple readings
        final avgValue =
            dayReadings.fold<double>(0, (sum, reading) => sum + reading.value) /
                dayReadings.length;

        // Calculate bar height (scale 0-8 mmol/L)
        final barHeight = (avgValue / 8) * height;

        // Draw orange bar
        final barRect = Rect.fromLTWH(
          i * barWidth + barWidth * 0.25,
          height - barHeight,
          barWidth * 0.5,
          barHeight,
        );

        fillPaint.color = const Color(0xFFFF9500); // Orange color
        canvas.drawRRect(
          RRect.fromRectAndRadius(barRect, const Radius.circular(4)),
          fillPaint,
        );

        // Draw value label on top of bar
        final textPainter = TextPainter(
          text: TextSpan(
            text: avgValue.toStringAsFixed(1),
            style: const TextStyle(
              color: Color(0xFFFF9500),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            i * barWidth + (barWidth - textPainter.width) / 2,
            height - barHeight - textPainter.height - 8,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
