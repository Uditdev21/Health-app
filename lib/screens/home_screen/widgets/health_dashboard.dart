import 'package:flutter/material.dart';
import 'blood_pressure_card.dart';
import 'blood_sugar_card.dart';
import 'heart_card.dart';
import 'walk_card.dart';
import 'water_card.dart';
import 'bmi_card.dart';

class HealthDashboard extends StatelessWidget {
  const HealthDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HeartCard(),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Expanded(child: BloodPressureCard()),
              SizedBox(width: 16),
              Expanded(child: WalkCard()),
            ],
          ),
        ),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Expanded(child: WaterCard()),
              SizedBox(width: 16),
              Expanded(child: BloodSugarCard()),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const BmiCard(),
      ],
    );
  }
}
