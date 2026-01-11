import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/activity_records_provider.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Records'),
      ),
      body: const RecordActivityView(),
    );
  }
}

class RecordActivityView extends StatefulWidget {
  const RecordActivityView({super.key});

  @override
  State<RecordActivityView> createState() => _RecordActivityViewState();
}

class _RecordActivityViewState extends State<RecordActivityView> {
  final List<String> _activities = const [
    'Walking',
    'Running',
    'Cycling',
    'Swimming',
    'Yoga',
    'Workout',
  ];

  final Map<String, IconData> _activityIcons = const {
    'Walking': Icons.directions_walk,
    'Running': Icons.directions_run,
    'Cycling': Icons.pedal_bike,
    'Swimming': Icons.pool,
    'Yoga': Icons.self_improvement,
    'Workout': Icons.fitness_center,
  };

  String? _selectedActivity;
  String? _selectedMode; // 'timer' or 'stopwatch'
  Duration _duration = Duration.zero; // stopwatch elapsed
  int _timerMinutes = 30;
  Duration _timerDuration = const Duration(minutes: 30); // countdown remaining
  Timer? _timer;
  bool _isRunning = false;

  final TextEditingController _distanceController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();

  @override
  void dispose() {
    _timer?.cancel();
    _distanceController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _startTiming() {
    if (_selectedMode == null) return;
    _timer?.cancel();
    setState(() => _isRunning = true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_selectedMode == 'timer') {
          if (_timerDuration.inSeconds > 0) {
            _timerDuration -= const Duration(seconds: 1);
          } else {
            _isRunning = false;
            _timer?.cancel();
          }
        } else {
          _duration += const Duration(seconds: 1);
        }
      });
    });
  }

  void _pauseTiming() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTiming() {
    _timer?.cancel();
    setState(() {
      _duration = Duration.zero;
      _timerDuration = Duration(minutes: _timerMinutes);
      _isRunning = false;
    });
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _saveRecord(BuildContext context) async {
    final distance = double.tryParse(_distanceController.text);
    final calories = int.tryParse(_caloriesController.text);
    final elapsed = _selectedMode == 'timer'
        ? Duration(minutes: _timerMinutes) - _timerDuration
        : _duration;

    if (_selectedActivity == null || _selectedMode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick an activity and mode first.')),
      );
      return;
    }

    if (elapsed.inSeconds <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record some time before saving.')),
      );
      return;
    }

    await context.read<ActivityRecordsProvider>().addRecord(
          activityType: _selectedActivity!,
          duration: elapsed,
          distance: distance,
          calories: calories,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Activity recorded!')),
    );

    setState(() {
      _selectedActivity = null;
      _selectedMode = null;
      _duration = Duration.zero;
      _timerMinutes = 30;
      _timerDuration = const Duration(minutes: 30);
      _isRunning = false;
      _timer?.cancel();
      _distanceController.clear();
      _caloriesController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Activity', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _activities.map((activity) {
              final isSelected = _selectedActivity == activity;
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedActivity = activity;
                  _selectedMode = null;
                  _duration = Duration.zero;
                  _timerMinutes = 30;
                  _timerDuration = const Duration(minutes: 30);
                  _isRunning = false;
                  _timer?.cancel();
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(
                            colors: [
                              theme.colorScheme.primary,
                              theme.colorScheme.primary.withOpacity(0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : LinearGradient(
                            colors: [
                              theme.colorScheme.primaryContainer
                                  .withOpacity(0.9),
                              theme.colorScheme.primaryContainer,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: theme.shadowColor.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _activityIcons[activity],
                        color: isSelected
                            ? Colors.white
                            : theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        activity,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          if (_selectedActivity != null) ...[
            Text('Choose Tracking Mode', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selectedMode = 'timer';
                      _duration = Duration.zero;
                      _timerDuration = Duration(minutes: _timerMinutes);
                      _isRunning = false;
                      _timer?.cancel();
                    }),
                    child: _ModeCard(
                      isSelected: _selectedMode == 'timer',
                      icon: Icons.timer,
                      title: 'Timer',
                      subtitle: 'Countdown with alert',
                      gradientColors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withOpacity(0.85),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selectedMode = 'stopwatch';
                      _duration = Duration.zero;
                      _isRunning = false;
                      _timer?.cancel();
                    }),
                    child: _ModeCard(
                      isSelected: _selectedMode == 'stopwatch',
                      icon: Icons.schedule,
                      title: 'Stopwatch',
                      subtitle: 'Free running timer',
                      gradientColors: [
                        theme.colorScheme.secondary,
                        theme.colorScheme.secondary.withOpacity(0.85),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
          if (_selectedMode == 'timer')
            _buildTimerInterface(theme)
          else if (_selectedMode == 'stopwatch')
            _buildStopwatchInterface(theme),
        ],
      ),
    );
  }

  Widget _buildTimerInterface(ThemeData theme) {
    return Column(
      children: [
        Text('Set Time for $_selectedActivity',
            style: theme.textTheme.titleLarge),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withOpacity(0.15),
                theme.colorScheme.primary.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: theme.colorScheme.primary.withOpacity(0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withOpacity(0.08),
                blurRadius: 14,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                _formatDuration(_timerDuration),
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Countdown for $_selectedActivity',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isRunning ? _pauseTiming : _startTiming,
                      icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                      label: Text(_isRunning ? 'Pause' : 'Start'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _resetTiming,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Restart'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (!_isRunning) ...[
                const SizedBox(height: 20),
                Text('Duration: $_timerMinutes min',
                    style: theme.textTheme.bodyMedium),
                Slider(
                  min: 1,
                  max: 120,
                  value: _timerMinutes.toDouble(),
                  activeColor: theme.colorScheme.primary,
                  onChanged: (v) => setState(() {
                    _timerMinutes = v.round();
                    _timerDuration = Duration(minutes: _timerMinutes);
                  }),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildSaveSection(theme),
      ],
    );
  }

  Widget _buildStopwatchInterface(ThemeData theme) {
    return Column(
      children: [
        Text('Stopwatch for $_selectedActivity',
            style: theme.textTheme.titleLarge),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.secondary.withOpacity(0.15),
                theme.colorScheme.secondary.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: theme.colorScheme.secondary.withOpacity(0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withOpacity(0.08),
                blurRadius: 14,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                _formatDuration(_duration),
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Open stopwatch for $_selectedActivity',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isRunning ? _pauseTiming : _startTiming,
                      icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                      label: Text(_isRunning ? 'Pause' : 'Start'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _resetTiming,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Restart'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildSaveSection(theme),
      ],
    );
  }

  Widget _buildSaveSection(ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.surfaceVariant.withOpacity(0.6),
            theme.colorScheme.surfaceVariant.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assignment, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Log details',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Distance (km)', style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          TextField(
            controller: _distanceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'e.g. 3.2',
              filled: true,
              fillColor: theme.colorScheme.surface,
              prefixIcon: Icon(Icons.route, color: theme.colorScheme.primary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 12),
          Text('Calories Burned', style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          TextField(
            controller: _caloriesController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'e.g. 220',
              filled: true,
              fillColor: theme.colorScheme.surface,
              prefixIcon: Icon(Icons.local_fire_department,
                  color: theme.colorScheme.error),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.save_alt),
              label: const Text('Save Activity'),
              onPressed: () => _saveRecord(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.isSelected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
  });

  final bool isSelected;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSelected ? null : theme.colorScheme.surface.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? gradientColors.first
              : theme.colorScheme.outlineVariant,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 32,
            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isSelected
                  ? Colors.white70
                  : theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class AnalyticsView extends StatelessWidget {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ActivityRecordsProvider>(
      builder: (context, provider, child) {
        final todayStats = provider.getTodayStats();
        final weeklyStats = provider.getWeeklyStats();
        final activityStats = provider.getActivityTypeStats();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Today', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _buildStatsCard(
                context,
                activities: todayStats['count'] as int,
                duration: Duration(seconds: todayStats['totalSeconds'] as int),
                calories: todayStats['totalCalories'] as int,
              ),
              const SizedBox(height: 24),
              Text('This Week', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _buildStatsCard(
                context,
                activities: weeklyStats['count'] as int,
                duration: Duration(seconds: weeklyStats['totalSeconds'] as int),
                calories: weeklyStats['totalCalories'] as int,
              ),
              const SizedBox(height: 24),
              Text('By Activity Type',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...activityStats.entries.map((entry) {
                final type = entry.key;
                final stats = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(type,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 16)),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('${stats['count']} times',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(
                              'Duration',
                              _formatAnalyticsDuration(Duration(
                                  seconds: stats['totalSeconds'] as int)),
                            ),
                            _buildStatItem(
                                'Calories', '${stats['totalCalories']} kcal'),
                            _buildStatItem('Distance',
                                '${(stats['totalDistance'] as double).toStringAsFixed(1)} km'),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              const SizedBox(height: 24),
              Text('Recent Activities',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...provider.records.take(10).map((record) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Icon(_mapActivityToIcon(record.activityType)),
                      ),
                    ),
                    title: Text(record.activityType),
                    subtitle: Text(record.formattedDate),
                    trailing: Text(record.formattedDuration,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsCard(BuildContext context,
      {required int activities,
      required Duration duration,
      required int calories}) {
    return Row(
      children: [
        Expanded(
          child: Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Activities',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Text('$activities',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Duration',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Text(_formatAnalyticsDuration(duration),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Calories',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Text('$calories',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  String _formatAnalyticsDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }

  IconData _mapActivityToIcon(String activity) {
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
}
