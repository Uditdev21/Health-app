enum HealthConditionCategory { physical, mental, environmental }

class HealthCondition {
  final String id;
  final String name;
  final HealthConditionCategory category;

  const HealthCondition({
    required this.id,
    required this.name,
    required this.category,
  });
}

// Predefined health conditions
final List<HealthCondition> healthConditions = [
  HealthCondition(
    id: 'exercise',
    name: 'After Exercise',
    category: HealthConditionCategory.physical,
  ),
  HealthCondition(
    id: 'caffeine',
    name: 'Had Caffeine',
    category: HealthConditionCategory.physical,
  ),
  HealthCondition(
    id: 'alcohol',
    name: 'Had Alcohol',
    category: HealthConditionCategory.physical,
  ),
  HealthCondition(
    id: 'medication',
    name: 'On Medication',
    category: HealthConditionCategory.physical,
  ),
  HealthCondition(
    id: 'stress',
    name: 'Feeling Stressed',
    category: HealthConditionCategory.mental,
  ),
  HealthCondition(
    id: 'anxiety',
    name: 'Feeling Anxious',
    category: HealthConditionCategory.mental,
  ),
  HealthCondition(
    id: 'relaxed',
    name: 'Relaxed',
    category: HealthConditionCategory.mental,
  ),
  HealthCondition(
    id: 'hot',
    name: 'Hot Environment',
    category: HealthConditionCategory.environmental,
  ),
  HealthCondition(
    id: 'cold',
    name: 'Cold Environment',
    category: HealthConditionCategory.environmental,
  ),
];
