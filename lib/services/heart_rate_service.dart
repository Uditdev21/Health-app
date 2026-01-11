import 'package:flutter/foundation.dart';

class HeartRateReading {
  final int beatsPerMinute;
  final DateTime timestamp;
  final String note;

  HeartRateReading({
    required this.beatsPerMinute,
    required this.timestamp,
    this.note = '',
  });
}

class HeartRateService extends ChangeNotifier {
  final List<HeartRateReading> _readings = [];

  List<HeartRateReading> get readings => List.unmodifiable(_readings);

  void addReading(int beatsPerMinute, {String note = ''}) {
    _readings.add(HeartRateReading(
      beatsPerMinute: beatsPerMinute,
      timestamp: DateTime.now(),
      note: note,
    ));
    notifyListeners();
  }

  void clearReadings() {
    _readings.clear();
    notifyListeners();
  }

  int? get latestReading {
    if (_readings.isEmpty) return null;
    return _readings.last.beatsPerMinute;
  }

  List<HeartRateReading> getReadingsForToday() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _readings.where((reading) {
      final readingDate = DateTime(reading.timestamp.year,
          reading.timestamp.month, reading.timestamp.day);
      return readingDate.isAtSameMomentAs(today);
    }).toList();
  }
}
