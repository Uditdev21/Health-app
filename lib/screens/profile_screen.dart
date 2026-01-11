import 'package:flutter/material.dart';
import 'package:health/main.dart';
import 'package:health/models/step_counter.dart';
import 'package:health/providers/profile_provider.dart';
import 'package:health/screens/profile_setup_screen.dart';
import 'package:health/services/notification_service.dart';
import 'package:provider/provider.dart';
import 'package:health/services/subscription_service.dart';
import 'package:health/widgets/sound_buttons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isEditing = false;
  bool _isNotificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
    // Load notification preference
    _loadNotificationPref();
  }

  Future<void> _loadNotificationPref() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool('notifications_enabled') ?? false;
      setState(() {
        _isNotificationsEnabled = enabled;
      });
    } catch (e) {
      debugPrint('Error loading notification pref: $e');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subscriptionService = Provider.of<SubscriptionService>(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildStatsCards(),
                  const SizedBox(height: 24),
                  if (subscriptionService.isPremium)
                    _buildSubscriptionInfo(subscriptionService)
                  else
                    _buildPremiumPromo(),
                  const SizedBox(height: 24),
                  _buildHealthGoals(),
                  const SizedBox(height: 24),
                  _buildSettingsSection(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    final ProfileProvider profileProvider = context.watch<ProfileProvider>();
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      backgroundColor: const Color(0xFF4A90E2),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF4A90E2),
                const Color(0xFF357ABD),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 03),
                // Hero(
                //   tag: 'profile_avatar',
                //   child: SoundGestureDetector(
                //     onTap: () {
                //       _showAvatarOptions();
                //     },
                //     child: Stack(
                //       children: [
                //         Container(
                //           width: 100,
                //           height: 100,
                //           decoration: BoxDecoration(
                //             shape: BoxShape.circle,
                //             color: Colors.white,
                //             boxShadow: [
                //               BoxShadow(
                //                 color: Colors.black.withOpacity(0.2),
                //                 blurRadius: 10,
                //                 offset: const Offset(0, 4),
                //               ),
                //             ],
                //           ),
                //           child: const Center(
                //             child: Icon(
                //               Icons.person,
                //               size: 50,
                //               color: Color(0xFF4A90E2),
                //             ),
                //           ),
                //         ),
                //         Positioned(
                //           bottom: 0,
                //           right: 0,
                //           child: Container(
                //             padding: const EdgeInsets.all(4),
                //             decoration: BoxDecoration(
                //               color: Colors.white,
                //               shape: BoxShape.circle,
                //               border: Border.all(
                //                   color: const Color(0xFF4A90E2), width: 2),
                //             ),
                //             child: const Icon(
                //               Icons.camera_alt,
                //               size: 16,
                //               color: Color(0xFF4A90E2),
                //             ),
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
                const SizedBox(height: 5),
                // REPLACE: simple name Text(...) with a cooler styled display
                Builder(builder: (context) {
                  final rawName = profileProvider.name.trim();
                  final displayName = rawName.isEmpty ? 'User' : rawName;
                  final initials = displayName
                      .split(' ')
                      .where((s) => s.isNotEmpty)
                      .map((s) => s[0])
                      .take(2)
                      .join()
                      .toUpperCase();
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.12),
                              Colors.white.withOpacity(0.06)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShaderMask(
                            shaderCallback: (rect) => const LinearGradient(
                              colors: [Colors.white, Color(0xFFFFF7E0)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(rect),
                            blendMode: BlendMode.srcIn,
                            child: Text(
                              displayName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white, // masked by ShaderMask
                                letterSpacing: 0.4,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    offset: Offset(0, 2),
                                    blurRadius: 6,
                                  )
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Welcome back',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 1),
                // const Text(
                //   'jerome@example.com',
                //   style: TextStyle(
                //     color: Colors.white70,
                //     fontSize: 14,
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        SoundIconButton(
          icon: Icon(_isEditing ? Icons.check : Icons.edit),
          onPressed: () {
            // setState(() {
            //   _isEditing = !_isEditing;
            // });
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const ProfileSetupScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Consumer<HeartRateReadingsProvider>(
                builder: (context, heartProvider, child) {
              final latestReading = heartProvider.latestReading;
              final bpm = latestReading?.bpm ?? 73;
              return _buildStatCard(
                icon: Icons.favorite,
                value: '$bpm',
                label: 'Avg BPM',
                color: Colors.red,
                onTap: () {},
              );
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer<StepCounterProvider>(
                builder: (context, stepProvider, child) {
              final steps = stepProvider.currentSteps;
              final progress = stepProvider.progressPercentage;
              return _buildStatCard(
                icon: Icons.directions_walk,
                value: '$steps',
                label: 'Steps',
                color: Colors.purple,
                onTap: () {},
              );
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.local_fire_department,
              value: '420',
              label: 'Calories',
              color: Colors.orange,
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SoundGestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthGoals() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Health Goals',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Consumer<StepCounterProvider>(
              builder: (context, stepProvider, child) {
            final steps = stepProvider.currentSteps;
            final progress = stepProvider.progressPercentage;
            return _buildGoalProgress(
              title: 'Daily Steps',
              current: steps,
              goal: 10000,
              icon: Icons.directions_walk,
              color: Colors.purple,
            );
          }),
          const SizedBox(height: 12),
          Consumer<WaterIntakeProvider>(
              builder: (context, waterProvider, child) {
            final currentGlasses = (waterProvider.todayTotalIntake / 250)
                .round(); // Assuming 250ml per glass
            const totalGlasses = 8;
            final progress = (currentGlasses / totalGlasses).clamp(0.0, 1.0);
            return _buildGoalProgress(
              title: 'Water Intake',
              current: currentGlasses,
              goal: totalGlasses,
              icon: Icons.water_drop,
              color: Colors.blue,
              unit: 'glasses',
            );
          }),
          const SizedBox(height: 12),
          _buildGoalProgress(
            title: 'Active Minutes',
            current: 35,
            goal: 60,
            icon: Icons.timer,
            color: Colors.green,
            unit: 'min',
          ),
        ],
      ),
    );
  }

  Widget _buildGoalProgress({
    required String title,
    required int current,
    required int goal,
    required IconData icon,
    required Color color,
    String unit = 'steps',
  }) {
    final progress = (current / goal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$current / $goal $unit',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Change Profile Picture',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF4A90E2)),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                // Handle camera
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: Color(0xFF4A90E2)),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                // Handle gallery
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Remove Photo'),
              onTap: () {
                Navigator.pop(context);
                // Handle remove
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionInfo(SubscriptionService subscriptionService) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.workspace_premium,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Premium Subscription',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Your subscription is active until:',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subscriptionService.expiryDate?.toString().split(' ')[0] ??
                  'Unknown',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SoundOutlinedButton(
                onPressed: () {
                  // Show cancel subscription dialog
                  _showCancelDialog();
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                      color: Theme.of(context).colorScheme.secondary),
                ),
                child: Text(
                  'Cancel Subscription',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumPromo() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Upgrade to Premium',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildPlanOption(
              title: 'Monthly Plan',
              price: '\$4.99',
              period: 'per month',
              onTap: () => _handleSubscribe('monthly'),
            ),
            const SizedBox(height: 8),
            _buildPlanOption(
              title: 'Annual Plan',
              price: '\$39.99',
              period: 'per year',
              isBestValue: true,
              onTap: () => _handleSubscribe('yearly'),
            ),
            const SizedBox(height: 12),
            Text(
              'Premium features include heart rate tracking, unlimited history, data export, and more.',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanOption({
    required String title,
    required String price,
    required String period,
    bool isBestValue = false,
    required VoidCallback onTap,
  }) {
    return SoundInkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$price $period',
                  style: TextStyle(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (isBestValue)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Best Value',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection() {
    final NotificationService _notificationService = NotificationService();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings & Preferences',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSettingTile(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  subtitle: 'Update your personal information',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ProfileSetupScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 60),
                _buildSettingTile(
                    icon: Icons.notifications_outlined,
                    title: 'Notifications',
                    subtitle: 'Manage notification preferences',
                    onTap: () {},
                    trailing: Switch(
                      value: _isNotificationsEnabled,
                      onChanged: (value) async {
                        if (value) {
                          final granted =
                              await _notificationService.enableNotifications();
                          if (granted) {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('notifications_enabled', true);
                            setState(() => _isNotificationsEnabled = true);
                            debugPrint("notifications enabled");
                          } else {
                            // Permission denied — keep toggle off
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('notifications_enabled', false);
                            setState(() => _isNotificationsEnabled = false);
                            debugPrint('notification permission denied');
                          }
                        } else {
                          await _notificationService.disableNotifications();
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('notifications_enabled', false);
                          setState(() => _isNotificationsEnabled = false);
                          debugPrint("notifications disabled");
                        }
                      },
                      activeColor: const Color(0xFF4A90E2),
                    )),
                const Divider(height: 1, indent: 60),
                // _buildSettingTile(
                //   icon: Icons.dark_mode_outlined,
                //   title: 'Dark Mode',
                //   subtitle: 'Toggle dark theme',
                //   onTap: () {},
                //   trailing: Switch(
                //     value: false,
                //     onChanged: (value) {},
                //     activeColor: const Color(0xFF4A90E2),
                //   ),
                // ),
                const Divider(height: 1, indent: 60),
                _buildSettingTile(
                  icon: Icons.lock_outline,
                  title: 'Privacy & Security',
                  subtitle: 'Control your privacy settings',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 60),
                _buildSettingTile(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  subtitle: 'Get help and contact us',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 60),
                _buildSettingTile(
                  icon: Icons.info_outline,
                  title: 'About',
                  subtitle: 'Version 1.0.0',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 60),
                _buildSettingTile(
                  icon: Icons.refresh,
                  title: 'Reset Onboarding',
                  subtitle: 'View onboarding screens again',
                  onTap: () {
                    _resetOnboarding();
                  },
                  iconColor: Colors.orange,
                ),
                const Divider(height: 1, indent: 60),
                _buildSettingTile(
                  icon: Icons.logout,
                  title: 'Sign Out',
                  subtitle: 'Logout from your account',
                  onTap: () {
                    _showSignOutDialog();
                  },
                  iconColor: Colors.red,
                  textColor: Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? subtitle,
    Color? textColor,
    Color? iconColor,
    Widget? trailing,
  }) {
    return SoundInkWell(
      onTap: trailing == null ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (iconColor ?? const Color(0xFF4A90E2)).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 22,
                color: iconColor ?? const Color(0xFF4A90E2),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor ?? Colors.black87,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey[400],
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _resetOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Onboarding reset! Restart the app to see onboarding screens.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out of your account?',
        ),
        actions: [
          SoundTextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          SoundElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to login
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Subscription'),
        content: const Text(
          'Are you sure you want to cancel your premium subscription? You will still have access until the end of your billing period.',
        ),
        actions: [
          SoundTextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No, keep it'),
          ),
          SoundTextButton(
            onPressed: () {
              // Cancel subscription
              final subscriptionService =
                  Provider.of<SubscriptionService>(context, listen: false);
              subscriptionService.cancelSubscription();
              Navigator.pop(context);
            },
            child: Text(
              'Yes, cancel',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSubscribe(String plan) {
    final subscriptionService =
        Provider.of<SubscriptionService>(context, listen: false);

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Simulate API call
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context); // Close loading dialog

      subscriptionService.purchaseSubscription(plan).then((success) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Subscription successful!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to process subscription')),
          );
        }
      });
    });
  }
}
