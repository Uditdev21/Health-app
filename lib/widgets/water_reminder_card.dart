import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';
import 'package:health/models/water_intake.dart';
import 'package:health/widgets/sound_buttons.dart';
import 'package:intl/intl.dart';

class WaterReminderCard extends StatelessWidget {
  const WaterReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WaterIntakeProvider>(
      builder: (context, waterProvider, child) {
        final completionPercentage = waterProvider.completionPercentage;
        final remainingML = waterProvider.remainingIntake;

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.water_drop,
                        color: Colors.blue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Water Intake',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Goal: ${(waterProvider.dailyGoal / 1000).toStringAsFixed(1)}L',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SoundIconButton(
                      onPressed: () => _showWaterIntakeDialog(context),
                      icon: const Icon(Icons.add_circle),
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Progress indicator
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: completionPercentage / 100,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          completionPercentage >= 100
                              ? Colors.green
                              : Colors.blue,
                        ),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${completionPercentage.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Stats row
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Today',
                        '${(waterProvider.todayTotalIntake / 1000).toStringAsFixed(1)}L',
                        Icons.local_drink,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Remaining',
                        remainingML > 0
                            ? '${(remainingML / 1000).toStringAsFixed(1)}L'
                            : 'Goal reached!',
                        Icons.flag,
                        remainingML > 0 ? Colors.orange : Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Recent intakes
                if (waterProvider.todayIntakes.isNotEmpty) ...[
                  const Text(
                    'Recent intakes:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 60,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: waterProvider.todayIntakes.take(5).length,
                      itemBuilder: (context, index) {
                        final intake = waterProvider.todayIntakes[index];
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                intake.formattedAmount,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                intake.formattedTime,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Quick add buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickAddButton(
                        context,
                        '250ml',
                        CommonDrinkSizes.glassOfWater,
                        Icons.local_cafe,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildQuickAddButton(
                        context,
                        '500ml',
                        CommonDrinkSizes.waterBottle,
                        Icons.sports_bar,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildQuickAddButton(
                        context,
                        '750ml',
                        CommonDrinkSizes.largeBottle,
                        Icons.water_drop,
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

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 14,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddButton(
    BuildContext context,
    String label,
    double amount,
    IconData icon,
  ) {
    return SoundElevatedButton(
      onPressed: () => _addWaterIntake(context, amount),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void _addWaterIntake(BuildContext context, double amount) {
    final waterProvider =
        Provider.of<WaterIntakeProvider>(context, listen: false);
    final intake = WaterIntake(
      timestamp: DateTime.now(),
      amountInML: amount,
      drinkType: DrinkType.water,
    );

    waterProvider.addWaterIntake(intake);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${(amount / 1000).toStringAsFixed(1)}L water!'),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showWaterIntakeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const WaterIntakeDialog(),
    );
  }
}

class WaterIntakeDialog extends StatefulWidget {
  const WaterIntakeDialog({super.key});

  @override
  State<WaterIntakeDialog> createState() => _WaterIntakeDialogState();
}

class _WaterIntakeDialogState extends State<WaterIntakeDialog> {
  double _selectedAmount = 250;
  DrinkType _selectedDrinkType = DrinkType.water;
  final TextEditingController _notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Water Intake'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Amount selector
            Text('Amount: ${_selectedAmount.toInt()}ml'),
            Slider(
              value: _selectedAmount,
              min: 50,
              max: 1000,
              divisions: 19,
              onChanged: (value) {
                setState(() {
                  _selectedAmount = value;
                });
              },
            ),

            const SizedBox(height: 16),

            // Drink type selector
            DropdownButtonFormField<DrinkType>(
              value: _selectedDrinkType,
              decoration: const InputDecoration(
                labelText: 'Drink Type',
                border: OutlineInputBorder(),
              ),
              items: DrinkType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getDrinkTypeName(type)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDrinkType = value!;
                });
              },
            ),

            const SizedBox(height: 16),

            // Notes field
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        SoundTextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        SoundElevatedButton(
          onPressed: () {
            final waterProvider = Provider.of<WaterIntakeProvider>(
              context,
              listen: false,
            );

            final intake = WaterIntake(
              timestamp: DateTime.now(),
              amountInML: _selectedAmount,
              drinkType: _selectedDrinkType,
              notes:
                  _notesController.text.isEmpty ? null : _notesController.text,
            );

            waterProvider.addWaterIntake(intake);
            Navigator.pop(context);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Added ${(_selectedAmount / 1000).toStringAsFixed(1)}L ${_getDrinkTypeName(_selectedDrinkType).toLowerCase()}!',
                ),
                backgroundColor: Colors.blue,
              ),
            );
          },
          child: const Text('Add'),
        ),
      ],
    );
  }

  String _getDrinkTypeName(DrinkType type) {
    switch (type) {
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
}
