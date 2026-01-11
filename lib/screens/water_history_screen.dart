import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';
import 'package:health/models/water_intake.dart';
import 'package:health/screens/water_reminder_settings_screen.dart';
import 'package:health/screens/water_detailed_history_screen.dart';
import 'package:health/widgets/sound_buttons.dart';

class WaterHistoryScreen extends StatelessWidget {
  const WaterHistoryScreen({super.key});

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
                          'Water Reminder',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SoundIconButton(
                        icon: const Icon(Icons.water_drop, color: Colors.white),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Scrollable Content
            Expanded(
              child: Container(
                color: Colors.transparent,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Consumer<WaterIntakeProvider>(
                    builder: (context, waterProvider, child) {
                      return Column(
                        children: [
                          // Detail Card
                          _buildDetailCard(waterProvider),
                          const SizedBox(height: 16),

                          // All History Card
                          _buildAllHistoryCard(),
                          const SizedBox(height: 16),

                          // Reminder Card
                          _buildReminderCard(context),
                          const SizedBox(height: 24),

                          // Bottom Drink Button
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

  Widget _buildDetailCard(WaterIntakeProvider waterProvider) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 16),

            // Total and Goal Row
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF48BB78).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4A5568),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${waterProvider.todayTotalIntake.toInt()}ml',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF48BB78).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Goal',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4A5568),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${waterProvider.dailyGoal.toInt()}ml',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Chart Section
            SizedBox(
              height: 250, // Increased height to accommodate labels
              child: Padding(
                padding: const EdgeInsets.only(
                    bottom: 20), // Add bottom padding for labels
                child: _buildChart(waterProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(WaterIntakeProvider waterProvider) {
    final now = DateTime.now();
    final dates = [
      now.subtract(const Duration(days: 3)),
      now.subtract(const Duration(days: 2)),
      now.subtract(const Duration(days: 1)),
      now,
    ];

    final dateLabels = dates.map((date) {
      if (date.day == now.day) return 'Today';
      return '${date.month}/${date.day}';
    }).toList();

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
                Text('2400', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                Text('1920', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                Text('1440', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                Text('960', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                Text('480', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                Text('0', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
              ],
            ),
          ),

          // Chart area
          Positioned(
            left: 40,
            right: 0,
            top: 0,
            bottom: 30,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: WaterChartPainter(
                  waterProvider: waterProvider,
                  dates: dates,
                ),
              ),
            ),
          ),

          // X-axis labels
          Positioned(
            bottom: 0,
            left: 40,
            right: 0,
            child: Row(
              children: dateLabels.asMap().entries.map((entry) {
                return Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.value,
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        Icons.local_drink,
                        size: 12,
                        color: Colors.grey[400],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllHistoryCard() {
    return Builder(
      builder: (context) {
        return SoundGestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const WaterDetailedHistoryScreen(),
              ),
            );
          },
          child: Card(
            elevation: 6, // Increased elevation for highlighting
            shadowColor:
                const Color(0xFF48BB78).withOpacity(0.3), // Green shadow
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF48BB78).withOpacity(0.1),
                    const Color(0xFF48BB78).withOpacity(0.05),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFF48BB78).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.history,
                      color: const Color(0xFF48BB78),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'All History',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: const Color(0xFF48BB78),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReminderCard(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reminder',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Schedule smart alarms for health',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SoundElevatedButton(
                    onPressed: () {
                      // Navigate to reminder settings screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const WaterReminderSettingsScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF48BB78),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Add Reminder >'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF48BB78).withOpacity(0.1),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Icon(
                Icons.alarm,
                size: 40,
                color: Color(0xFF48BB78),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrinkButton(
      BuildContext context, WaterIntakeProvider waterProvider) {
    return SizedBox(
      width: double.infinity,
      child: SoundElevatedButton(
        onPressed: () {
          final intake = WaterIntake(
            timestamp: DateTime.now(),
            amountInML: 200,
            drinkType: DrinkType.water,
          );

          waterProvider.addWaterIntake(intake);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Added 200ml water!'),
              backgroundColor: Color(0xFF48BB78),
              duration: Duration(seconds: 2),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF48BB78),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 2,
        ),
        child: const Text(
          '+ Drink',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class WaterChartPainter extends CustomPainter {
  final WaterIntakeProvider waterProvider;
  final List<DateTime> dates;

  WaterChartPainter({required this.waterProvider, required this.dates});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final goalLinePaint = Paint()
      ..color = const Color(0xFF48BB78)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final width = size.width;
    final height = size.height;
    final maxY = 2400.0; // Maximum value for chart
    final barWidth = width / dates.length;

    // Draw horizontal grid lines
    for (int i = 0; i <= 5; i++) {
      final y = (i / 5) * height;
      canvas.drawLine(
        Offset(0, y),
        Offset(width, y),
        linePaint,
      );
    }

    // Draw goal line (dashed)
    final goalY = height - (waterProvider.dailyGoal / maxY) * height;
    _drawDashedLine(canvas, Offset(0, goalY), Offset(width, goalY), goalLinePaint);

    // Draw star at goal line
    _drawStar(canvas, Offset(width - 20, goalY), const Color(0xFF48BB78));

    // Draw bars
    for (int i = 0; i < dates.length; i++) {
      double value = 0;
      if (i == 3) { // Today
        value = waterProvider.todayTotalIntake;
      }
      // For other days, you can add historical data if available

      if (value > 0) {
        final barHeight = (value / maxY) * height;
        final barRect = Rect.fromLTWH(
          i * barWidth + barWidth * 0.3,
          height - barHeight,
          barWidth * 0.4,
          barHeight,
        );

        paint.color = const Color(0xFF48BB78);
        canvas.drawRRect(
          RRect.fromRectAndRadius(barRect, const Radius.circular(4)),
          paint,
        );
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 5.0;
    double distance = (end - start).distance;
    double dashCount = (distance / (dashWidth + dashSpace)).floor().toDouble();
    
    for (int i = 0; i < dashCount; i++) {
      double startX = start.dx + (end.dx - start.dx) * (i * (dashWidth + dashSpace)) / distance;
      double startY = start.dy + (end.dy - start.dy) * (i * (dashWidth + dashSpace)) / distance;
      double endX = start.dx + (end.dx - start.dx) * (i * (dashWidth + dashSpace) + dashWidth) / distance;
      double endY = start.dy + (end.dy - start.dy) * (i * (dashWidth + dashSpace) + dashWidth) / distance;
      
      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const size = 8.0;
    final path = Path();
    
    // Simple star shape
    path.moveTo(center.dx, center.dy - size);
    path.lineTo(center.dx + size * 0.3, center.dy - size * 0.3);
    path.lineTo(center.dx + size, center.dy);
    path.lineTo(center.dx + size * 0.3, center.dy + size * 0.3);
    path.lineTo(center.dx, center.dy + size);
    path.lineTo(center.dx - size * 0.3, center.dy + size * 0.3);
    path.lineTo(center.dx - size, center.dy);
    path.lineTo(center.dx - size * 0.3, center.dy - size * 0.3);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
