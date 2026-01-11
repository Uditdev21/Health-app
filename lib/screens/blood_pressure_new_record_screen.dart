import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';
import 'package:health/models/blood_pressure_reading.dart';
import 'package:health/services/sound_service.dart';
import 'package:health/widgets/custom_notification.dart';

class BloodPressureNewRecordScreen extends StatefulWidget {
  const BloodPressureNewRecordScreen({super.key});

  @override
  State<BloodPressureNewRecordScreen> createState() =>
      _BloodPressureNewRecordScreenState();
}

class _BloodPressureNewRecordScreenState
    extends State<BloodPressureNewRecordScreen> {
  int systolic = 100;
  int diastolic = 69;
  int pulse = 70;
  DateTime selectedDate = DateTime.now();
  String notes = '';
  final _soundService = SoundService();
  String? _activeCard; // Track which card is being interacted with
  
  // Track accumulated delta for smoother sliding
  double _accumulatedDelta = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8F6),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3748)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'New record',
          style: TextStyle(
            color: Color(0xFF2D3748),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton(
              onPressed: _saveRecord,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7DC383),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              ),
              child: const Text(
                'Save',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Measurement Cards
            Row(
              children: [
                Expanded(
                  child: _buildMeasurementCard(
                    'systolic',
                    'Systolic',
                    'mmHg',
                    systolic,
                    (value) => setState(() => systolic = value),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildMeasurementCard(
                    'diastolic',
                    'Diastolic',
                    'mmHg',
                    diastolic,
                    (value) => setState(() => diastolic = value),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildMeasurementCard(
                    'pulse',
                    'Pulse',
                    'BPM',
                    pulse,
                    (value) => setState(() => pulse = value),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Status Section
            _buildStatusSection(),

            const SizedBox(height: 30),

            // Date & Time Section
            _buildDateTimeSection(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementCard(
    String id,
    String title,
    String unit,
    int value,
    Function(int) onChanged,
  ) {
    final isActive = _activeCard == id;
    
    return AnimatedScale(
      scale: isActive ? 1.05 : 1.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF7DC383),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isActive ? 0.2 : 0.1),
              blurRadius: isActive ? 15 : 10,
              offset: Offset(0, isActive ? 6 : 4),
            ),
          ],
        ),
        child: GestureDetector(
          onPanStart: (_) {
            setState(() {
              _activeCard = id;
              _accumulatedDelta = 0.0;
            });
          },
          onPanEnd: (_) {
            setState(() => _activeCard = null);
            _soundService.playSliderSound();
          },
          onPanCancel: () {
            setState(() => _activeCard = null);
          },
          onPanUpdate: (details) {
            _accumulatedDelta += details.delta.dy;
            
            // Change value when accumulated delta reaches threshold
            if (_accumulatedDelta.abs() >= 15) {
              if (_accumulatedDelta < 0) {
                // Scrolling up - increase
                onChanged(value + 1);
              } else {
                // Scrolling down - decrease
                onChanged(value - 1);
              }
              _accumulatedDelta = 0.0;
            }
          },
          child: Column(
            children: [
              // Value above (tap to increase)
              GestureDetector(
                onTap: () {
                  onChanged(value + 1);
                  _soundService.playSliderSound();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 100),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                    child: Text(
                      '${value + 1}',
                      key: ValueKey<int>(value + 1),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),

            // Divider line
            Container(
              height: 1,
              width: double.infinity,
              color: Colors.white.withOpacity(0.3),
            ),

            const SizedBox(height: 8), // Reduced spacing

            // Main value (scrollable area) with pop-out animation
            SizedBox(
              height: 60,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return ScaleTransition(
                      scale: Tween<double>(begin: 0.85, end: 1.0).animate(animation),
                      child: FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    '$value',
                    key: ValueKey<int>(value),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8), // Reduced spacing

            // Divider line
            Container(
              height: 1,
              width: double.infinity,
              color: Colors.white.withOpacity(0.3),
            ),

            // Value below (tap to decrease)
            GestureDetector(
              onTap: () {
                onChanged(value - 1);
                _soundService.playSliderSound();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 100),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                  child: Text(
                    '${value - 1}',
                    key: ValueKey<int>(value - 1),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12), // Reduced spacing

            // Title
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14, // Slightly reduced
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 2), // Reduced spacing

            // Unit
            Text(
              unit,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 12, // Slightly reduced
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildStatusSection() {
    final category = _getBloodPressureCategory(systolic, diastolic);

    return Column(
      children: [
        // Status text with info icon
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              category,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.info_outline,
                size: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Range text
        Text(
          'SYS 90–119 and DIA 60–79',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),

        const SizedBox(height: 20),

        // Color scale bar
        Container(
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
          ),
          child: Stack(
            children: [
              // Color segments
              Row(
                children: [
                  Expanded(
                      child: Container(
                          color: const Color(0xFF3B82F6), height: 12)),
                  Expanded(
                      child: Container(
                          color: const Color(0xFF10B981), height: 12)),
                  Expanded(
                      child: Container(
                          color: const Color(0xFFF59E0B), height: 12)),
                  Expanded(
                      child: Container(
                          color: const Color(0xFFEF4444), height: 12)),
                  Expanded(
                      child: Container(
                          color: const Color(0xFFDC2626), height: 12)),
                  Expanded(
                      child: Container(
                          color: const Color(0xFF991B1B), height: 12)),
                ],
              ),

              // Pointer
              Positioned(
                left: _getPointerPosition(),
                bottom: -8,
                child: Container(
                  width: 0,
                  height: 0,
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(width: 6, color: Colors.transparent),
                      right: BorderSide(width: 6, color: Colors.transparent),
                      top: BorderSide(width: 8, color: Colors.black),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeSection() {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Date & Time',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),

            const SizedBox(height: 20),

            // Current selected date & time
            GestureDetector(
              onTap: _showDateTimePicker,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3748),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _formatDateTime(selectedDate),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.edit,
                      color: Colors.white.withOpacity(0.7),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Date picker pills (visual representation)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildDateTimePill(
                      selectedDate.year.toString(), Colors.grey[300]!),
                  const SizedBox(width: 8),
                  _buildDateTimePill(
                      _getMonthName(selectedDate.month), Colors.grey[300]!),
                  const SizedBox(width: 8),
                  _buildDateTimePill(
                      selectedDate.day.toString().padLeft(2, '0'),
                      Colors.grey[300]!),
                  const SizedBox(width: 8),
                  _buildDateTimePill(
                      selectedDate.hour.toString().padLeft(2, '0'),
                      Colors.grey[300]!),
                  const Text(
                    ' : ',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  _buildDateTimePill(
                      selectedDate.minute.toString().padLeft(2, '0'),
                      Colors.grey[300]!),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimePill(String text, Color backgroundColor,
      {Color? textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 10, vertical: 6), // Reduced padding
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor ?? Colors.grey[600],
          fontSize: 14, // Reduced font size
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _getBloodPressureCategory(int systolic, int diastolic) {
    if (systolic < 90 || diastolic < 60) return 'Low';
    if (systolic <= 119 && diastolic <= 79) return 'Normal';
    if (systolic <= 129 && diastolic <= 79) return 'Elevated';
    if (systolic <= 139 || diastolic <= 89) return 'High Stage 1';
    if (systolic <= 179 || diastolic <= 119) return 'High Stage 2';
    return 'Crisis';
  }

  double _getPointerPosition() {
    // Calculate pointer position based on current reading
    // This is a simplified calculation - adjust based on your scale
    return 60.0; // Position under green section for normal reading
  }

  void _saveRecord() {
    final reading = BloodPressureReading(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      systolic: systolic,
      diastolic: diastolic,
      pulse: pulse,
      timestamp: selectedDate,
    );

    Provider.of<BloodPressureReadingsProvider>(context, listen: false)
        .addReading(reading);

    // Show success notification before popping
    CustomNotification.show(
      context,
      message: '🩺 Blood pressure reading saved!',
      type: NotificationType.success,
      duration: const Duration(seconds: 2),
    );
    
    Navigator.pop(context);
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year} ${_getMonthName(dateTime.month)} ${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  void _showDateTimePicker() async {
    // Show date picker first
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7DC383),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2D3748),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      // Show time picker
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDate),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF7DC383),
                onPrimary: Colors.white,
                onSurface: Color(0xFF2D3748),
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        setState(() {
          selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }
}
