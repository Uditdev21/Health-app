import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health/models/step_counter.dart';
import 'package:health/screens/timer_screen.dart';
import 'package:health/widgets/sound_buttons.dart';
import 'package:health/widgets/custom_notification.dart';

class StepCounterScreen extends StatelessWidget {
  const StepCounterScreen({super.key});

  void _retryInitialization(BuildContext context) async {
    final stepProvider =
        Provider.of<StepCounterProvider>(context, listen: false);
    try {
      await stepProvider.initializePedometer();
      if (context.mounted) {
        CustomNotification.show(
          context,
          message: 'Step counter initialized successfully!',
          type: NotificationType.success,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      if (context.mounted) {
        CustomNotification.show(
          context,
          message: 'Failed: ${e.toString()}',
          type: NotificationType.error,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Consumer<StepCounterProvider>(
                  builder: (context, stepProvider, child) {
                    return Column(
                      children: [
                        // Daily Steps Title
                        _buildDailyStepsTitle(),
                        const SizedBox(height: 8),

                        // Progress Text
                        _buildProgressText(context, stepProvider),
                        const SizedBox(height: 32),

                        // Large Circular Progress
                        _buildCircularProgress(stepProvider),
                        const SizedBox(height: 32),

                        // Stats Cards Row
                        _buildStatsCards(stepProvider),
                        const SizedBox(height: 24),

                        // Chart Card
                        _buildChartCard(stepProvider),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SoundIconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          Row(
            children: [
              SoundIconButton(
                icon: const Icon(Icons.timer_outlined, color: Colors.black),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TimerScreen(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Consumer<StepCounterProvider>(
                builder: (context, stepProvider, child) {
                  return SoundIconButton(
                    icon: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C3AED),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Insight',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    onPressed: () => _showGoalDialog(context, stepProvider),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyStepsTitle() {
    return const Text(
      'DAILY STEPS',
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFF9CA3AF),
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildProgressText(
      BuildContext context, StepCounterProvider stepProvider) {
    final percentage = (stepProvider.progressPercentage * 100).toInt();
    return Column(
      children: [
        Text(
          'You have walked\n$percentage% of your goal',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        // Debug status indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: stepProvider.isInitialized
                ? Colors.green.withOpacity(0.1)
                : Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: stepProvider.isInitialized ? Colors.green : Colors.orange,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Status: ${stepProvider.status}',
                style: TextStyle(
                  fontSize: 12,
                  color: stepProvider.isInitialized
                      ? Colors.green.shade700
                      : Colors.orange.shade700,
                ),
              ),
              if (!stepProvider.isInitialized) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _retryInitialization(context),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.refresh,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCircularProgress(StepCounterProvider stepProvider) {
    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          SizedBox(
            width: 240,
            height: 240,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 20,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(
                const Color(0xFF7C3AED).withOpacity(0.1),
              ),
            ),
          ),
          // Progress circle
          SizedBox(
            width: 240,
            height: 240,
            child: CircularProgressIndicator(
              value: stepProvider.progressPercentage,
              strokeWidth: 20,
              backgroundColor: Colors.transparent,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF7C3AED)),
              strokeCap: StrokeCap.round,
            ),
          ),
          // Center content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.directions_walk,
                size: 40,
                color: Color(0xFF7C3AED),
              ),
              const SizedBox(height: 8),
              Text(
                stepProvider.currentSteps.toString().replaceAllMapped(
                      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                      (Match m) => '${m[1]},',
                    ),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                '/ ${stepProvider.dailyStepGoal.toString().replaceAllMapped(
                      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                      (Match m) => '${m[1]},',
                    )}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(StepCounterProvider stepProvider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.local_fire_department,
            iconColor: const Color(0xFF06B6D4),
            value: '${(stepProvider.currentSteps * 0.04).toInt()}',
            label: 'kcal',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.access_time,
            iconColor: const Color(0xFF8B5CF6),
            value: '${(stepProvider.currentSteps * 0.01).toInt()}',
            label: 'mins',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.straighten,
            iconColor: const Color(0xFF10B981),
            value: '${(stepProvider.currentSteps * 0.0008).toStringAsFixed(1)}',
            label: 'km',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(StepCounterProvider stepProvider) {
    return InteractiveStepChart(stepProvider: stepProvider);
  }

  void _showGoalDialog(BuildContext context, StepCounterProvider stepProvider) {
    final controller =
        TextEditingController(text: stepProvider.dailyStepGoal.toString());
    int selectedGoal = stepProvider.dailyStepGoal;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header with icon
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Icon(
                          Icons.flag,
                          color: Color(0xFF4CAF50),
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title
                      const Text(
                        'Set Your Daily Goal',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Subtitle
                      Text(
                        'Choose a daily step target that motivates you',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Current goal display
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF4CAF50).withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.directions_walk,
                              color: Color(0xFF4CAF50),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$selectedGoal steps',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4CAF50),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Quick preset buttons
                      const Text(
                        'Quick Presets',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildPresetButton(5000, selectedGoal, (value) {
                            setState(() {
                              selectedGoal = value;
                              controller.text = value.toString();
                            });
                          }),
                          _buildPresetButton(8000, selectedGoal, (value) {
                            setState(() {
                              selectedGoal = value;
                              controller.text = value.toString();
                            });
                          }),
                          _buildPresetButton(10000, selectedGoal, (value) {
                            setState(() {
                              selectedGoal = value;
                              controller.text = value.toString();
                            });
                          }),
                          _buildPresetButton(12000, selectedGoal, (value) {
                            setState(() {
                              selectedGoal = value;
                              controller.text = value.toString();
                            });
                          }),
                          _buildPresetButton(15000, selectedGoal, (value) {
                            setState(() {
                              selectedGoal = value;
                              controller.text = value.toString();
                            });
                          }),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Custom input section
                      const Text(
                        'Or Enter Custom Goal',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: controller,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter steps',
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            prefixIcon: const Icon(
                              Icons.edit,
                              color: Color(0xFF4CAF50),
                            ),
                            suffixText: 'steps',
                            suffixStyle: TextStyle(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey[300]!,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF4CAF50),
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          onChanged: (value) {
                            final newGoal = int.tryParse(value);
                            if (newGoal != null) {
                              setState(() {
                                selectedGoal = newGoal;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: SoundTextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: SoundElevatedButton(
                              onPressed: () {
                                final newGoal = int.tryParse(controller.text);
                                if (newGoal != null && newGoal > 0) {
                                  stepProvider.setDailyGoal(newGoal);
                                  Navigator.pop(context);

                                  // Show success snackbar
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          const Icon(Icons.check_circle,
                                              color: Colors.white),
                                          const SizedBox(width: 8),
                                          Text(
                                              'Goal set to ${newGoal.toString()} steps!'),
                                        ],
                                      ),
                                      backgroundColor: const Color(0xFF4CAF50),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4CAF50),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Set Goal',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPresetButton(int value, int selectedGoal, Function(int) onTap) {
    final isSelected = value == selectedGoal;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7C3AED) : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${value ~/ 1000}K',
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// Interactive Chart Widget
class InteractiveStepChart extends StatefulWidget {
  final StepCounterProvider stepProvider;

  const InteractiveStepChart({super.key, required this.stepProvider});

  @override
  State<InteractiveStepChart> createState() => _InteractiveStepChartState();
}

class _InteractiveStepChartState extends State<InteractiveStepChart> {
  int? selectedIndex;
  String selectedPeriod = 'WEEK';

  @override
  Widget build(BuildContext context) {
    final weeklyData = widget.stepProvider.getWeeklyData();
    final totalSteps = weeklyData.fold<int>(0, (sum, data) => sum + data.steps);
    final avgSteps =
        weeklyData.isNotEmpty ? (totalSteps / weeklyData.length).round() : 0;
    final maxSteps = weeklyData.isNotEmpty
        ? weeklyData.reduce((a, b) => a.steps > b.steps ? a : b).steps
        : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C3AED), Color(0xFF6366F1)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title
          const Text(
            'Weekly Progress',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Statistics row
          Row(
            children: [
              _buildStatChip('Avg', '${(avgSteps / 1000).toStringAsFixed(1)}K'),
              const SizedBox(width: 8),
              _buildStatChip(
                  'Best', '${(maxSteps / 1000).toStringAsFixed(1)}K'),
              const SizedBox(width: 8),
              _buildStatChip(
                  'Total', '${(totalSteps / 1000).toStringAsFixed(1)}K'),
            ],
          ),
          const SizedBox(height: 20),

          // Interactive Chart
          GestureDetector(
            onTapDown: (details) => _handleTap(details, weeklyData),
            onTapUp: (_) => setState(() => selectedIndex = null),
            onTapCancel: () => setState(() => selectedIndex = null),
            child: SizedBox(
              height: 180,
              child: Stack(
                children: [
                  // Chart
                  CustomPaint(
                    size: const Size(double.infinity, 180),
                    painter: InteractiveStepsChartPainter(
                      weeklyData: weeklyData,
                      maxValue: widget.stepProvider.dailyStepGoal * 1.2,
                      selectedIndex: selectedIndex,
                      goalLine: widget.stepProvider.dailyStepGoal.toDouble(),
                    ),
                  ),

                  // Tooltip overlay
                  if (selectedIndex != null &&
                      selectedIndex! < weeklyData.length)
                    _buildTooltip(weeklyData[selectedIndex!]),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Day labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _buildDayLabels(weeklyData),
          ),

          const SizedBox(height: 16),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(Colors.white, 'Steps'),
              const SizedBox(width: 16),
              _buildLegendItem(Colors.yellow.withOpacity(0.8), 'Goal'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildDayLabels(List<StepData> weeklyData) {
    return weeklyData.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      final isToday = index == weeklyData.length - 1;
      final dayName = [
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun'
      ][data.date.weekday - 1];

      return Text(
        dayName,
        style: TextStyle(
          color: isToday ? Colors.white : Colors.white70,
          fontSize: 11,
          fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
        ),
      );
    }).toList();
  }

  Widget _buildTooltip(StepData data) {
    return Positioned(
      top: 10,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${data.steps.toString().replaceAllMapped(
                      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                      (Match m) => '${m[1]},',
                    )} steps',
                style: const TextStyle(
                  color: Color(0xFF7C3AED),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${[
                  'Mon',
                  'Tue',
                  'Wed',
                  'Thu',
                  'Fri',
                  'Sat',
                  'Sun'
                ][data.date.weekday - 1]}, ${data.date.day}/${data.date.month}',
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${((data.steps / data.goal) * 100).toInt()}% of goal',
                style: TextStyle(
                  color: data.steps >= data.goal ? Colors.green : Colors.orange,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleTap(TapDownDetails details, List<StepData> weeklyData) {
    if (weeklyData.isEmpty) return;

    final RenderBox box = context.findRenderObject() as RenderBox;
    final localPosition = details.localPosition;

    // Calculate which bar was tapped
    final chartWidth = box.size.width;
    final spacing = chartWidth / weeklyData.length;
    final tappedIndex = (localPosition.dx / spacing).floor();

    if (tappedIndex >= 0 && tappedIndex < weeklyData.length) {
      setState(() {
        selectedIndex = tappedIndex;
      });

      // Auto-hide tooltip after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && selectedIndex == tappedIndex) {
          setState(() => selectedIndex = null);
        }
      });
    }
  }
}

// Enhanced Chart Painter with goal line and better visuals
class InteractiveStepsChartPainter extends CustomPainter {
  final List<StepData> weeklyData;
  final double maxValue;
  final int? selectedIndex;
  final double goalLine;

  InteractiveStepsChartPainter({
    required this.weeklyData,
    required this.maxValue,
    this.selectedIndex,
    required this.goalLine,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (weeklyData.isEmpty) return;

    final spacing = size.width / weeklyData.length;

    // Draw goal line
    final goalY = size.height - ((goalLine / maxValue) * size.height);
    final goalPaint = Paint()
      ..color = Colors.yellow.withOpacity(0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw dashed goal line
    _drawDashedLine(
        canvas, Offset(0, goalY), Offset(size.width, goalY), goalPaint);

    // Draw bars with gradient
    for (int i = 0; i < weeklyData.length; i++) {
      final x = (i * spacing) + (spacing / 2);
      final normalizedValue = weeklyData[i].steps / maxValue;
      final barHeight = normalizedValue * size.height;
      final y = size.height - barHeight;

      final barWidth = spacing * 0.6;
      final isSelected = selectedIndex == i;
      final isToday = i == weeklyData.length - 1;

      // Bar background
      final barPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isSelected
              ? [Colors.white, Colors.white.withOpacity(0.9)]
              : isToday
                  ? [
                      Colors.yellow.withOpacity(0.9),
                      Colors.yellow.withOpacity(0.7)
                    ]
                  : [
                      Colors.white.withOpacity(0.7),
                      Colors.white.withOpacity(0.5)
                    ],
        ).createShader(Rect.fromLTWH(x - barWidth / 2, y, barWidth, barHeight))
        ..style = PaintingStyle.fill;

      // Draw rounded bar
      final barRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x - barWidth / 2, y, barWidth, barHeight),
        const Radius.circular(6),
      );
      canvas.drawRRect(barRect, barPaint);

      // Draw value label above bar if selected or today
      if (isSelected || isToday) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: '${(weeklyData[i].steps / 1000).toStringAsFixed(1)}K',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(x - textPainter.width / 2, y - 16),
        );
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 3.0;
    double distance = (end - start).distance;
    double dashCount = (distance / (dashWidth + dashSpace)).floor().toDouble();

    for (int i = 0; i < dashCount; i++) {
      double startX = start.dx +
          (end.dx - start.dx) * (i * (dashWidth + dashSpace)) / distance;
      double startY = start.dy +
          (end.dy - start.dy) * (i * (dashWidth + dashSpace)) / distance;
      double endX = start.dx +
          (end.dx - start.dx) *
              ((i * (dashWidth + dashSpace)) + dashWidth) /
              distance;
      double endY = start.dy +
          (end.dy - start.dy) *
              ((i * (dashWidth + dashSpace)) + dashWidth) /
              distance;

      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }
  }

  @override
  bool shouldRepaint(covariant InteractiveStepsChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.weeklyData != weeklyData;
  }
}

class StepsChartPainter extends CustomPainter {
  final List<StepData> weeklyData;
  final double maxValue;

  StepsChartPainter({required this.weeklyData, required this.maxValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.3),
          Colors.white.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    if (weeklyData.isEmpty) return;

    final path = Path();
    final fillPath = Path();
    final spacing = size.width / (weeklyData.length - 1);

    // Draw line and dots
    for (int i = 0; i < weeklyData.length; i++) {
      final x = i * spacing;
      final normalizedValue = weeklyData[i].steps / maxValue;
      final y = size.height - (normalizedValue * size.height);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      // Draw dot
      canvas.drawCircle(Offset(x, y), 5, dotPaint);

      // Highlight current day
      if (i == weeklyData.length - 1) {
        canvas.drawCircle(
          Offset(x, y),
          8,
          Paint()..color = Colors.yellow.withOpacity(0.8),
        );
      }
    }

    // Complete fill path
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // Draw fill and line
    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
