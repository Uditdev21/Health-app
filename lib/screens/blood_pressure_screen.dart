import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:provider/provider.dart';
import 'package:health/main.dart';
import 'package:health/models/blood_pressure_reading.dart';
import 'package:intl/intl.dart';
import 'package:health/screens/blood_pressure_new_record_screen.dart';
import 'package:health/widgets/sound_buttons.dart';

class BloodPressureScreen extends StatelessWidget {
  const BloodPressureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      body: Column(
        children: [
          // Top Bar with Green Background
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFF7DC383),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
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
                        'Blood Pressure',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SoundIconButton(
                      icon: const Icon(Icons.access_time, color: Colors.white),
                      onPressed: () {
                        // Navigate to history
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Consumer<BloodPressureReadingsProvider>(
                builder: (context, bpProvider, child) {
                  final latestReading = bpProvider.latestReading;

                  return Column(
                    children: [
                      // Measurement Section Card
                      _buildMeasurementCard(latestReading),
                      const SizedBox(height: 16),

                      // Result Card
                      if (latestReading != null)
                        _buildResultCard(latestReading),
                      if (latestReading != null) const SizedBox(height: 24),

                      // Add Record Button
                      _buildAddRecordButton(context),
                      const SizedBox(height: 16),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementCard(BloodPressureReading? latestReading) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Blood Pressure',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                // Legend
                Row(
                  children: [
                    _buildLegendItem('Systolic', const Color(0xFF3B82F6)),
                    const SizedBox(width: 12),
                    _buildLegendItem('Diastolic', const Color(0xFFF59E0B)),
                    const SizedBox(width: 12),
                    _buildLegendItem('Pulse', const Color(0xFF10B981)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Latest values display
            if (latestReading != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildValueDisplay('${latestReading.systolic}', 'Systolic',
                      const Color(0xFF3B82F6)),
                  _buildValueDisplay('${latestReading.diastolic}', 'Diastolic',
                      const Color(0xFFF59E0B)),
                  if (latestReading.pulse != null)
                    _buildValueDisplay('${latestReading.pulse}', 'Pulse',
                        const Color(0xFF10B981)),
                ],
              ),
              const SizedBox(height: 20),
            ],

            // Line chart
            _buildBarChart(latestReading),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildValueDisplay(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildBarChart(BloodPressureReading? reading) {
    return Container(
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
                Text('110',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text('100',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text('90',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text('80',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text('70',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text('60',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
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
                  ...List.generate(6, (index) {
                    return Positioned(
                      top: (index * (170 / 5)),
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 1,
                        color: Colors.grey[200],
                      ),
                    );
                  }),

                  // Bar if reading exists
                  if (reading != null)
                    Positioned(
                      bottom: 0,
                      left: 50,
                      child: Container(
                        width: 40,
                        height: _calculateBarHeight(
                            reading.diastolic, reading.systolic),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7DC383),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // X-axis date
          if (reading != null)
            Positioned(
              bottom: 0,
              left: 60,
              child: Text(
                DateFormat('M.dd').format(reading.timestamp),
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ),
        ],
      ),
    );
  }

  double _calculateBarHeight(int diastolic, int systolic) {
    // Calculate height based on systolic value (60-110 range)
    final normalizedSystolic = (systolic - 60) / 50;
    return (normalizedSystolic * 170).clamp(0, 170);
  }

  Widget _buildResultCard(BloodPressureReading reading) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Green indicator line
            Container(
              width: 4,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF7DC383),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 16),

            // Blood pressure value
            Text(
              '${reading.systolic}/${reading.diastolic}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'mmHg',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),

            const Spacer(),

            // Status and details
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  reading.getCategory(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pulse: ${reading.pulse ?? 70} BPM',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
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

  Widget _buildAddRecordButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SoundElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BloodPressureNewRecordScreen(),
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

class BloodPressureChartPainter extends CustomPainter {
  final List<BloodPressureReading> readings;

  BloodPressureChartPainter({required this.readings});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()..style = PaintingStyle.fill;

    final width = size.width - 40; // Leave space for Y-axis labels
    final height = size.height - 40; // Leave space for X-axis labels
    final startX = 40.0;
    final startY = 20.0;

    // Draw grid lines
    _drawGridLines(canvas, size, startX, startY, width, height);

    // Draw Y-axis labels
    _drawYAxisLabels(canvas, startX, startY, height);

    // Draw X-axis labels
    _drawXAxisLabels(canvas, startX, startY, width, height);

    if (readings.isEmpty) return;

    // Sort readings by timestamp
    final sortedReadings = readings.toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Take last 7 readings for better visualization
    final recentReadings = sortedReadings.length > 7
        ? sortedReadings.sublist(sortedReadings.length - 7)
        : sortedReadings;

    if (recentReadings.length < 2) {
      // Draw single point if only one reading
      _drawSinglePoint(
          canvas, recentReadings[0], startX + width / 2, startY, height);
      return;
    }

    // Calculate positions for each reading
    final systolicPositions = <Offset>[];
    final diastolicPositions = <Offset>[];
    final pulsePositions = <Offset>[];

    for (int i = 0; i < recentReadings.length; i++) {
      final reading = recentReadings[i];
      final x = startX + (i * width / (recentReadings.length - 1));

      // Systolic line (blue)
      final systolicY = startY + height - (reading.systolic / 160 * height);
      systolicPositions.add(Offset(x, systolicY));

      // Diastolic line (orange)
      final diastolicY = startY + height - (reading.diastolic / 160 * height);
      diastolicPositions.add(Offset(x, diastolicY));

      // Pulse line (green) - if available
      if (reading.pulse != null) {
        final pulseY = startY + height - (reading.pulse! / 160 * height);
        pulsePositions.add(Offset(x, pulseY));
      }
    }

    // Draw systolic line (blue)
    _drawLine(
        canvas, systolicPositions, const Color(0xFF3B82F6), paint, fillPaint);

    // Draw diastolic line (orange)
    _drawLine(
        canvas, diastolicPositions, const Color(0xFFF59E0B), paint, fillPaint);

    // Draw pulse line (green) - if available
    if (pulsePositions.isNotEmpty) {
      _drawLine(
          canvas, pulsePositions, const Color(0xFF10B981), paint, fillPaint);
    }
  }

  void _drawGridLines(Canvas canvas, Size size, double startX, double startY,
      double width, double height) {
    final gridPaint = Paint()
      ..color = Colors.grey[200]!
      ..strokeWidth = 0.5;

    // Horizontal grid lines
    for (int i = 0; i <= 8; i++) {
      final y = startY + (i * height / 8);
      canvas.drawLine(
        Offset(startX, y),
        Offset(startX + width, y),
        gridPaint,
      );
    }

    // Vertical grid lines
    for (int i = 0; i <= 6; i++) {
      final x = startX + (i * width / 6);
      canvas.drawLine(
        Offset(x, startY),
        Offset(x, startY + height),
        gridPaint,
      );
    }
  }

  void _drawYAxisLabels(
      Canvas canvas, double startX, double startY, double height) {
    final textPainter = TextPainter(textDirection: ui.TextDirection.ltr);

    for (int i = 0; i <= 8; i++) {
      final value = 160 - (i * 20); // 160, 140, 120, 100, 80, 60, 40, 20, 0
      final y = startY + (i * height / 8);

      textPainter.text = TextSpan(
        text: value.toString(),
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 10,
        ),
      );
      textPainter.layout();
      textPainter.paint(
          canvas, Offset(startX - 25, y - textPainter.height / 2));
    }
  }

  void _drawXAxisLabels(Canvas canvas, double startX, double startY,
      double width, double height) {
    if (readings.isEmpty) return;

    final textPainter = TextPainter(textDirection: ui.TextDirection.ltr);
    final sortedReadings = readings.toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final recentReadings = sortedReadings.length > 7
        ? sortedReadings.sublist(sortedReadings.length - 7)
        : sortedReadings;

    for (int i = 0; i < recentReadings.length; i++) {
      final reading = recentReadings[i];
      final x = startX + (i * width / (recentReadings.length - 1));

      // Format date as MM/dd
      final dateText =
          '${reading.timestamp.month.toString().padLeft(2, '0')}/${reading.timestamp.day.toString().padLeft(2, '0')}';

      textPainter.text = TextSpan(
        text: dateText,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 10,
        ),
      );
      textPainter.layout();
      textPainter.paint(
          canvas, Offset(x - textPainter.width / 2, startY + height + 5));
    }
  }

  void _drawLine(Canvas canvas, List<Offset> points, Color color,
      Paint linePaint, Paint circlePaint) {
    if (points.length < 2) return;

    // Draw line
    linePaint.color = color;
    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, linePaint);

    // Draw points
    circlePaint.color = color;
    for (final point in points) {
      canvas.drawCircle(point, 4, circlePaint);

      // Draw white center
      circlePaint.color = Colors.white;
      canvas.drawCircle(point, 2, circlePaint);
      circlePaint.color = color;
    }
  }

  void _drawSinglePoint(Canvas canvas, BloodPressureReading reading, double x,
      double startY, double height) {
    final circlePaint = Paint()..style = PaintingStyle.fill;

    // Draw systolic point
    final systolicY = startY + height - (reading.systolic / 160 * height);
    circlePaint.color = const Color(0xFF3B82F6);
    canvas.drawCircle(Offset(x, systolicY), 4, circlePaint);
    circlePaint.color = Colors.white;
    canvas.drawCircle(Offset(x, systolicY), 2, circlePaint);

    // Draw diastolic point
    final diastolicY = startY + height - (reading.diastolic / 160 * height);
    circlePaint.color = const Color(0xFFF59E0B);
    canvas.drawCircle(Offset(x, diastolicY), 4, circlePaint);
    circlePaint.color = Colors.white;
    canvas.drawCircle(Offset(x, diastolicY), 2, circlePaint);

    // Draw pulse point if available
    if (reading.pulse != null) {
      final pulseY = startY + height - (reading.pulse! / 160 * height);
      circlePaint.color = const Color(0xFF10B981);
      canvas.drawCircle(Offset(x, pulseY), 4, circlePaint);
      circlePaint.color = Colors.white;
      canvas.drawCircle(Offset(x, pulseY), 2, circlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
