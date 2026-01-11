import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';
import 'package:health/models/blood_sugar_reading.dart';
import 'package:health/screens/edit_target_range_screen.dart';
import 'package:health/widgets/sound_buttons.dart';
import 'package:health/widgets/custom_notification.dart';
import 'package:intl/intl.dart';

class BloodSugarNewRecordScreen extends StatefulWidget {
  const BloodSugarNewRecordScreen({super.key});

  @override
  State<BloodSugarNewRecordScreen> createState() =>
      _BloodSugarNewRecordScreenState();
}

class _BloodSugarNewRecordScreenState extends State<BloodSugarNewRecordScreen> {
  double bloodSugarValue = 4.4;
  String selectedUnit = 'mmol/L';
  String selectedState = 'Default';
  DateTime selectedDate = DateTime.now();
  String notes = '';

  // Target ranges based on medical standards (mmol/L)
  Map<String, Map<String, double>> targetRanges = {
    'Default': {
      'lowThreshold': 3.9,
      'normalMin': 3.9,
      'normalMax': 5.6,
      'preDiabetesMax': 6.9,
    },
    'Before Meal': {
      'lowThreshold': 3.9,
      'normalMin': 3.9,
      'normalMax': 5.6,  // Fasting normal range
      'preDiabetesMax': 6.9,
    },
    'After Meal': {
      'lowThreshold': 3.9,
      'normalMin': 3.9,
      'normalMax': 7.8,  // After meal (2 hours) normal range
      'preDiabetesMax': 11.0,
    },
    'Fasting': {
      'lowThreshold': 3.9,
      'normalMin': 3.9,
      'normalMax': 5.6,  // Fasting normal range
      'preDiabetesMax': 6.9,
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8F6),
        elevation: 0,
        leading: SoundIconButton(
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
            child: SoundElevatedButton(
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
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Date & Time Card
            _buildDateTimeCard(),
            const SizedBox(height: 16),

            // State Card
            _buildStateCard(),
            const SizedBox(height: 24),

            // Unit Toggle
            _buildUnitToggle(),
            const SizedBox(height: 32),

            // Value Display and Slider
            _buildValueSection(),
            const SizedBox(height: 24),

            // Status and Range
            _buildStatusSection(),
            const SizedBox(height: 24),

            // Color Range Indicator
            _buildRangeIndicator(),
            const SizedBox(height: 32),

            // Edit Target Range
            _buildEditTargetRange(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeCard() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: _showDateTimePicker,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Date & Time',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3748),
                ),
              ),
              Row(
                children: [
                  Text(
                    DateFormat('yy-MM-dd HH:mm').format(selectedDate),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStateCard() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: _showStateDialog,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'State',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3748),
                ),
              ),
              Row(
                children: [
                  Text(
                    selectedState,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.star,
                    size: 16,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnitToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton('mg/dL', selectedUnit == 'mg/dL'),
          _buildToggleButton('mmol/L', selectedUnit == 'mmol/L'),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String unit, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedUnit = unit;
          // Convert value when unit changes
          if (unit == 'mg/dL' && bloodSugarValue <= 10) {
            bloodSugarValue = bloodSugarValue * 18;
          } else if (unit == 'mmol/L' && bloodSugarValue > 10) {
            bloodSugarValue = bloodSugarValue / 18;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7DC383) : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          unit,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[600],
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildValueSection() {
    return Column(
      children: [
        // Large value display
        Text(
          bloodSugarValue.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 72,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 24),

        // Slider
        _buildSlider(),
      ],
    );
  }

  Widget _buildSlider() {
    final currentRanges = targetRanges[selectedState]!;
    final minValue = selectedUnit == 'mmol/L' ? 3.5 : 63.0;
    final maxValue = selectedUnit == 'mmol/L'
        ? (currentRanges['preDiabetesMax']! + 1.0)
        : // Extend beyond pre-diabetes range
        ((currentRanges['preDiabetesMax']! + 1.0) * 18);

    return Column(
      children: [
        // Slider
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            activeTrackColor: _getCategoryColor(_getBloodSugarCategory(
                bloodSugarValue, selectedUnit, selectedState)),
            inactiveTrackColor: Colors.grey[300],
            thumbColor: _getCategoryColor(_getBloodSugarCategory(
                bloodSugarValue, selectedUnit, selectedState)),
          ),
          child: Slider(
            value: bloodSugarValue.clamp(minValue, maxValue),
            min: minValue,
            max: maxValue,
            divisions: selectedUnit == 'mmol/L' ? 50 : 100,
            onChanged: (value) {
              setState(() {
                bloodSugarValue = value;
              });
            },
          ),
        ),

        // Scale labels - dynamic based on current ranges
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                minValue.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                selectedUnit == 'mmol/L'
                    ? currentRanges['normalMin']!.toStringAsFixed(1)
                    : (currentRanges['normalMin']! * 18).toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                selectedUnit == 'mmol/L'
                    ? ((currentRanges['normalMin']! +
                                currentRanges['normalMax']!) /
                            2)
                        .toStringAsFixed(1)
                    : (((currentRanges['normalMin']! +
                                    currentRanges['normalMax']!) /
                                2) *
                            18)
                        .toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                selectedUnit == 'mmol/L'
                    ? currentRanges['normalMax']!.toStringAsFixed(1)
                    : (currentRanges['normalMax']! * 18).toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                maxValue.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusSection() {
    final category =
        _getBloodSugarCategory(bloodSugarValue, selectedUnit, selectedState);
    final currentRanges = targetRanges[selectedState]!;
    final range = selectedUnit == 'mmol/L'
        ? '${currentRanges['normalMin']!.toStringAsFixed(1)} ~ ${currentRanges['normalMax']!.toStringAsFixed(1)}'
        : '${(currentRanges['normalMin']! * 18).toStringAsFixed(0)} ~ ${(currentRanges['normalMax']! * 18).toStringAsFixed(0)}';

    return Column(
      children: [
        Text(
          category,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: _getCategoryColor(category),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          range,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildRangeIndicator() {
    return Column(
      children: [
        // Color segments
        Container(
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Expanded(
                  child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF3B82F6),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(6),
                    bottomLeft: Radius.circular(6),
                  ),
                ),
                height: 12,
              )),
              Expanded(
                  child: Container(color: const Color(0xFF10B981), height: 12)),
              Expanded(
                  child: Container(color: const Color(0xFFF59E0B), height: 12)),
              Expanded(
                  child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(6),
                    bottomRight: Radius.circular(6),
                  ),
                ),
                height: 12,
              )),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Pointer
        Align(
          alignment: Alignment(_getPointerPosition(), 0),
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
    );
  }

  Widget _buildEditTargetRange() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const EditTargetRangeScreen(),
          ),
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.edit,
            size: 20,
            color: Colors.grey[500],
          ),
          const SizedBox(width: 8),
          
        ],
      ),
    );
  }

  String _getBloodSugarCategory(double value, String unit, String state) {
    final currentRanges = targetRanges[state]!;
    double adjustedValue = value;

    // Convert to mmol/L for comparison if needed
    if (unit == 'mg/dL') {
      adjustedValue = value / 18;
    }

    if (adjustedValue < currentRanges['lowThreshold']!) return 'Low';
    if (adjustedValue <= currentRanges['normalMax']!) return 'Normal';
    if (adjustedValue <= currentRanges['preDiabetesMax']!)
      return 'Prediabetes';
    return 'Diabetes';
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Low':
        return const Color(0xFF3B82F6); // Blue
      case 'Normal':
        return const Color(0xFF10B981); // Green
      case 'Prediabetes':
      case 'Pre-diabetes':
        return const Color(0xFFF59E0B); // Orange
      case 'Diabetes':
        return const Color(0xFFEF4444); // Red
      default:
        return const Color(0xFF2D3748); // Default dark
    }
  }

  double _getPointerPosition() {
    // Calculate pointer position based on current reading and category
    final category =
        _getBloodSugarCategory(bloodSugarValue, selectedUnit, selectedState);
    switch (category) {
      case 'Low':
        return -0.5;
      case 'Normal':
        return -0.16;
      case 'Prediabetes':
      case 'Pre-diabetes':
        return 0.16;
      case 'Diabetes':
        return 0.5;
      default:
        return 0;
    }
  }

  void _showDateTimePicker() async {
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

  void _showStateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select State'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children:
              ['Default', 'Before Meal', 'After Meal', 'Fasting'].map((state) {
            return ListTile(
              title: Text(state),
              onTap: () {
                setState(() {
                  selectedState = state;
                });
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _saveRecord() {
    final reading = BloodSugarReading(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      value: bloodSugarValue,
      unit: selectedUnit,
      mealType: selectedState,
      timestamp: selectedDate,
      notes: notes,
    );

    Provider.of<BloodSugarReadingsProvider>(context, listen: false)
        .addReading(reading);

    // Show success notification before popping
    CustomNotification.show(
      context,
      message: 'Blood sugar reading saved!',
      type: NotificationType.success,
      duration: const Duration(seconds: 2),
    );
    
    Navigator.pop(context);
  }
}
