import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActivityRecord {
  final String id;
  final String activityType; // e.g., 'running', 'walking', 'cycling'
  final Duration duration;
  final DateTime timestamp;
  final double? distance; // in km
  final int? calories;

  ActivityRecord({
    required this.id,
    required this.activityType,
    required this.duration,
    required this.timestamp,
    this.distance,
    this.calories,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'activityType': activityType,
        'durationSeconds': duration.inSeconds,
        'timestamp': timestamp.toIso8601String(),
        'distance': distance,
        'calories': calories,
      };

  factory ActivityRecord.fromJson(Map<String, dynamic> json) => ActivityRecord(
        id: json['id'],
        activityType: json['activityType'],
        duration: Duration(seconds: json['durationSeconds']),
        timestamp: DateTime.parse(json['timestamp']),
        distance: json['distance'] != null
            ? (json['distance'] as num).toDouble()
            : null,
        calories: json['calories'],
      );

  String get formattedDuration {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60);
    final s = duration.inSeconds.remainder(60);
    if (h > 0) {
      return '${h}h ${m}m ${s}s';
    }
    if (m > 0) {
      return '${m}m ${s}s';
    }
    return '${s}s';
  }

  String get formattedDate {
    final date = timestamp;
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class ActivityRecordsProvider extends ChangeNotifier {
  List<ActivityRecord> _records = [];

  List<ActivityRecord> get records => List.unmodifiable(_records);

  ActivityRecordsProvider() {
    _loadFromPrefs();
  }

  Future<void> addRecord({
    required String activityType,
    required Duration duration,
    double? distance,
    int? calories,
  }) async {
    final record = ActivityRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      activityType: activityType,
      duration: duration,
      timestamp: DateTime.now(),
      distance: distance,
      calories: calories,
    );
    _records.add(record);
    await _saveToPrefs();
    notifyListeners();
  }

  List<ActivityRecord> getRecordsByType(String activityType) {
    return _records.where((r) => r.activityType == activityType).toList();
  }

  List<ActivityRecord> getRecordsByDateRange(DateTime start, DateTime end) {
    return _records
        .where((r) => r.timestamp.isAfter(start) && r.timestamp.isBefore(end))
        .toList();
  }

  Map<String, int> getTodayStats() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    final todayRecords = getRecordsByDateRange(today, tomorrow);

    return {
      'count': todayRecords.length,
      'totalSeconds':
          todayRecords.fold(0, (sum, r) => sum + r.duration.inSeconds),
      'totalCalories':
          todayRecords.fold(0, (sum, r) => sum + (r.calories ?? 0)),
    };
  }

  Map<String, int> getWeeklyStats() {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));

    final weekRecords = getRecordsByDateRange(weekAgo, now);

    return {
      'count': weekRecords.length,
      'totalSeconds':
          weekRecords.fold(0, (sum, r) => sum + r.duration.inSeconds),
      'totalCalories': weekRecords.fold(0, (sum, r) => sum + (r.calories ?? 0)),
    };
  }

  Map<String, dynamic> getActivityTypeStats() {
    final stats = <String, Map<String, dynamic>>{};

    for (final record in _records) {
      if (!stats.containsKey(record.activityType)) {
        stats[record.activityType] = {
          'count': 0,
          'totalSeconds': 0,
          'totalCalories': 0,
          'totalDistance': 0.0,
        };
      }

      stats[record.activityType]!['count'] += 1;
      stats[record.activityType]!['totalSeconds'] += record.duration.inSeconds;
      stats[record.activityType]!['totalCalories'] += record.calories ?? 0;
      stats[record.activityType]!['totalDistance'] += record.distance ?? 0.0;
    }

    return stats;
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('activity_records');
    if (raw == null || raw.isEmpty) {
      _records = [];
      notifyListeners();
      return;
    }
    try {
      final List list = jsonDecode(raw);
      _records = list.map((e) => ActivityRecord.fromJson(e)).toList();
    } catch (_) {
      _records = [];
      await prefs.remove('activity_records');
    }
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_records.map((e) => e.toJson()).toList());
    await prefs.setString('activity_records', raw);
  }
}
