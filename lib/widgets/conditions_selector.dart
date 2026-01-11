import 'package:flutter/material.dart';
import 'package:health/models/health_condition.dart';

class ConditionsSelector extends StatelessWidget {
  final List<String> selectedConditionIds;
  final Function(List<String>) onConditionsChanged;

  const ConditionsSelector({
    super.key,
    required this.selectedConditionIds,
    required this.onConditionsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: healthConditions.map((condition) {
          final isSelected = selectedConditionIds.contains(condition.id);

          return FilterChip(
            label: Text(condition.name),
            selected: isSelected,
            onSelected: (selected) {
              final newSelections = List<String>.from(selectedConditionIds);
              if (selected) {
                if (!newSelections.contains(condition.id)) {
                  newSelections.add(condition.id);
                }
              } else {
                newSelections.remove(condition.id);
              }
              onConditionsChanged(newSelections);
            },
            avatar: _getAvatarForCategory(condition.category),
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            selectedColor: Theme.of(context).colorScheme.secondaryContainer,
            checkmarkColor: Theme.of(context).colorScheme.secondary,
          );
        }).toList(),
      ),
    );
  }

  Widget _getAvatarForCategory(HealthConditionCategory category) {
    IconData iconData;

    switch (category) {
      case HealthConditionCategory.physical:
        iconData = Icons.fitness_center;
        break;
      case HealthConditionCategory.mental:
        iconData = Icons.psychology;
        break;
      case HealthConditionCategory.environmental:
        iconData = Icons.landscape;
        break;
    }

    return Icon(iconData, size: 18);
  }
}
