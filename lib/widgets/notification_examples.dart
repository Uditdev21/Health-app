import 'package:flutter/material.dart';
import 'package:health/widgets/custom_notification.dart';

/// Examples of how to use the stylish custom notifications
/// 
/// Usage:
/// ```dart
/// // Success notification
/// CustomNotification.show(
///   context,
///   message: 'Successfully saved!',
///   type: NotificationType.success,
/// );
/// 
/// // Error notification
/// CustomNotification.show(
///   context,
///   message: 'Something went wrong!',
///   type: NotificationType.error,
///   duration: const Duration(seconds: 5),
/// );
/// 
/// // Warning notification
/// CustomNotification.show(
///   context,
///   message: 'Please check your input',
///   type: NotificationType.warning,
/// );
/// 
/// // Info notification
/// CustomNotification.show(
///   context,
///   message: 'Did you know...',
///   type: NotificationType.info,
/// );
/// 
/// // Notification with action button
/// CustomNotification.show(
///   context,
///   message: 'Permission denied',
///   type: NotificationType.error,
///   actionLabel: 'Settings',
///   onAction: () {
///     // Navigate to settings
///   },
/// );
/// ```
class NotificationExamplesScreen extends StatelessWidget {
  const NotificationExamplesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Examples'),
        backgroundColor: const Color(0xFF7DC383),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  CustomNotification.show(
                    context,
                    message: 'Operation completed successfully!',
                    type: NotificationType.success,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Show Success'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  CustomNotification.show(
                    context,
                    message: 'An error occurred!',
                    type: NotificationType.error,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Show Error'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  CustomNotification.show(
                    context,
                    message: 'Warning: Please review your data',
                    type: NotificationType.warning,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Show Warning'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  CustomNotification.show(
                    context,
                    message: 'Here\'s some helpful information!',
                    type: NotificationType.info,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Show Info'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  CustomNotification.show(
                    context,
                    message: 'Step counter permission required',
                    type: NotificationType.warning,
                    duration: const Duration(seconds: 5),
                    actionLabel: 'Enable',
                    onAction: () {
                      // Action callback
                      print('Action button clicked!');
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B7280),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Show with Action'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
