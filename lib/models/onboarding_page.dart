import 'package:flutter/material.dart';

class OnboardingPageData {
  final String title;
  final String description;
  final int pageIndex;
  final Color backgroundColor;
  final Color accentColor;
  final Color gradientStart;
  final Color gradientEnd;

  OnboardingPageData({
    required this.title,
    required this.description,
    required this.pageIndex,
    required this.backgroundColor,
    required this.accentColor,
    required this.gradientStart,
    required this.gradientEnd,
  });
}

final List<OnboardingPageData> onboardingPages = [
  OnboardingPageData(
    title: 'Your Personal\nHealth Companion',
    description:
        'Track your heart rate, blood pressure, blood sugar, water intake, and steps all in one place. Stay healthy, stay informed.',
    pageIndex: 0,
    backgroundColor: const Color(0xFFFFF5F5),
    accentColor: const Color(0xFFFF6B9D),
    gradientStart: const Color(0xFFFF6B9D),
    gradientEnd: const Color(0xFFFFA07A),
  ),
  OnboardingPageData(
    title: 'Powerful Health\nInsights',
    description:
        'Get detailed analytics, trends, and personalized recommendations. Monitor your progress with beautiful charts and statistics.',
    pageIndex: 1,
    backgroundColor: const Color(0xFFF5F3FF),
    accentColor: const Color(0xFF9C6BFF),
    gradientStart: const Color(0xFF9C6BFF),
    gradientEnd: const Color(0xFF7B5FFF),
  ),
  OnboardingPageData(
    title: 'Premium Features\nAvailable',
    description:
        'Unlock unlimited tracking, advanced analytics, and personalized health insights with our premium subscription.',
    pageIndex: 2,
    backgroundColor: const Color(0xFFFFFBF0),
    accentColor: const Color(0xFFFFB74D),
    gradientStart: const Color(0xFFFFB74D),
    gradientEnd: const Color(0xFFFF9800),
  ),
];
