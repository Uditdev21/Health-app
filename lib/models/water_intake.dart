enum DrinkType {
  water,
  tea,
  coffee,
  juice,
  soda,
  sports,
  other,
}

class WaterIntake {
  final DateTime timestamp;
  final double amountInML;
  final DrinkType drinkType;
  final String? notes;
  final String? brand; // Optional brand information
  final double? temperature; // Temperature in Celsius
  final bool isElectrolyte; // Contains electrolytes
  final double? caffeine; // Caffeine content in mg

  WaterIntake({
    required this.timestamp,
    required this.amountInML,
    this.drinkType = DrinkType.water,
    this.notes,
    this.brand,
    this.temperature,
    this.isElectrolyte = false,
    this.caffeine,
  });

  /// Convert amount to fluid ounces
  double get amountInOz {
    return amountInML * 0.033814;
  }

  /// Convert amount to cups (US standard)
  double get amountInCups {
    return amountInML / 236.588;
  }

  /// Convert amount to liters
  double get amountInL {
    return amountInML / 1000;
  }

  /// Get hydration value (some drinks are less hydrating)
  double get hydrationValue {
    switch (drinkType) {
      case DrinkType.water:
        return 1.0;
      case DrinkType.tea:
        return 0.9;
      case DrinkType.coffee:
        return 0.8; // Caffeine has mild diuretic effect
      case DrinkType.juice:
        return 0.85;
      case DrinkType.soda:
        return 0.7; // Sugar and caffeine reduce hydration value
      case DrinkType.sports:
        return 1.1; // Electrolytes can improve hydration
      case DrinkType.other:
        return 0.8;
    }
  }

  /// Get effective hydration amount considering drink type
  double get effectiveHydration {
    return amountInML * hydrationValue;
  }

  /// Check if this drink contains caffeine
  bool get containsCaffeine {
    if (caffeine != null && caffeine! > 0) return true;
    return drinkType == DrinkType.coffee ||
        drinkType == DrinkType.tea ||
        drinkType == DrinkType.soda;
  }

  /// Get estimated caffeine content if not specified
  double get estimatedCaffeine {
    if (caffeine != null) return caffeine!;

    switch (drinkType) {
      case DrinkType.coffee:
        return (amountInML / 240) * 95; // ~95mg per 8oz cup
      case DrinkType.tea:
        return (amountInML / 240) * 47; // ~47mg per 8oz cup
      case DrinkType.soda:
        return (amountInML / 355) * 34; // ~34mg per 12oz can
      default:
        return 0;
    }
  }

  /// Get calorie estimate based on drink type
  double get estimatedCalories {
    switch (drinkType) {
      case DrinkType.water:
        return 0;
      case DrinkType.tea:
        return (amountInML / 240) * 2; // ~2 calories per cup
      case DrinkType.coffee:
        return (amountInML / 240) * 5; // ~5 calories per cup (black)
      case DrinkType.juice:
        return (amountInML / 240) * 110; // ~110 calories per cup
      case DrinkType.soda:
        return (amountInML / 355) * 150; // ~150 calories per 12oz can
      case DrinkType.sports:
        return (amountInML / 240) * 50; // ~50 calories per cup
      case DrinkType.other:
        return (amountInML / 240) * 25; // Estimate
    }
  }

  /// Get drink type display name
  String get drinkTypeDisplayName {
    switch (drinkType) {
      case DrinkType.water:
        return 'Water';
      case DrinkType.tea:
        return 'Tea';
      case DrinkType.coffee:
        return 'Coffee';
      case DrinkType.juice:
        return 'Juice';
      case DrinkType.soda:
        return 'Soda';
      case DrinkType.sports:
        return 'Sports Drink';
      case DrinkType.other:
        return 'Other';
    }
  }

  /// Get time of day category
  String get timeOfDay {
    final hour = timestamp.hour;
    if (hour >= 5 && hour < 12) return 'Morning';
    if (hour >= 12 && hour < 17) return 'Afternoon';
    if (hour >= 17 && hour < 21) return 'Evening';
    return 'Night';
  }

  /// Format amount for display
  String get formattedAmount {
    if (amountInML >= 1000) {
      return '${(amountInML / 1000).toStringAsFixed(1)}L';
    } else {
      return '${amountInML.toInt()}ml';
    }
  }

  /// Format timestamp for display
  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  /// Check if this intake was today
  bool get isToday {
    final now = DateTime.now();
    return timestamp.year == now.year &&
        timestamp.month == now.month &&
        timestamp.day == now.day;
  }

  /// Factory constructor to create WaterIntake from JSON
  factory WaterIntake.fromJson(Map<String, dynamic> json) {
    return WaterIntake(
      timestamp: DateTime.parse(json['timestamp']),
      amountInML: json['amountInML'].toDouble(),
      drinkType: DrinkType.values[json['drinkType'] ?? 0],
      notes: json['notes'],
      brand: json['brand'],
      temperature: json['temperature']?.toDouble(),
      isElectrolyte: json['isElectrolyte'] ?? false,
      caffeine: json['caffeine']?.toDouble(),
    );
  }

  /// Convert WaterIntake to JSON
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'amountInML': amountInML,
      'drinkType': drinkType.index,
      'notes': notes,
      'brand': brand,
      'temperature': temperature,
      'isElectrolyte': isElectrolyte,
      'caffeine': caffeine,
    };
  }

  /// Create a copy of this WaterIntake with modified values
  WaterIntake copyWith({
    DateTime? timestamp,
    double? amountInML,
    DrinkType? drinkType,
    String? notes,
    String? brand,
    double? temperature,
    bool? isElectrolyte,
    double? caffeine,
  }) {
    return WaterIntake(
      timestamp: timestamp ?? this.timestamp,
      amountInML: amountInML ?? this.amountInML,
      drinkType: drinkType ?? this.drinkType,
      notes: notes ?? this.notes,
      brand: brand ?? this.brand,
      temperature: temperature ?? this.temperature,
      isElectrolyte: isElectrolyte ?? this.isElectrolyte,
      caffeine: caffeine ?? this.caffeine,
    );
  }

  @override
  String toString() {
    return 'WaterIntake(${formattedAmount} ${drinkTypeDisplayName} at ${formattedTime})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WaterIntake &&
        other.timestamp == timestamp &&
        other.amountInML == amountInML &&
        other.drinkType == drinkType;
  }

  @override
  int get hashCode {
    return timestamp.hashCode ^ amountInML.hashCode ^ drinkType.hashCode;
  }
}

/// Predefined common drink amounts
class CommonDrinkSizes {
  static const double smallCup = 250; // ml
  static const double mediumCup = 350; // ml
  static const double largeCup = 500; // ml
  static const double waterBottle = 500; // ml
  static const double largeBottle = 750; // ml
  static const double glassOfWater = 250; // ml
  static const double sportsBottle = 600; // ml
  static const double sodaCan = 355; // ml
  static const double energyDrink = 250; // ml

  static List<double> get allSizes => [
        smallCup,
        mediumCup,
        largeCup,
        waterBottle,
        largeBottle,
        sportsBottle,
        sodaCan,
        energyDrink,
      ];

  static String getSizeLabel(double size) {
    if (size == smallCup) return 'Small Cup (250ml)';
    if (size == mediumCup) return 'Medium Cup (350ml)';
    if (size == largeCup) return 'Large Cup (500ml)';
    if (size == waterBottle) return 'Water Bottle (500ml)';
    if (size == largeBottle) return 'Large Bottle (750ml)';
    if (size == sportsBottle) return 'Sports Bottle (600ml)';
    if (size == sodaCan) return 'Soda Can (355ml)';
    if (size == energyDrink) return 'Energy Drink (250ml)';
    return '${size.toInt()}ml';
  }
}

/// Water intake recommendations based on different factors
class WaterIntakeRecommendations {
  static const double baseRecommendationML = 2000; // 2L base recommendation

  /// Calculate recommended daily water intake based on weight
  static double getRecommendationByWeight(double weightKg) {
    // 35ml per kg of body weight
    return weightKg * 35;
  }

  /// Calculate recommended daily water intake based on activity level
  static double getRecommendationByActivity(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 2000; // 2L
      case ActivityLevel.lightlyActive:
        return 2500; // 2.5L
      case ActivityLevel.moderatelyActive:
        return 3000; // 3L
      case ActivityLevel.veryActive:
        return 3500; // 3.5L
    }
  }

  /// Get personalized recommendation
  static double getPersonalizedRecommendation({
    double? weightKg,
    ActivityLevel? activityLevel,
    bool isPregnant = false,
    bool isBreastfeeding = false,
    bool isIll = false,
  }) {
    double recommendation = baseRecommendationML;

    if (weightKg != null) {
      recommendation = getRecommendationByWeight(weightKg);
    }

    if (activityLevel != null) {
      final activityRecommendation = getRecommendationByActivity(activityLevel);
      recommendation = (recommendation + activityRecommendation) / 2;
    }

    // Adjustments for special conditions
    if (isPregnant) recommendation += 300; // Extra 300ml for pregnancy
    if (isBreastfeeding) recommendation += 700; // Extra 700ml for breastfeeding
    if (isIll) recommendation += 500; // Extra hydration when sick

    return recommendation;
  }
}

enum ActivityLevel {
  sedentary,
  lightlyActive,
  moderatelyActive,
  veryActive,
}
