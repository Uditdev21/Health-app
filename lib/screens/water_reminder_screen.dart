import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';
import 'package:health/models/water_intake.dart';
import 'package:health/screens/water_history_screen.dart';
import 'package:health/widgets/sound_buttons.dart';
import 'package:health/widgets/custom_notification.dart';
import 'dart:math' as math;

class WaterReminderScreen extends StatefulWidget {
  const WaterReminderScreen({super.key});

  @override
  State<WaterReminderScreen> createState() => _WaterReminderScreenState();
}

class _WaterReminderScreenState extends State<WaterReminderScreen>
    with TickerProviderStateMixin {
  bool _showTooltip = true;
  late AnimationController _tooltipController;
  late Animation<double> _tooltipAnimation;

  @override
  void initState() {
    super.initState();
    _tooltipController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _tooltipAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _tooltipController,
      curve: Curves.elasticOut,
    ));

    if (_showTooltip) {
      _tooltipController.forward();
    }
  }

  @override
  void dispose() {
    _tooltipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Soft greyish-blue background
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7FA),
        elevation: 0,
        leading: SoundIconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3748)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Water Reminder',
          style: TextStyle(
            color: Color(0xFF2D3748),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        // Remove the actions property to remove the top right icons
      ),
      body: Consumer<WaterIntakeProvider>(
        builder: (context, waterProvider, child) {
          return Column(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    // Main Display - Large amount text
                    Text(
                      '${waterProvider.todayTotalIntake.toInt()}ml',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Info Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              '🥤 Daily Goal:',
                              '${(waterProvider.dailyGoal / 1000).toStringAsFixed(1)}L',
                              hasEdit: true,
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              '🥛 Last Drink:',
                              waterProvider.todayIntakes.isNotEmpty
                                  ? waterProvider
                                      .todayIntakes.first.formattedAmount
                                  : '--ml',
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              '🔢 Number:',
                              '${waterProvider.todayIntakeCount} Cup',
                            ),
                            const SizedBox(height: 16),
                            Container(
                              height: 1,
                              color: Colors.grey[200],
                            ),
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: () {
                                // Navigate to water history screen instead
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const WaterHistoryScreen(),
                                  ),
                                );
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'History and Statistics',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D3748),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                    color: Color(0xFF718096),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Progress Section with Wave
              _buildProgressSection(waterProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool hasEdit = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF4A5568),
          ),
        ),
        Row(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D3748),
              ),
            ),
            if (hasEdit) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showGoalEditDialog(context),
                child: const Icon(
                  Icons.edit,
                  size: 16,
                  color: Color(0xFF718096),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // Add method to show goal edit dialog
  void _showGoalEditDialog(BuildContext context) {
    final waterProvider =
        Provider.of<WaterIntakeProvider>(context, listen: false);
    final controller = TextEditingController(
      text: (waterProvider.dailyGoal / 1000).toStringAsFixed(1),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Daily Goal'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Goal (Liters)',
            suffixText: 'L',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          SoundTextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          SoundElevatedButton(
            onPressed: () {
              final newGoal = double.tryParse(controller.text);
              if (newGoal != null && newGoal > 0) {
                waterProvider.updateDailyGoal(newGoal * 1000); // Convert to ML
                Navigator.pop(context);
                CustomNotification.show(
                  context,
                  message: '🎯 Goal updated to ${newGoal.toStringAsFixed(1)}L!',
                  type: NotificationType.success,
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(WaterIntakeProvider waterProvider) {
    final percentage = waterProvider.completionPercentage;

    return Container(
      height: 280,
      child: Stack(
        children: [
          // Wave background - positioned first so it's behind everything
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: Size(MediaQuery.of(context).size.width,
                  150), // Reduced height from 200 to 150
              painter: WavePainter(
                progress: percentage / 100,
                color: const Color(0xFF48BB78),
              ),
            ),
          ),

          // Progress percentage - positioned after wave so it appears on top
          Positioned(
            left: 24,
            bottom: 80, // Adjusted position due to smaller wave
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${percentage.toInt()}%',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF48BB78),
                ),
              ),
            ),
          ),

          // Stack icon with amount - positioned after wave
          Positioned(
            right: 24,
            bottom: 80, // Adjusted position due to smaller wave
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.layers,
                    color: const Color(0xFF48BB78),
                    size: 24,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '200ml',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF48BB78),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Minus button - positioned after wave
          Positioned(
            left: 80,
            bottom: 60,
            child: GestureDetector(
              onTap: () => _removeWater(waterProvider),
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.remove,
                  color: Color(0xFF48BB78),
                  size: 24,
                ),
              ),
            ),
          ),

          // Main cup with plus button - positioned last so it's on top
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Column(
              children: [
                // Tooltip
                if (_showTooltip && waterProvider.todayIntakeCount == 0)
                  AnimatedBuilder(
                    animation: _tooltipAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _tooltipAnimation.value,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBD38D),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                size: 16,
                                color: const Color(0xFF744210),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Tap Here to record\nyour first drink today!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF744210),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                // Cup with plus button
                GestureDetector(
                  onTap: () => _addWater(waterProvider),
                  child: Container(
                    width: 100,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Cup outline
                        Center(
                          child: CustomPaint(
                            size: const Size(60, 80),
                            painter: CupPainter(),
                          ),
                        ),
                        // Plus button
                        const Center(
                          child: Icon(
                            Icons.add,
                            color: Color(0xFF48BB78),
                            size: 32,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addWater(WaterIntakeProvider waterProvider) {
    setState(() {
      _showTooltip = false;
    });

    final intake = WaterIntake(
      timestamp: DateTime.now(),
      amountInML: 200,
      drinkType: DrinkType.water,
    );

    waterProvider.addWaterIntake(intake);

    CustomNotification.show(
      context,
      message: '💧 Added 200ml water!',
      type: NotificationType.success,
      duration: const Duration(seconds: 2),
    );
  }

  void _removeWater(WaterIntakeProvider waterProvider) {
    if (waterProvider.todayTotalIntake >= 200) {
      waterProvider.removeWaterIntake(200);

      CustomNotification.show(
        context,
        message: 'Removed 200ml water',
        type: NotificationType.warning,
        duration: const Duration(seconds: 2),
      );
    } else if (waterProvider.todayTotalIntake > 0) {
      // Remove remaining amount if less than 200ml
      final remainingAmount = waterProvider.todayTotalIntake;
      waterProvider.removeWaterIntake(remainingAmount);

      CustomNotification.show(
        context,
        message: 'Removed ${remainingAmount.toInt()}ml water',
        type: NotificationType.warning,
        duration: const Duration(seconds: 2),
      );
    } else {
      CustomNotification.show(
        context,
        message: 'No water intake to remove!',
        type: NotificationType.info,
        duration: const Duration(seconds: 2),
      );
    }
  }
}

class WavePainter extends CustomPainter {
  final double progress;
  final Color color;

  WavePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = 12; // Reduced from 20 to 12 for smaller wave
    final waveLength = size.width / 2;

    // Calculate fill height based on progress with better scaling
    final maxFillHeight = size.height * 0.8; // Use 80% of container height max
    final fillHeight = maxFillHeight * progress;

    // Start from bottom left
    path.moveTo(0, size.height);
    path.lineTo(0, size.height - fillHeight + waveHeight);

    // Create wave effect with smaller amplitude
    for (double x = 0; x <= size.width; x += 8) {
      // Reduced step from 10 to 8 for smoother wave
      final y = size.height -
          fillHeight +
          waveHeight * math.sin((x / waveLength) * 2 * math.pi);
      path.lineTo(x, y);
    }

    // Complete the shape
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class CupPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF48BB78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();

    // Draw cup shape
    path.moveTo(size.width * 0.2, size.height * 0.1);
    path.lineTo(size.width * 0.8, size.height * 0.1);
    path.lineTo(size.width * 0.75, size.height * 0.9);
    path.lineTo(size.width * 0.25, size.height * 0.9);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
