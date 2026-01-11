import 'package:flutter/material.dart';
import 'package:health/screens/onboarding_screen.dart';
import 'package:health/screens/pricing_screen.dart';
import 'package:health/screens/profile_setup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int currentScreen = 0;
  final PageController _pageController = PageController(
    viewportFraction: 1.0,
    keepPage: true,
  );

  void handleNext() {
    if (currentScreen < 2) {
      setState(() {
        currentScreen++;
      });
      _pageController.animateToPage(
        currentScreen,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
    // Note: The last screen (pricing) handles navigation itself
  }

  Future<void> handleSkip() async {
    // Save that user skipped onboarding
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('completed_onboarding', true);
    await prefs.setString('selected_plan', 'free'); // Default to free

    if (!mounted) return;

    // Navigate to main app
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const ProfileSetupScreen(),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          pageSnapping: true,
          onPageChanged: (index) {
            setState(() {
              currentScreen = index;
            });
          },
          children: [
            OnboardingScreen(
              title: 'Achieve Health Stability',
              description:
                  'Empower yourself with personalized health tracking and comprehensive wellness tools to keep your health goals on track.',
              illustration: _buildFirstIllustration(),
              currentStep: 0,
              totalSteps: 3,
              onNext: handleNext,
              onSkip: handleSkip,
            ),
            OnboardingScreen(
              title: 'Track & Monitor Your Health',
              description:
                  'Monitor heart rate, blood pressure, blood sugar, water intake, and daily steps. Get real-time insights and stay on top of your wellness journey.',
              illustration: _buildSecondIllustration(),
              currentStep: 1,
              totalSteps: 3,
              onNext: handleNext,
              onSkip: handleSkip,
            ),
            PricingScreen(
              currentStep: 2,
              totalSteps: 3,
              onNext: handleNext,
              onSkip: handleSkip,
            ),
          ],
        ),
      ),
    );
  }

  // First screen illustration
  Widget _buildFirstIllustration() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3E8FF), Color(0xFFE9D5FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Activity Icon (top-left)
          Positioned(
            top: 24,
            left: 24,
            child: Transform.rotate(
              angle: 0.2,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.show_chart,
                  size: 32,
                  color: Color(0xFF7C3AED),
                ),
              ),
            ),
          ),

          // Heart Icon (bottom-right)
          Positioned(
            bottom: 24,
            right: 24,
            child: Transform.rotate(
              angle: -0.1,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.favorite,
                  size: 40,
                  color: Color(0xFF7C3AED),
                ),
              ),
            ),
          ),

          // Center Card
          Center(
            child: Container(
              width: 128,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: double.infinity,
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFECDD3), Color(0xFFFDA4AF)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calendar_today,
                      size: 48,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDD6FE),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    margin: const EdgeInsets.only(bottom: 4),
                  ),
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sparkles
          const Positioned(
            top: 48,
            right: 48,
            child: Icon(Icons.auto_awesome, size: 24, color: Color(0xFFC084FC)),
          ),
          const Positioned(
            bottom: 48,
            left: 48,
            child: Icon(Icons.auto_awesome, size: 20, color: Color(0xFFD8B4FE)),
          ),
        ],
      ),
    );
  }

  // Second screen illustration
  Widget _buildSecondIllustration() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3E8FF), Color(0xFFE9D5FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Phone mockup center
          Center(
            child: Container(
              width: 192,
              height: 224,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1F2937), Color(0xFF111827)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Notch
                  Positioned(
                    top: 8,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 64,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF374151),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),

                  // Content card
                  Positioned(
                    top: 24,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFFF3E8FF),
                                      Color(0xFFE9D5FF)
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.favorite,
                                  size: 32,
                                  color: Color(0xFFDC2626),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDDD6FE),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      margin: const EdgeInsets.only(bottom: 4),
                                    ),
                                    Container(
                                      height: 8,
                                      width: 60,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEDE9FE),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.only(top: 12),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Color(0xFFF3F4F6)),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: const [
                                Icon(
                                  Icons.show_chart,
                                  size: 24,
                                  color: Color(0xFF7C3AED),
                                ),
                                Icon(
                                  Icons.water_drop,
                                  size: 24,
                                  color: Color(0xFF0EA5E9),
                                ),
                                Icon(
                                  Icons.directions_walk,
                                  size: 24,
                                  color: Color(0xFF10B981),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom button
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C3AED),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Health icon (top-left)
          Positioned(
            top: 32,
            left: 32,
            child: Transform.rotate(
              angle: 0.2,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.monitor_heart,
                  size: 24,
                  color: Color(0xFFDC2626),
                ),
              ),
            ),
          ),

          // Sparkles
          const Positioned(
            top: 64,
            right: 32,
            child: Icon(Icons.auto_awesome, size: 24, color: Color(0xFFC084FC)),
          ),
          const Positioned(
            bottom: 64,
            left: 64,
            child: Icon(Icons.auto_awesome, size: 20, color: Color(0xFFD8B4FE)),
          ),
          const Positioned(
            bottom: 32,
            right: 64,
            child: Icon(Icons.auto_awesome, size: 16, color: Color(0xFFC084FC)),
          ),
        ],
      ),
    );
  }
}
