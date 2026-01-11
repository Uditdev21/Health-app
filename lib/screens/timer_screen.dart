import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/walking_timer_provider.dart';
import '../models/step_counter.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<WalkingTimerProvider, StepCounterProvider>(
      builder: (context, timer, stepCounter, child) {
        // Update timer with current steps when running
        if (timer.isRunning) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            timer.updateSteps(stepCounter.currentSteps);
          });
        }

        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Walking Timer'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Timer', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            timer.remainingFormatted,
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: timer.isRunning
                                  ? timer.pause
                                  : () => timer.start(stepCounter.currentSteps),
                              icon: Icon(timer.isRunning
                                  ? Icons.pause
                                  : Icons.play_arrow),
                              label: Text(timer.isRunning ? 'Pause' : 'Start'),
                            ),
                            ElevatedButton.icon(
                              onPressed: timer.reset,
                              icon: const Icon(Icons.restart_alt),
                              label: const Text('Reset'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (timer.timeGoalReached)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle, color: Colors.green),
                                SizedBox(width: 8),
                                Text('Time Goal Reached!',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        const SizedBox(height: 12),
                        Text(
                            'Target Duration: ${_formatDuration(timer.target)}'),
                        Slider(
                          min: 5,
                          max: 180,
                          divisions: 35,
                          value:
                              timer.target.inMinutes.toDouble().clamp(5, 180),
                          label: '${timer.target.inMinutes} min',
                          onChanged: (v) {
                            timer.target = Duration(minutes: v.round());
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Walking Progress', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Steps Progress',
                                style: theme.textTheme.titleMedium),
                            Text(
                              '${timer.stepsProgress} / ${timer.targetSteps}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: timer.targetSteps > 0
                              ? (timer.stepsProgress / timer.targetSteps)
                                  .clamp(0.0, 1.0)
                              : 0.0,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 8),
                        Text('Remaining: ${timer.remainingSteps} steps',
                            style: theme.textTheme.bodySmall),
                        if (timer.stepsGoalReached)
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle, color: Colors.green),
                                SizedBox(width: 8),
                                Text('Steps Goal Reached!',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        Text('Target Steps: ${timer.targetSteps}'),
                        Slider(
                          min: 500,
                          max: 20000,
                          divisions: 39,
                          value: timer.targetSteps.toDouble().clamp(500, 20000),
                          label: '${timer.targetSteps} steps',
                          onChanged: (v) {
                            timer.setTargetSteps(v.round());
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Walking Goals', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.directions_walk),
                            const SizedBox(width: 8),
                            Text(
                                'Daily Goal: ${stepCounter.dailyStepGoal} steps'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: stepCounter.progressPercentage,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Current: ${stepCounter.currentSteps} / ${stepCounter.dailyStepGoal} steps',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}
