import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/bmi_provider.dart';

class BmiCard extends StatelessWidget {
  const BmiCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BmiProvider>();
    final latest = provider.latest;

    return InkWell(
      onTap: () => Navigator.pushNamed(context, '/bmi'),
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                child: const Icon(Icons.monitor_weight),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('BMI', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    if (latest != null) ...[
                      Text('${latest.bmi}',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(latest.category,
                          style: TextStyle(
                              color: Color(latest.categoryColor),
                              fontWeight: FontWeight.w600)),
                    ] else ...[
                      Text('No records yet',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ]
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
