import 'package:flutter/material.dart';
import 'package:health/models/mood_option.dart';
import 'package:health/widgets/sound_buttons.dart';

class MoodSelector extends StatelessWidget {
  final String? selectedMoodId;
  final Function(String?) onMoodSelected;

  const MoodSelector({
    super.key,
    required this.selectedMoodId,
    required this.onMoodSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: moodOptions.length,
        itemBuilder: (context, index) {
          final mood = moodOptions[index];
          final isSelected = mood.id == selectedMoodId;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SoundGestureDetector(
              onTap: () => onMoodSelected(mood.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: mood.color.withOpacity(isSelected ? 1.0 : 0.7),
                  borderRadius: BorderRadius.circular(40),
                  border: isSelected
                      ? Border.all(color: Colors.white, width: 3)
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: mood.color.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          )
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      mood.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mood.label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
