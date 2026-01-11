class HeartRateReading {
  final String id;
  final DateTime timestamp;
  final int bpm;
  final double confidence;
  final String? mood;
  final List<String>? conditions;
  final String? notes;

  HeartRateReading({
    required this.id,
    required this.timestamp,
    required this.bpm,
    required this.confidence,
    this.mood,
    this.conditions,
    this.notes,
  });

  factory HeartRateReading.fromJson(Map<String, dynamic> json) {
    return HeartRateReading(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      bpm: json['bpm'],
      confidence: json['confidence'].toDouble(),
      mood: json['mood'],
      conditions: json['conditions'] != null
          ? List<String>.from(json['conditions'])
          : null,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'bpm': bpm,
      'confidence': confidence,
      'mood': mood,
      'conditions': conditions,
      'notes': notes,
    };
  }
}
