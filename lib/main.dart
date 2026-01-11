import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:health/providers/profile_provider.dart';
import 'package:health/screens/home_screen/home_screen.dart';
import 'package:health/screens/heart_rate_screen.dart';
import 'package:health/screens/history_screen.dart';
import 'package:health/screens/onboarding_flow.dart';
import 'package:health/screens/profile_screen.dart';
import 'package:health/screens/analytics_screen/analytics_screen.dart';
import 'package:health/screens/splash_screen.dart';
import 'package:health/services/subscription_service.dart';
import 'package:health/services/sound_service.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:health/models/heart_rate_reading.dart';
import 'package:health/models/blood_pressure_reading.dart';
import 'package:health/models/blood_sugar_reading.dart';
import 'package:health/models/water_intake.dart';
import 'package:health/models/step_counter.dart';
import 'package:health/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:health/screens/water_reminder_screen.dart';
import 'package:health/screens/water_reminder_settings_screen.dart';
import 'package:health/screens/water_detailed_history_screen.dart';
import 'package:health/screens/blood_pressure_new_record_screen.dart';
import 'package:health/screens/blood_sugar_screen.dart';
import 'package:health/screens/blood_sugar_history_screen.dart';
import 'package:health/screens/edit_target_range_screen.dart';
import 'package:health/providers/bmi_provider.dart';
import 'package:health/screens/bmi_screen.dart';
import 'package:health/providers/walking_timer_provider.dart';
import 'package:health/providers/activity_records_provider.dart';
import 'package:health/screens/records_screen.dart';

// Add this provider class if it's not already defined
class HeartRateReadingsProvider extends ChangeNotifier {
  final List<HeartRateReading> _readings = [];

  List<HeartRateReading> get readings => List.unmodifiable(_readings);

  void addReading(HeartRateReading reading) {
    _readings.add(reading);
    notifyListeners();
  }

  int get readingsCount => _readings.length;

  HeartRateReading? get latestReading =>
      _readings.isNotEmpty ? _readings.last : null;
}

// Add Blood Pressure readings provider
class BloodPressureReadingsProvider extends ChangeNotifier {
  List<BloodPressureReading> _readings = [];

  List<BloodPressureReading> get readings => List.unmodifiable(_readings);
  BloodPressureReadingsProvider() {
    loadFromPreferences();
  }

  void addReading(BloodPressureReading reading) {
    _readings.add(reading);
    _saveToPreferences();
    notifyListeners();
  }

  Future<void> loadFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final recordsString = prefs.getString('blood_pressure_records');

    if (recordsString == null) return;

    try {
      final List decoded = jsonDecode(recordsString);
      _readings = decoded.map((e) => BloodPressureReading.fromJson(e)).toList();
    } catch (e) {
      // corrupted old format → wipe it
      print("Invalid JSON, clearing and resetting prefs");
      prefs.remove('blood_pressure_records');
      _readings = [];
    }
    notifyListeners();
  }

  Future<void> _saveToPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final recordsJson = _readings.map((record) => record.toJson()).toList();
    print("blood pressure records saved: $recordsJson");
    await prefs.setString(
      'blood_pressure_records',
      jsonEncode(_readings.map((e) => e.toJson()).toList()),
    );
    // await prefs.setDouble('daily_goal_ml', _dailyGoalInML); // Save goal
  }

  int get readingsCount => _readings.length;

  BloodPressureReading? get latestReading =>
      _readings.isNotEmpty ? _readings.last : null;
}

// Add Blood Sugar readings provider
class BloodSugarReadingsProvider extends ChangeNotifier {
  List<BloodSugarReading> _readings = [];

  List<BloodSugarReading> get readings => List.unmodifiable(_readings);

  BloodSugarReadingsProvider() {
    loadFromPreferences();
  }

  void addReading(BloodSugarReading reading) {
    _readings.add(reading);
    _saveToPreferences();
    notifyListeners();
  }

  int get readingsCount => _readings.length;
  Future<void> loadFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final recordsString = prefs.getString('blood_sugar_records');

    if (recordsString == null) return;

    try {
      final List decoded = jsonDecode(recordsString);
      _readings = decoded.map((e) => BloodSugarReading.fromJson(e)).toList();
    } catch (e) {
      // corrupted old format → wipe it
      print("Invalid JSON, clearing and resetting prefs");
      prefs.remove('blood_sugar_records');
      _readings = [];
    }
    notifyListeners();
  }

  Future<void> _saveToPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final recordsJson = _readings.map((record) => record.toJson()).toList();
    print("blood pressure records saved: $recordsJson");
    await prefs.setString(
      'blood_sugar_records',
      jsonEncode(_readings.map((e) => e.toJson()).toList()),
    );
  }

  BloodSugarReading? get latestReading =>
      _readings.isNotEmpty ? _readings.last : null;

  double? getAverageForDays(int days) {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));

    final recentReadings = _readings
        .where((reading) =>
            reading.timestamp.isAfter(startDate) &&
            reading.timestamp.isBefore(now))
        .toList();

    if (recentReadings.isEmpty) return null;

    final sum =
        recentReadings.fold<double>(0, (sum, reading) => sum + reading.value);
    return sum / recentReadings.length;
  }
}

// Add Water intake tracking provider
class WaterIntakeProvider extends ChangeNotifier {
  List<WaterIntake> _records = [];
  double _dailyGoalInML = 2000; // Make it changeable instead of final
  final NotificationService _notificationService = NotificationService();

  List<WaterIntake> get records => List.unmodifiable(_records);
  double get dailyGoal => _dailyGoalInML;

  WaterIntakeProvider() {
    loadFromPreferences();
  }

  // Add method to change daily goal
  void updateDailyGoal(double newGoalInML) {
    _dailyGoalInML = newGoalInML;
    _saveToPreferences();
    notifyListeners();
  }

  void addWaterIntake(WaterIntake intake) {
    _records.add(intake);
    _saveToPreferences();
    notifyListeners();

    // Check if goal is reached and show celebration
    if (todayTotalIntake >= _dailyGoalInML && !_isGoalReachedToday()) {
      _showGoalAchievedNotification();
    }
  }

  void removeWaterIntake(double amountInML) {
    final today = DateTime.now();

    // Find today's records sorted by timestamp (newest first)
    final todayRecords = _records
        .where((record) =>
            record.timestamp.year == today.year &&
            record.timestamp.month == today.month &&
            record.timestamp.day == today.day)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (todayRecords.isEmpty) return;

    double remainingToRemove = amountInML;
    List<WaterIntake> recordsToRemove = [];

    // Remove from most recent records
    for (var record in todayRecords) {
      if (remainingToRemove <= 0) break;

      if (record.amountInML <= remainingToRemove) {
        // Remove entire record
        recordsToRemove.add(record);
        remainingToRemove -= record.amountInML;
      } else {
        // Partially remove from this record
        final newAmount = record.amountInML - remainingToRemove;
        final updatedRecord = record.copyWith(amountInML: newAmount);

        // Remove old record and add updated one
        recordsToRemove.add(record);
        _records.add(updatedRecord);
        remainingToRemove = 0;
      }
    }

    // Remove the marked records
    for (var record in recordsToRemove) {
      _records.remove(record);
    }

    _saveToPreferences();
    notifyListeners();
  }

  double get todayTotalIntake {
    final today = DateTime.now();
    return _records
        .where((record) =>
            record.timestamp.year == today.year &&
            record.timestamp.month == today.month &&
            record.timestamp.day == today.day)
        .fold(0, (sum, record) => sum + record.amountInML);
  }

  double get completionPercentage =>
      (todayTotalIntake / _dailyGoalInML * 100).clamp(0, 100);

  int get todayIntakeCount {
    final today = DateTime.now();
    return _records
        .where((record) =>
            record.timestamp.year == today.year &&
            record.timestamp.month == today.month &&
            record.timestamp.day == today.day)
        .length;
  }

  List<WaterIntake> get todayIntakes {
    final today = DateTime.now();
    return _records
        .where((record) =>
            record.timestamp.year == today.year &&
            record.timestamp.month == today.month &&
            record.timestamp.day == today.day)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  double get remainingIntake =>
      (_dailyGoalInML - todayTotalIntake).clamp(0, double.infinity);

  String get nextReminderTime {
    final now = DateTime.now();
    final nextHour = now.add(const Duration(hours: 2));
    return '${nextHour.hour.toString().padLeft(2, '0')}:${nextHour.minute.toString().padLeft(2, '0')}';
  }

  bool _isGoalReachedToday() {
    final today = DateTime.now();
    final todayRecords = _records
        .where((record) =>
            record.timestamp.year == today.year &&
            record.timestamp.month == today.month &&
            record.timestamp.day == today.day)
        .toList();

    double runningTotal = 0;
    for (var record in todayRecords) {
      runningTotal += record.amountInML;
      if (runningTotal >= _dailyGoalInML) {
        return true;
      }
    }
    return false;
  }

  void _showGoalAchievedNotification() {
    _notificationService.showWaterGoalAchieved();
  }

  void scheduleReminders() {
    _notificationService.scheduleWaterReminders();
  }

  Future<void> loadFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    // Load daily goal (safe fallback)
    _dailyGoalInML = prefs.getDouble('daily_goal_ml') ?? 2000.0;

    final recordsString = prefs.getString('water_intake_records');

    if (recordsString != null && recordsString.isNotEmpty) {
      try {
        final List decoded = jsonDecode(recordsString);
        _records = decoded.map((e) => WaterIntake.fromJson(e)).toList();
      } catch (e) {
        // If jsonDecode fails due to old/broken format → wipe records
        print("Invalid JSON in water_intake_records → Resetting");

        await prefs.remove('water_intake_records');
        _records = [];
      }
    } else {
      _records = [];
    }

    notifyListeners();
  }

  Future<void> _saveToPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final jsonString = jsonEncode(
      _records.map((record) => record.toJson()).toList(),
    );

    await prefs.setString('water_intake_records', jsonString);
    await prefs.setDouble('daily_goal_ml', _dailyGoalInML);
  }
}

List<CameraDescription> cameras = [];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification service and profile provider instance
  final profileProvider = ProfileProvider();

  try {
    await NotificationService().init();
  } catch (e) {
    debugPrint('Error initializing notification service: $e');
  }

  try {
    await profileProvider.initilizeProfile();
  } catch (e) {
    debugPrint('Error initializing profile: $e');
  }

  try {
    cameras = await availableCameras();
  } on CameraException catch (e) {
    print('Camera error: ${e.description}');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WaterIntakeProvider()),
        ChangeNotifierProvider(create: (_) => StepCounterProvider()),
        ChangeNotifierProvider(create: (_) => HeartRateReadingsProvider()),
        ChangeNotifierProvider(create: (_) => BloodPressureReadingsProvider()),
        ChangeNotifierProvider(create: (_) => BloodSugarReadingsProvider()),
        ChangeNotifierProvider(create: (_) => BmiProvider()),
        ChangeNotifierProvider(create: (_) => WalkingTimerProvider()),
        ChangeNotifierProvider(create: (_) => ActivityRecordsProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionService()),
        ChangeNotifierProvider.value(value: profileProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Fresh, calming color palette for health app
    const Color mintGreen = Color(0xFF6CD4C4); // Mint/teal as primary color
    const Color peachAccent = Color(0xFFFFB695); // Warm peach as accent
    const Color lightBackground = Color(0xFFF8F9FA); // Off-white background
    const Color cardBackground = Color(0xFFEDF2F4); // Light gray for cards
    const Color darkMint = Color(0xFF3AA896); // Deeper mint for emphasis

    return MaterialApp(
      title: 'Health Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.light(
          primary: mintGreen,
          secondary: peachAccent,
          background: lightBackground,
          surface: lightBackground,
          onPrimary: Colors.white,
          onSecondary: Colors.black87,
          primaryContainer: cardBackground,
          secondaryContainer: cardBackground.withOpacity(0.7),
          tertiary: darkMint,
        ),
        scaffoldBackgroundColor: lightBackground,
        cardColor: cardBackground,
        cardTheme: CardThemeData(
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.1),
          color: cardBackground,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBackground,
          foregroundColor: darkMint,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: darkMint,
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: lightBackground,
          indicatorColor: mintGreen.withOpacity(0.2),
          labelTextStyle: MaterialStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
          iconTheme: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return IconThemeData(color: mintGreen);
            }
            return IconThemeData(color: Colors.grey.shade600);
          }),
          elevation: 3,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.black12,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: mintGreen,
            foregroundColor: Colors.white,
            elevation: 1,
            shadowColor: Colors.black26,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: mintGreen,
            side: BorderSide(color: mintGreen),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: mintGreen,
          ),
        ),
        textTheme: TextTheme(
          titleLarge: TextStyle(color: darkMint, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(color: darkMint),
          bodyLarge: TextStyle(color: Colors.grey.shade800),
          bodyMedium: TextStyle(color: Colors.grey.shade700),
        ),
        useMaterial3: true,
      ),
      // Dark theme is also a light theme to maintain consistency
      darkTheme: ThemeData.light().copyWith(
        // ...same theme settings as above, but we don't need to repeat them
        colorScheme: ColorScheme.light(
          primary: mintGreen,
          secondary: peachAccent,
          background: lightBackground,
          surface: lightBackground,
          onPrimary: Colors.white,
          onSecondary: Colors.black87,
        ),
        scaffoldBackgroundColor: lightBackground,
        cardColor: cardBackground,
      ),
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {
        '/home': (context) => const MainScreen(),
        '/onboarding': (context) => const OnboardingFlow(),
        '/heart-rate': (context) => const HeartRateScreen(),
        '/history': (context) => const HistoryScreen(),
        '/analytics': (context) => const AnalyticsScreen(),
        '/water-reminder': (context) => const WaterReminderScreen(),
        '/water-reminder-settings': (context) =>
            const WaterReminderSettingsScreen(),
        '/water-detailed-history': (context) =>
            const WaterDetailedHistoryScreen(),
        '/blood-pressure-new-record': (context) =>
            const BloodPressureNewRecordScreen(),
        '/blood-sugar': (context) => const BloodSugarScreen(),
        '/blood-sugar-history': (context) => const BloodSugarHistoryScreen(),
        '/edit-target-range': (context) => const EditTargetRangeScreen(),
        '/bmi': (context) => const BmiScreen(),
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final _soundService = SoundService();

  final List<Widget> _screens = [
    const HomeScreen(),
    const AnalyticsScreen(),
    const RecordsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          _soundService.playButtonClick();
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Records',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
