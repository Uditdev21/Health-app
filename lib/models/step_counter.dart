import 'package:flutter/material.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StepData {
  final DateTime date;
  final int steps;
  final int goal;

  StepData({
    required this.date,
    required this.steps,
    required this.goal,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'steps': steps,
      'goal': goal,
    };
  }

  factory StepData.fromJson(Map<String, dynamic> json) {
    return StepData(
      date: DateTime.parse(json['date']),
      steps: json['steps'],
      goal: json['goal'],
    );
  }
}

class StepCounterProvider extends ChangeNotifier {
  int _currentSteps = 0;
  int _dailyStepGoal = 10000;
  int _todayBaseSteps = 0;
  int _deviceTotalSteps = 0;
  String _todayKey = '';
  Map<String, StepData> _stepHistory = {};
  StreamSubscription<StepCount>? _stepCountStream;
  StreamSubscription<PedestrianStatus>? _pedestrianStatusStream;
  String _status = 'not initialized';
  bool _isInitialized = false;
  bool _isAvailable = true;

  int get currentSteps => _currentSteps;
  int get dailyStepGoal => _dailyStepGoal;
  Map<String, StepData> get stepHistory => _stepHistory;
  String get status => _status;
  bool get isInitialized => _isInitialized;
  bool get isAvailable => _isAvailable;

  double get progressPercentage => _dailyStepGoal > 0
      ? (_currentSteps / _dailyStepGoal).clamp(0.0, 1.0)
      : 0.0;

  bool get goalAchieved => _currentSteps >= _dailyStepGoal;

  int get remainingSteps =>
      _dailyStepGoal > _currentSteps ? _dailyStepGoal - _currentSteps : 0;

  StepCounterProvider() {
    _todayKey = _getTodayKey();
    _loadStoredData();
  }

  String _getTodayKey() {
    final today = DateTime.now();
    return '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
  }

  Future<void> _loadStoredData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load today's base steps
      _todayBaseSteps = prefs.getInt('steps_base_$_todayKey') ?? 0;
      _currentSteps = prefs.getInt('steps_current_$_todayKey') ?? 0;

      // Check if it's a new day
      final lastSavedDay = prefs.getString('last_saved_day') ?? '';
      if (lastSavedDay != _todayKey) {
        // It's a new day, reset counters
        _currentSteps = 0;
        _todayBaseSteps = 0;
        await prefs.setString('last_saved_day', _todayKey);
      }

      notifyListeners();
    } catch (e) {
      print('Error loading stored data: $e');
    }
  }

  Future<void> initializePedometer() async {
    try {
      print('Starting pedometer initialization...');
      // Check and request permissions
      await _requestPermissions();
      print('Permissions granted');

      // Start listening to step counter
      await _startListening();
      print('Listening to pedometer streams');

      _isInitialized = true;
      _status = 'initialized';
      print('Pedometer initialized successfully');
      notifyListeners();
    } catch (e) {
      print('ERROR initializing pedometer: $e');
      _status = 'Error: $e';
      _isInitialized = false;
      notifyListeners();
      rethrow; // Rethrow to allow caller to handle
    }
  }

  Future<void> _requestPermissions() async {
    print('Requesting activity recognition permission...');
    final activityPermission = await Permission.activityRecognition.request();

    print('Permission status: ${activityPermission.toString()}');

    if (!activityPermission.isGranted) {
      _status = 'Permission denied';
      notifyListeners();
      throw Exception(
          'Activity recognition permission required. Please enable it in settings.');
    }
  }

  Future<void> _startListening() async {
    // Cancel existing streams
    await _stopListening();

    try {
      // Listen to step count stream
      _stepCountStream = Pedometer.stepCountStream.listen(
        _onStepCount,
        onError: _onStepCountError,
        cancelOnError: false,
      );

      // Listen to pedestrian status stream
      _pedestrianStatusStream = Pedometer.pedestrianStatusStream.listen(
        _onPedestrianStatusChanged,
        onError: _onPedestrianStatusError,
        cancelOnError: false,
      );

      print('Started listening to pedometer streams');
    } catch (e) {
      print('Error starting pedometer streams: $e');
      throw e;
    }
  }

  Future<void> _stopListening() async {
    await _stepCountStream?.cancel();
    await _pedestrianStatusStream?.cancel();
    _stepCountStream = null;
    _pedestrianStatusStream = null;
  }

  void _onStepCount(StepCount event) async {
    try {
      print('Step count received: ${event.steps}');
      _deviceTotalSteps = event.steps;

      // Check if it's a new day
      final currentDayKey = _getTodayKey();
      if (currentDayKey != _todayKey) {
        // New day detected
        _todayKey = currentDayKey;
        _todayBaseSteps = event.steps;
        _currentSteps = 0;
        await _saveToStorage();
      } else {
        // Same day, calculate steps
        if (_todayBaseSteps == 0) {
          // First time today, set base
          _todayBaseSteps = event.steps;
          await _saveToStorage();
        }

        // Calculate today's steps
        final newStepCount = event.steps - _todayBaseSteps;
        if (newStepCount >= 0) {
          _currentSteps = newStepCount;
          await _saveToStorage();
        }
      }

      print('Current steps: $_currentSteps');
      notifyListeners();
    } catch (e) {
      print('Error processing step count: $e');
    }
  }

  void _startMockStepGenerator() {
    print('⚙️ Starting mock step generator (for emulator)...');
    _isAvailable = false;

    // Simulate 1 step every 2 seconds
    Stream.periodic(const Duration(seconds: 2), (count) => count + 1)
        .listen((mockStep) async {
      _currentSteps = mockStep;
      _status = 'Mock counting';
      await _saveToStorage();
      notifyListeners();
    });
  }

  void _onStepCountError(error) {
    print('Step Count Error: $error');

    if (error.toString().contains('not available')) {
      _status = 'Using mock step data (emulator)';
      _startMockStepGenerator();
    } else {
      _status = 'Step counting unavailable: $error';
    }

    notifyListeners();
  }

  void _onPedestrianStatusChanged(PedestrianStatus event) {
    print('Pedestrian status: ${event.status}');
    _status = event.status;
    notifyListeners();
  }

  void _onPedestrianStatusError(error) {
    print('Pedestrian Status Error: $error');
    _status = 'Status unavailable';
    notifyListeners();
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('steps_base_$_todayKey', _todayBaseSteps);
      await prefs.setInt('steps_current_$_todayKey', _currentSteps);
      await prefs.setString('last_saved_day', _todayKey);

      // Save to step history
      _stepHistory[_todayKey] = StepData(
        date: DateTime.now(),
        steps: _currentSteps,
        goal: _dailyStepGoal,
      );
    } catch (e) {
      print('Error saving to storage: $e');
    }
  }

  void setDailyGoal(int goal) {
    _dailyStepGoal = goal;
    _saveToStorage();
    notifyListeners();
  }

  void resetDailySteps() async {
    _currentSteps = 0;
    _todayBaseSteps = _deviceTotalSteps;
    await _saveToStorage();
    notifyListeners();
  }

  void checkNewDay() {
    final currentDayKey = _getTodayKey();
    if (currentDayKey != _todayKey) {
      _todayKey = currentDayKey;
      _currentSteps = 0;
      _todayBaseSteps = 0;
      _saveToStorage();
      notifyListeners();
    }
  }

  List<StepData> getWeeklyData() {
    final now = DateTime.now();
    final weekData = <StepData>[];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      if (_stepHistory.containsKey(key)) {
        weekData.add(_stepHistory[key]!);
      } else {
        weekData.add(StepData(
          date: date,
          steps: 0,
          goal: _dailyStepGoal,
        ));
      }
    }

    return weekData;
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }
}
