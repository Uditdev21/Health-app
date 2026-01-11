class BloodPressureReading {
  final String id;
  final DateTime timestamp;
  final int systolic;
  final int diastolic;
  final int? pulse;
  final String? notes;

  BloodPressureReading({
    required this.id,
    required this.timestamp,
    required this.systolic,
    required this.diastolic,
    this.pulse,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'systolic': systolic,
      'diastolic': diastolic,
      'pulse': pulse,
      'notes': notes,
    };
  }

  factory BloodPressureReading.fromJson(Map<String, dynamic> json) {
    return BloodPressureReading(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      systolic: json['systolic'],
      diastolic: json['diastolic'],
      pulse: json['pulse'],
      notes: json['notes'],
    );
  }

  // Get blood pressure category
  String getCategory() {
    if (systolic < 120 && diastolic < 80) {
      return 'Normal';
    } else if ((systolic >= 120 && systolic <= 129) && diastolic < 80) {
      return 'Elevated';
    } else if ((systolic >= 130 && systolic <= 139) ||
        (diastolic >= 80 && diastolic <= 89)) {
      return 'Hypertension Stage 1';
    } else if (systolic >= 140 || diastolic >= 90) {
      return 'Hypertension Stage 2';
    } else if (systolic > 180 || diastolic > 120) {
      return 'Hypertensive Crisis';
    }
    return 'Unknown';
  }

  // Get color based on category
  int getCategoryColor() {
    switch (getCategory()) {
      case 'Normal':
        return 0xFF4CAF50; // Green
      case 'Elevated':
        return 0xFFFFC107; // Yellow
      case 'Hypertension Stage 1':
        return 0xFFFF9800; // Orange
      case 'Hypertension Stage 2':
        return 0xFFFF5722; // Deep Orange
      case 'Hypertensive Crisis':
        return 0xFFF44336; // Red
      default:
        return 0xFF9E9E9E; // Grey
    }
  }
}
