import 'package:intl/intl.dart';

class BmiRecord {
  final double heightCm;
  final double weightKg;
  final double bmi;
  final DateTime timestamp;

  BmiRecord({
    required this.heightCm,
    required this.weightKg,
    required this.bmi,
    required this.timestamp,
  });

  factory BmiRecord.create(
      {required double heightCm, required double weightKg}) {
    final heightM = heightCm / 100.0;
    final bmi = weightKg / (heightM * heightM);
    return BmiRecord(
      heightCm: heightCm,
      weightKg: weightKg,
      bmi: double.parse(bmi.toStringAsFixed(1)),
      timestamp: DateTime.now(),
    );
  }

  String get formattedDate => DateFormat('MMM d, h:mm a').format(timestamp);

  String get category {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 24.9) return 'Normal';
    if (bmi < 29.9) return 'Overweight';
    return 'Obese';
  }

  int get categoryColor {
    if (bmi < 18.5) return 0xFF2196F3; // Blue
    if (bmi < 24.9) return 0xFF4CAF50; // Green
    if (bmi < 29.9) return 0xFFFF9800; // Orange
    return 0xFFF44336; // Red
  }

  Map<String, dynamic> toJson() => {
        'heightCm': heightCm,
        'weightKg': weightKg,
        'bmi': bmi,
        'timestamp': timestamp.toIso8601String(),
      };

  factory BmiRecord.fromJson(Map<String, dynamic> json) => BmiRecord(
        heightCm: (json['heightCm'] as num).toDouble(),
        weightKg: (json['weightKg'] as num).toDouble(),
        bmi: (json['bmi'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
