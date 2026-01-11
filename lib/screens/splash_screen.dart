import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'onboarding_flow.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    // Wait for splash animation
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Always show onboarding screens
    final prefs = await SharedPreferences.getInstance();
    final bool isCompleted = prefs.getBool('completed_onboarding') ?? false;
    print('Onboarding completed: $isCompleted');

    if (!isCompleted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const OnboardingFlow(),
        ),
      );
    } else {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A90E2),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo - Heart with Stethoscope
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: CustomPaint(
                    size: const Size(80, 80),
                    painter: HeartStethoscopePainter(),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // App Name
              const Text(
                'CareSync',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),

              // Tagline
              const Text(
                'All in one app',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom painter for heart with stethoscope icon
class HeartStethoscopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    // Draw heart shape
    final path = Path();
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // Heart shape
    path.moveTo(centerX, centerY + 10);
    path.cubicTo(
      centerX - 15,
      centerY - 10,
      centerX - 25,
      centerY - 20,
      centerX - 25,
      centerY - 5,
    );
    path.cubicTo(
      centerX - 25,
      centerY + 5,
      centerX - 15,
      centerY + 15,
      centerX,
      centerY + 25,
    );
    path.cubicTo(
      centerX + 15,
      centerY + 15,
      centerX + 25,
      centerY + 5,
      centerX + 25,
      centerY - 5,
    );
    path.cubicTo(
      centerX + 25,
      centerY - 20,
      centerX + 15,
      centerY - 10,
      centerX,
      centerY + 10,
    );

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, paint);

    // Draw stethoscope chest piece
    canvas.drawCircle(
      Offset(centerX - 15, centerY + 5),
      4,
      paint,
    );

    // Draw stethoscope tube
    final tubePath = Path();
    tubePath.moveTo(centerX - 15, centerY + 9);
    tubePath.quadraticBezierTo(
      centerX - 20,
      centerY + 20,
      centerX - 10,
      centerY + 28,
    );
    canvas.drawPath(tubePath, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
