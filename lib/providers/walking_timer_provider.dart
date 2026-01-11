import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

class WalkingTimerProvider extends ChangeNotifier {
  Duration _target = const Duration(minutes: 30);
  Duration _remaining = const Duration(minutes: 30);
  bool _isRunning = false;
  Timer? _timer;

  int _targetSteps = 5000;
  int _startSteps = 0;
  int _currentSteps = 0;
  bool _timeGoalReached = false;
  bool _stepsGoalReached = false;

  final _audioPlayer = AudioPlayer();

  WalkingTimerProvider() {
    _loadFromPrefs();
  }

  Duration get target => _target;
  Duration get remaining => _remaining;
  bool get isRunning => _isRunning;

  int get targetSteps => _targetSteps;
  int get currentSteps => _currentSteps;
  int get stepsProgress => _currentSteps - _startSteps;
  int get remainingSteps =>
      (_targetSteps - stepsProgress).clamp(0, _targetSteps);
  bool get timeGoalReached => _timeGoalReached;
  bool get stepsGoalReached => _stepsGoalReached;

  // Legacy getters for compatibility
  int get goalMinutes => _target.inMinutes;
  int get goalSteps => _targetSteps;

  set target(Duration d) {
    _target = d;
    if (!_isRunning) {
      _remaining = d;
    }
    _saveToPrefs();
    notifyListeners();
  }

  void updateSteps(int steps) {
    _currentSteps = steps;
    if (_isRunning && !_stepsGoalReached && stepsProgress >= _targetSteps) {
      _stepsGoalReached = true;
      _playCompletionSound();
      notifyListeners();
    } else {
      notifyListeners();
    }
  }

  Future<void> setTargetSteps(int steps) async {
    _targetSteps = steps;
    await _saveToPrefs();
    notifyListeners();
  }

  void start(int currentSteps) {
    if (_isRunning) return;
    _isRunning = true;
    _startSteps = currentSteps;
    _currentSteps = currentSteps;
    _timeGoalReached = false;
    _stepsGoalReached = false;

    // If remaining is zero, reset to target
    if (_remaining.inSeconds <= 0) {
      _remaining = _target;
    }
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining.inSeconds <= 1) {
        _remaining = Duration.zero;
        _timeGoalReached = true;
        _playCompletionSound();
        stop();
      } else {
        _remaining = Duration(seconds: _remaining.inSeconds - 1);
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void pause() {
    if (!_isRunning) return;
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void resume() {
    if (_isRunning) return;
    if (_remaining.inSeconds <= 0) {
      _remaining = _target;
    }
    _isRunning = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining.inSeconds <= 1) {
        _remaining = Duration.zero;
        _timeGoalReached = true;
        _playCompletionSound();
        stop();
      } else {
        _remaining = Duration(seconds: _remaining.inSeconds - 1);
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void reset() {
    stop();
    _remaining = _target;
    _startSteps = 0;
    _currentSteps = 0;
    _timeGoalReached = false;
    _stepsGoalReached = false;
    notifyListeners();
  }

  Future<void> _playCompletionSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/success.mp3'));
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  String get remainingFormatted {
    final h = _remaining.inHours;
    final m = _remaining.inMinutes.remainder(60);
    final s = _remaining.inSeconds.remainder(60);
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final seconds = prefs.getInt('walking_timer_target_seconds');
    final steps = prefs.getInt('walking_timer_target_steps');
    if (seconds != null) {
      _target = Duration(seconds: seconds);
      _remaining = _target;
    }
    if (steps != null) {
      _targetSteps = steps;
    }
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('walking_timer_target_seconds', _target.inSeconds);
    await prefs.setInt('walking_timer_target_steps', _targetSteps);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
