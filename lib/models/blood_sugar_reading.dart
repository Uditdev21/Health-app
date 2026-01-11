class BloodSugarReading {
  final String id;
  final double value;
  final String unit;
  final String mealType;
  final DateTime timestamp;
  final String? notes;

  BloodSugarReading({
    required this.id,
    required this.value,
    required this.unit,
    required this.mealType,
    required this.timestamp,
    this.notes,
  });

  String get formattedValue => '${value.toStringAsFixed(1)} $unit';

  // Get color based on category
  String getCategoryColor() {
    final category = getCategory();
    switch (category) {
      case 'Low':
        return '#3B82F6'; // Blue
      case 'Normal':
        return '#10B981'; // Green
      case 'Prediabetes':
        return '#F59E0B'; // Orange
      case 'Diabetes':
        return '#EF4444'; // Red
      default:
        return '#6B7280'; // Gray
    }
  }

  String getCategory() {
    // Check if fasting or after meal
    final isFasting = mealType.toLowerCase().contains('fasting') || 
                      mealType.toLowerCase().contains('before');
    
    if (unit == 'mmol/L') {
      // mmol/L ranges
      if (value < 3.9) return 'Low';
      
      if (isFasting) {
        // Fasting blood sugar ranges (mmol/L)
        if (value <= 5.6) return 'Normal';
        if (value <= 6.9) return 'Prediabetes';
        return 'Diabetes';
      } else {
        // After meal ranges (2 hours post-meal) (mmol/L)
        if (value < 7.8) return 'Normal';
        if (value <= 11.0) return 'Prediabetes';
        return 'Diabetes';
      }
    } else {
      // mg/dL ranges
      if (value < 70) return 'Low';
      
      if (isFasting) {
        // Fasting blood sugar ranges (mg/dL)
        if (value <= 100) return 'Normal';
        if (value <= 125) return 'Prediabetes';
        return 'Diabetes';
      } else {
        // After meal ranges (2 hours post-meal) (mg/dL)
        if (value < 140) return 'Normal';
        if (value <= 199) return 'Prediabetes';
        return 'Diabetes';
      }
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'value': value,
      'unit': unit,
      'mealType': mealType,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }

  factory BloodSugarReading.fromJson(Map<String, dynamic> json) {
    return BloodSugarReading(
      id: json['id'],
      value: json['value'].toDouble(),
      unit: json['unit'],
      mealType: json['mealType'],
      timestamp: DateTime.parse(json['timestamp']),
      notes: json['notes'],
    );
  }
}
