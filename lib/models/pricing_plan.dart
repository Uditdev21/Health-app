class PricingPlan {
  final String id;
  final String name;
  final String price;
  final String period;
  final String type;
  final bool popular;
  final String? savings;

  const PricingPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.type,
    this.popular = false,
    this.savings,
  });
}

// Predefined plans
class PricingPlans {
  static const List<PricingPlan> plans = [
    PricingPlan(
      id: 'weekly',
      name: 'Weekly',
      price: '\$4',
      period: '/week',
      type: 'auto-renewing subscription',
      popular: false,
    ),
    PricingPlan(
      id: 'yearly',
      name: 'Yearly',
      price: '\$19',
      period: '/year',
      type: 'auto-renewing subscription',
      popular: true,
      savings: 'Save 75%',
    ),
    PricingPlan(
      id: 'lifetime',
      name: 'Lifetime',
      price: '\$49',
      period: 'one-time',
      type: 'non-consumable',
      popular: false,
    ),
  ];
}