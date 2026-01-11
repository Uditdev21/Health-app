import 'package:flutter/material.dart';
import 'package:health/providers/health_providers.dart';
import 'package:provider/provider.dart';
import 'package:health/widgets/sound_buttons.dart';

class BloodSugarCard extends StatelessWidget {
  const BloodSugarCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BloodSugarReadingsProvider>(
      builder: (context, bsProvider, child) {
        final latestReading = bsProvider.latestReading;
        final value = latestReading?.value.toStringAsFixed(0) ?? '95';

        return SoundGestureDetector(
          onTap: () {
            Navigator.pushNamed(context, '/blood-sugar');
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9500).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.water_drop,
                    color: Color(0xFFFF9500),
                    size: 24,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Blood Sugar',
                  style: TextStyle(
                    color: Color(0xFF374151),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'mg/dL',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
