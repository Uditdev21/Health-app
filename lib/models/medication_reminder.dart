enum MedicationType {
  tablet,
  capsule,
  liquid,
  injection,
  inhaler,
  drops,
  cream,
  patch,
  other,
}

enum FrequencyType {
  daily,
  twiceDaily,
  thriceDaily,
  fourTimesDaily,
  everyOtherDay,
  weekly,
  biweekly,
  monthly,
  asNeeded,
  custom,
}

enum MedicationStatus {
  active,
  paused,
  completed,
  discontinued,
}

class MedicationDose {
  final DateTime scheduledTime;
  final DateTime? takenTime;
  final bool isTaken;
  final String? notes;
  final bool isSkipped;
  final String? skipReason;

  MedicationDose({
    required this.scheduledTime,
    this.takenTime,
    this.isTaken = false,
    this.notes,
    this.isSkipped = false,
    this.skipReason,
  });

  /// Check if dose was taken on time (within 30 minutes)
  bool get isTakenOnTime {
    if (!isTaken || takenTime == null) return false;
    final difference = takenTime!.difference(scheduledTime).abs();
    return difference.inMinutes <= 30;
  }

  /// Get time difference from scheduled time
  Duration? get timeDifference {
    if (takenTime == null) return null;
    return takenTime!.difference(scheduledTime);
  }

  /// Check if dose is overdue
  bool get isOverdue {
    if (isTaken || isSkipped) return false;
    return DateTime.now().isAfter(scheduledTime.add(const Duration(hours: 1)));
  }

  Map<String, dynamic> toJson() {
    return {
      'scheduledTime': scheduledTime.toIso8601String(),
      'takenTime': takenTime?.toIso8601String(),
      'isTaken': isTaken,
      'notes': notes,
      'isSkipped': isSkipped,
      'skipReason': skipReason,
    };
  }

  factory MedicationDose.fromJson(Map<String, dynamic> json) {
    return MedicationDose(
      scheduledTime: DateTime.parse(json['scheduledTime']),
      takenTime:
          json['takenTime'] != null ? DateTime.parse(json['takenTime']) : null,
      isTaken: json['isTaken'] ?? false,
      notes: json['notes'],
      isSkipped: json['isSkipped'] ?? false,
      skipReason: json['skipReason'],
    );
  }
}

class MedicationReminder {
  final String id;
  final String name;
  final String dosage;
  final MedicationType type;
  final FrequencyType frequency;
  final List<DateTime> scheduledTimes; // Times of day to take medication
  final DateTime startDate;
  final DateTime? endDate;
  final MedicationStatus status;
  final String? prescribedBy; // Doctor's name
  final String? purpose; // What the medication is for
  final List<String>? sideEffects;
  final String? instructions; // Special instructions
  final List<MedicationDose> doses; // History of taken/missed doses
  final bool reminderEnabled;
  final int reminderMinutesBefore;
  final String? notes;
  final String? color; // Color code for easy identification

  MedicationReminder({
    required this.id,
    required this.name,
    required this.dosage,
    this.type = MedicationType.tablet,
    this.frequency = FrequencyType.daily,
    required this.scheduledTimes,
    required this.startDate,
    this.endDate,
    this.status = MedicationStatus.active,
    this.prescribedBy,
    this.purpose,
    this.sideEffects,
    this.instructions,
    List<MedicationDose>? doses,
    this.reminderEnabled = true,
    this.reminderMinutesBefore = 15,
    this.notes,
    this.color,
  }) : doses = doses ?? [];

  /// Get next scheduled dose
  DateTime get nextDose {
    final now = DateTime.now();

    // Find the next scheduled time for today
    for (var time in scheduledTimes) {
      final scheduledToday = DateTime(
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute,
      );

      if (scheduledToday.isAfter(now)) {
        return scheduledToday;
      }
    }

    // If no times today are in the future, return the first time for tomorrow
    if (scheduledTimes.isNotEmpty) {
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      return DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        scheduledTimes.first.hour,
        scheduledTimes.first.minute,
      );
    }

    return now;
  }

  /// Check if medication was taken today
  bool get isTakenToday {
    final now = DateTime.now();
    return doses.any((dose) =>
        dose.isTaken &&
        dose.takenTime != null &&
        dose.takenTime!.year == now.year &&
        dose.takenTime!.month == now.month &&
        dose.takenTime!.day == now.day);
  }

  /// Get today's scheduled doses
  List<MedicationDose> get todaysDoses {
    final now = DateTime.now();
    return doses
        .where((dose) =>
            dose.scheduledTime.year == now.year &&
            dose.scheduledTime.month == now.month &&
            dose.scheduledTime.day == now.day)
        .toList();
  }

  /// Get upcoming doses for today
  List<MedicationDose> get upcomingTodayDoses {
    final now = DateTime.now();
    return todaysDoses
        .where((dose) =>
            !dose.isTaken && !dose.isSkipped && dose.scheduledTime.isAfter(now))
        .toList();
  }

  /// Get overdue doses
  List<MedicationDose> get overdueDoses {
    return doses.where((dose) => dose.isOverdue).toList();
  }

  /// Calculate adherence percentage for the last 30 days
  double get adherencePercentage {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    final recentDoses = doses
        .where((dose) => dose.scheduledTime.isAfter(thirtyDaysAgo))
        .toList();

    if (recentDoses.isEmpty) return 100.0;

    final takenDoses = recentDoses.where((dose) => dose.isTaken).length;
    return (takenDoses / recentDoses.length * 100).clamp(0.0, 100.0);
  }

  /// Get adherence status
  String get adherenceStatus {
    final percentage = adherencePercentage;
    if (percentage >= 95) return 'Excellent';
    if (percentage >= 85) return 'Good';
    if (percentage >= 70) return 'Fair';
    return 'Poor';
  }

  /// Mark a dose as taken
  void markAsTaken(DateTime timestamp, {String? notes}) {
    // Find the closest scheduled dose to this timestamp
    final scheduledTime = _findClosestScheduledTime(timestamp);

    final dose = MedicationDose(
      scheduledTime: scheduledTime,
      takenTime: timestamp,
      isTaken: true,
      notes: notes,
    );

    // Remove any existing dose for this scheduled time and add the new one
    doses.removeWhere((d) => d.scheduledTime == scheduledTime);
    doses.add(dose);
  }

  /// Mark a dose as skipped
  void markAsSkipped(DateTime scheduledTime, {String? reason}) {
    final dose = MedicationDose(
      scheduledTime: scheduledTime,
      isSkipped: true,
      skipReason: reason,
    );

    doses.removeWhere((d) => d.scheduledTime == scheduledTime);
    doses.add(dose);
  }

  DateTime _findClosestScheduledTime(DateTime timestamp) {
    DateTime closest = scheduledTimes.first;
    Duration minDifference = Duration.zero;

    for (var time in scheduledTimes) {
      final scheduledToday = DateTime(
        timestamp.year,
        timestamp.month,
        timestamp.day,
        time.hour,
        time.minute,
      );

      final difference = timestamp.difference(scheduledToday).abs();
      if (minDifference == Duration.zero || difference < minDifference) {
        minDifference = difference;
        closest = scheduledToday;
      }
    }

    return closest;
  }

  /// Get frequency display name
  String get frequencyDisplayName {
    switch (frequency) {
      case FrequencyType.daily:
        return 'Once daily';
      case FrequencyType.twiceDaily:
        return 'Twice daily';
      case FrequencyType.thriceDaily:
        return 'Three times daily';
      case FrequencyType.fourTimesDaily:
        return 'Four times daily';
      case FrequencyType.everyOtherDay:
        return 'Every other day';
      case FrequencyType.weekly:
        return 'Weekly';
      case FrequencyType.biweekly:
        return 'Biweekly';
      case FrequencyType.monthly:
        return 'Monthly';
      case FrequencyType.asNeeded:
        return 'As needed';
      case FrequencyType.custom:
        return 'Custom schedule';
    }
  }

  /// Get medication type display name
  String get typeDisplayName {
    switch (type) {
      case MedicationType.tablet:
        return 'Tablet';
      case MedicationType.capsule:
        return 'Capsule';
      case MedicationType.liquid:
        return 'Liquid';
      case MedicationType.injection:
        return 'Injection';
      case MedicationType.inhaler:
        return 'Inhaler';
      case MedicationType.drops:
        return 'Drops';
      case MedicationType.cream:
        return 'Cream';
      case MedicationType.patch:
        return 'Patch';
      case MedicationType.other:
        return 'Other';
    }
  }

  /// Check if medication is currently active
  bool get isActive {
    if (status != MedicationStatus.active) return false;

    final now = DateTime.now();
    if (now.isBefore(startDate)) return false;
    if (endDate != null && now.isAfter(endDate!)) return false;

    return true;
  }

  /// Factory constructor to create MedicationReminder from JSON
  factory MedicationReminder.fromJson(Map<String, dynamic> json) {
    final scheduledTimesList = (json['scheduledTimes'] as List)
        .map((time) => DateTime.parse(time))
        .toList();

    final dosesList = json['doses'] != null
        ? (json['doses'] as List)
            .map((dose) => MedicationDose.fromJson(dose))
            .toList()
        : <MedicationDose>[];

    return MedicationReminder(
      id: json['id'],
      name: json['name'],
      dosage: json['dosage'],
      type: MedicationType.values[json['type'] ?? 0],
      frequency: FrequencyType.values[json['frequency'] ?? 0],
      scheduledTimes: scheduledTimesList,
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      status: MedicationStatus.values[json['status'] ?? 0],
      prescribedBy: json['prescribedBy'],
      purpose: json['purpose'],
      sideEffects: json['sideEffects'] != null
          ? List<String>.from(json['sideEffects'])
          : null,
      instructions: json['instructions'],
      doses: dosesList,
      reminderEnabled: json['reminderEnabled'] ?? true,
      reminderMinutesBefore: json['reminderMinutesBefore'] ?? 15,
      notes: json['notes'],
      color: json['color'],
    );
  }

  /// Convert MedicationReminder to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'type': type.index,
      'frequency': frequency.index,
      'scheduledTimes':
          scheduledTimes.map((time) => time.toIso8601String()).toList(),
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'status': status.index,
      'prescribedBy': prescribedBy,
      'purpose': purpose,
      'sideEffects': sideEffects,
      'instructions': instructions,
      'doses': doses.map((dose) => dose.toJson()).toList(),
      'reminderEnabled': reminderEnabled,
      'reminderMinutesBefore': reminderMinutesBefore,
      'notes': notes,
      'color': color,
    };
  }

  @override
  String toString() {
    return 'MedicationReminder($name, $dosage, ${frequencyDisplayName})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MedicationReminder && other.id == id;
  }

  @override
  int get hashCode {
    return id.hashCode;
  }
}
