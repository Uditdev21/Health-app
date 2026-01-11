import 'package:flutter/material.dart';
import 'package:health/models/step_counter.dart';
import 'package:health/widgets/custom_notification.dart';
import 'package:provider/provider.dart';
import 'package:health/screens/home_screen/widgets/greeting_section.dart';
import 'package:health/screens/home_screen/widgets/health_dashboard.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeStepCounter();
    });
  }

  void _initializeStepCounter() async {
    try {
      final stepProvider =
          Provider.of<StepCounterProvider>(context, listen: false);
      await stepProvider.initializePedometer();

      // Silently initialize - no success notification needed
    } catch (e) {
      print('Failed to initialize step counter: $e');

      if (mounted) {
        CustomNotification.show(
          context,
          message: 'Step counter error: ${e.toString()}',
          type: NotificationType.error,
          duration: const Duration(seconds: 5),
          actionLabel: 'Settings',
          onAction: () {
            // Open app settings
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light grey background
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Builder(
            builder: (context) {
              try {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting Section
                    const GreetingSection(),
                    const SizedBox(height: 24),

                    // Health Dashboard Grid
                    const HealthDashboard(),
                  ],
                );
              } catch (e) {
                // Error fallback UI
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Error loading home screen',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          e.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {});
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
