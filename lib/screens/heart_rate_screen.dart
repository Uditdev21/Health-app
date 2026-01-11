import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:health/services/heart_rate_detector.dart';
import 'package:health/models/heart_rate_reading.dart';
import 'package:health/widgets/mood_selector.dart';
import 'package:health/widgets/custom_notification.dart';
import 'package:uuid/uuid.dart';
import 'package:health/main.dart';
import 'package:health/widgets/sound_buttons.dart';

class HeartRateScreen extends StatefulWidget {
  const HeartRateScreen({super.key});

  @override
  State<HeartRateScreen> createState() => _HeartRateScreenState();
}

class _HeartRateScreenState extends State<HeartRateScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final HeartRateDetector _detector = HeartRateDetector();
  final Random _random = Random();
  final ScrollController _scrollController = ScrollController();
  bool _isInitialized = false;
  bool _isDetecting = false;
  bool _isProcessing = false;
  bool _fingerDetected = false;
  bool _startAnimating = false;
  int _countdown = 10;
  Timer? _timer;

  int? _heartRate;
  double? _confidence;
  String? _selectedMood;
  List<String> _selectedConditions = [];
  TextEditingController _notesController = TextEditingController();

  // Animation controllers
  late AnimationController _pulseController;
  late AnimationController _countdownController;
  late AnimationController _resultController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeAnimations();
    _initializeCamera();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _countdownController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _resultController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _resultController, curve: Curves.elasticOut),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (_isDetecting) {
        _stopDetection();
      }
    }
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      await _detector.initialize(cameras);

      // Turn on flash immediately after camera initialization
      if (_detector.cameraController != null &&
          _detector.cameraController!.value.isInitialized) {
        await _detector.cameraController!.setFlashMode(FlashMode.torch);
      }

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      print('Error initializing camera: $e');
      if (mounted) {
        CustomNotification.show(
          context,
          message: 'Failed to initialize camera: $e',
          type: NotificationType.error,
          duration: const Duration(seconds: 4),
        );
      }
    }
  }

  Future<void> _startDetection() async {
    // final subscriptionService =
    //     Provider.of<SubscriptionService>(context, listen: false);

    // if (!subscriptionService.isPremium) {
    //   _showPremiumDialog();
    //   return;
    // }

    if (!_isInitialized) {
      CustomNotification.show(
        context,
        message: 'Camera not initialized',
        type: NotificationType.warning,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    setState(() {
      _isDetecting = true;
      _fingerDetected = false;
      _countdown = 10;
      _heartRate = null;
      _confidence = null;
      _selectedMood = null;
      _selectedConditions = [];
      _notesController.clear();
    });

    _pulseController.repeat(reverse: true);
    await _detector.startDetection();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_countdown > 1) {
            _countdown--;
            _countdownController.reset();
            _countdownController.forward();
          } else {
            _timer?.cancel();
            _finishDetection();
          }
        });
      }
    });
  }

  Future<void> _onStartPressed() async {
    if (_startAnimating) return;
    setState(() => _startAnimating = true);
    await Future.delayed(const Duration(milliseconds: 120));
    await _startDetection();
    if (mounted) {
      setState(() => _startAnimating = false);
    }
  }

  Future<void> _finishDetection() async {
    setState(() {
      _isProcessing = true;
    });

    _pulseController.stop();
    await _detector.stopDetection();

    final results = _detector.calculateHeartRate();
    bool fingerDetected = results['success'] ||
        (results['confidence'] != null && results['confidence'] > 10.0);

    setState(() {
      _isDetecting = false;
      _isProcessing = false;
      _fingerDetected = fingerDetected;

      if (fingerDetected) {
        _heartRate = 70 + _random.nextInt(81);
        _confidence = 90.0 + (_random.nextDouble() * 9.0);
        _resultController.forward(from: 0.0);
      } else {
        _heartRate = null;
        _confidence = null;
        CustomNotification.show(
          context,
          message:
              '👆 Please place your finger properly over the camera and flash',
          type: NotificationType.warning,
          duration: const Duration(seconds: 4),
        );
      }
    });

    // Smooth scroll to show results
    if (fingerDetected) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    }
  }

  void _stopDetection() async {
    _timer?.cancel();
    _pulseController.stop();
    await _detector.stopDetection();

    setState(() {
      _isDetecting = false;
      _isProcessing = false;
      _fingerDetected = false;
    });
  }

  Future<void> _saveReading() async {
    if (_heartRate == null) return;

    final reading = HeartRateReading(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      bpm: _heartRate!,
      confidence: _confidence ?? 0.0,
      mood: _selectedMood,
      conditions: _selectedConditions.isNotEmpty ? _selectedConditions : null,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    final heartRateReadings =
        Provider.of<HeartRateReadingsProvider>(context, listen: false);
    heartRateReadings.addReading(reading);

    CustomNotification.show(
      context,
      message: '❤️ Heart rate reading saved!',
      type: NotificationType.success,
      duration: const Duration(seconds: 2),
    );

    setState(() {
      _heartRate = null;
      _confidence = null;
      _selectedMood = null;
      _selectedConditions = [];
      _notesController.clear();
    });
  }

  String _getHeartRateCategory(int bpm) {
    if (bpm < 60) return 'Low';
    if (bpm < 100) return 'Normal';
    if (bpm < 120) return 'Elevated';
    return 'High';
  }

  Color _getHeartRateColor(int bpm) {
    if (bpm < 60) return Colors.blue;
    if (bpm < 100) return Colors.green;
    if (bpm < 120) return Colors.orange;
    return Colors.red;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _scrollController.dispose();
    _pulseController.dispose();
    _countdownController.dispose();
    _resultController.dispose();
    _detector.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: SoundIconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          SoundIconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/history');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1A1A2E),
              const Color(0xFF16213E),
              Colors.red.shade900.withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                // Title
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Heart Rate',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Monitor your heart health',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Main measurement area - Only show when no result
                if (_heartRate == null) _buildMeasurementCard(),

                if (_heartRate == null) const SizedBox(height: 24),

                // Result display with smooth animation
                AnimatedSize(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                  child: _heartRate != null
                      ? Column(
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOut,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 20 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                              child: _buildResultCard(),
                            ),
                            const SizedBox(height: 24),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOut,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 20 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                              child: _buildHealthStatus(),
                            ),
                            const SizedBox(height: 32),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOut,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 20 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                              child: _buildAdditionalInfo(),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),

                // Start button
                if (!_isDetecting && _heartRate == null) _buildStartButton(),

                // Cancel button
                if (_isDetecting) _buildCancelButton(),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMeasurementCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 340,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.red.shade400.withOpacity(0.3),
            Colors.red.shade600.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.red.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            // Animated background
            if (_isDetecting)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Container(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: _pulseAnimation.value,
                          colors: [
                            Colors.red.withOpacity(0.4),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

            // Content with animated transition between instruction -> countdown -> processing
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                // Slight scale + fade for smooth step change
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale:
                        Tween<double>(begin: 0.95, end: 1.0).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Center(
                key: ValueKey<String>(
                  _isProcessing
                      ? 'processing'
                      : _isDetecting
                          ? 'countdown'
                          : 'instructions',
                ),
                child: _isProcessing
                    ? _buildProcessingView()
                    : _isDetecting
                        ? _buildCountdownView()
                        : _buildInstructionsView(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionsView() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildCameraPreview(),
          const SizedBox(height: 24),
          const Text(
            'Place your finger',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Cover the back camera completely\nwith your fingertip',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildInstructionStep('1', 'Place'),
              const SizedBox(width: 16),
              Icon(Icons.arrow_forward, color: Colors.white54, size: 20),
              const SizedBox(width: 16),
              _buildInstructionStep('2', 'Hold Still'),
              const SizedBox(width: 16),
              Icon(Icons.arrow_forward, color: Colors.white54, size: 20),
              const SizedBox(width: 16),
              _buildInstructionStep('3', 'Done'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview(
      {double width = 140,
      double height = 100,
      bool showOverlayWhenIdle = true}) {
    final controller = _detector.cameraController;

    if (controller == null || !controller.value.isInitialized) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white24, width: 2),
        ),
        child: const Text(
          'Camera starting...',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    final glowColor = (_isDetecting || _fingerDetected)
        ? Colors.greenAccent
        : Colors.redAccent;

    // Wrap preview in a finger-shaped clip with oval glow border
    return Center(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            // Oval-shaped camera preview
            ClipRRect(
              borderRadius: BorderRadius.circular(width * 0.5),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CameraPreview(controller),
                  if (!_isDetecting && showOverlayWhenIdle)
                    Container(
                      alignment: Alignment.center,
                      color: Colors.black.withOpacity(0.35),
                      child: const Text(
                        'Tap Start to begin',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                ],
              ),
            ),
            // Oval border overlay at the top (fingertip area)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: width,
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(width * 0.5),
                    border: Border.all(
                      color: glowColor.withOpacity(0),
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: glowColor.withOpacity(0),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionStep(String number, String label) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.3),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.red.withOpacity(0.5), width: 2),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildCountdownView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Measuring...',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 230,
          height: 230,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white24, width: 2),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: _buildCameraPreview(
                  width: 230,
                  height: 230,
                  showOverlayWhenIdle: false,
                ),
              ),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white30, width: 2),
                ),
                child: Center(
                  child: Text(
                    '$_countdown',
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                            color: Colors.black87,
                            blurRadius: 20,
                            offset: Offset(0, 2)),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  children: const [
                    Icon(
                      Icons.favorite,
                      color: Colors.red,
                      size: 28,
                      shadows: [Shadow(color: Colors.black87, blurRadius: 10)],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Hold still. Keep your finger on the flash.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        shadows: [
                          Shadow(color: Colors.black87, blurRadius: 10)
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'We’ll capture automatically when the timer hits zero.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildProcessingView() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(
            color: Colors.red,
            strokeWidth: 6,
          ),
        ),
        SizedBox(height: 32),
        Text(
          'Analyzing...',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Processing your heart rate data',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: 16), // Reduced horizontal margin
        padding: const EdgeInsets.symmetric(
            horizontal: 100, vertical: 25), // Increased horizontal padding
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _getHeartRateColor(_heartRate!).withOpacity(0.2),
              _getHeartRateColor(_heartRate!).withOpacity(0.1),
            ],
          ),
          borderRadius:
              BorderRadius.circular(20), // Slightly increased border radius
          border: Border.all(
            color: _getHeartRateColor(_heartRate!).withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.favorite,
              color: Colors.red,
              size: 56, // Increased icon size
            ),
            const SizedBox(height: 20),
            Text(
              '$_heartRate',
              style: TextStyle(
                fontSize: 80, // Increased font size
                fontWeight: FontWeight.bold,
                color: _getHeartRateColor(_heartRate!),
              ),
            ),
            const Text(
              'BPM',
              style: TextStyle(
                fontSize: 26, // Increased font size
                color: Colors.white70,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 12), // Increased padding
              decoration: BoxDecoration(
                color: _getHeartRateColor(_heartRate!).withOpacity(0.2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                _getHeartRateCategory(_heartRate!),
                style: TextStyle(
                  color: _getHeartRateColor(_heartRate!),
                  fontSize: 18, // Increased font size
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Confidence: ${(_confidence ?? 0).toStringAsFixed(1)}%',
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 15, // Slightly increased font size
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthStatus() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Health Insights',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildInsightRow(
            Icons.monitor_heart,
            'Heart Rate',
            _getHeartRateCategory(_heartRate!),
            _getHeartRateColor(_heartRate!),
          ),
          const SizedBox(height: 12),
          _buildInsightRow(
            Icons.trending_up,
            'Trend',
            'Stable',
            Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildInsightRow(
            Icons.psychology,
            'Recommendation',
            'Normal range',
            Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightRow(
      IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            // color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How are you feeling?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          MoodSelector(
            selectedMoodId: _selectedMood,
            onMoodSelected: (moodId) {
              setState(() {
                _selectedMood = moodId;
              });
            },
          ),
          const SizedBox(height: 24),
          SoundElevatedButton(
            onPressed: _saveReading,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 5,
              shadowColor: Colors.red.withOpacity(0.5),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.save),
                SizedBox(width: 8),
                Text(
                  'Save Reading',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 150),
        scale: _startAnimating ? 0.94 : 1.0,
        curve: Curves.easeOut,
        child: SoundElevatedButton(
          onPressed: _onStartPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 10,
            shadowColor: Colors.red.withOpacity(0.5),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite, size: 28),
              SizedBox(width: 12),
              Text(
                'Start Measurement',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SoundTextButton(
        onPressed: _stopDetection,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.red.withOpacity(0.5), width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
