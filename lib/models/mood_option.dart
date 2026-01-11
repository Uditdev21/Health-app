import 'package:flutter/material.dart';

class MoodOption {
  final String id;
  final String label;
  final String emoji;
  final Color color;

  const MoodOption({
    required this.id,
    required this.label,
    required this.emoji,
    required this.color,
  });
}

// Predefined mood options
final List<MoodOption> moodOptions = [
  MoodOption(
    id: 'happy',
    label: 'Happy',
    emoji: '😊',
    color: const Color(0xFFFFD700),
  ),
  MoodOption(
    id: 'calm',
    label: 'Calm',
    emoji: '😌',
    color: const Color(0xFF87CEEB),
  ),
  MoodOption(
    id: 'energetic',
    label: 'Energetic',
    emoji: '⚡',
    color: const Color(0xFFFF6347),
  ),
  MoodOption(
    id: 'tired',
    label: 'Tired',
    emoji: '😴',
    color: const Color(0xFF9370DB),
  ),
  MoodOption(
    id: 'stressed',
    label: 'Stressed',
    emoji: '😰',
    color: const Color(0xFFFF4500),
  ),
  MoodOption(
    id: 'anxious',
    label: 'Anxious',
    emoji: '😟',
    color: const Color(0xFFFFA500),
  ),
];
