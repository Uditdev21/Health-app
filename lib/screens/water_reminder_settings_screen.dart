import 'package:flutter/material.dart';
import 'package:health/widgets/sound_buttons.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';

class WaterReminderSettingsScreen extends StatefulWidget {
  const WaterReminderSettingsScreen({super.key});

  @override
  State<WaterReminderSettingsScreen> createState() =>
      _WaterReminderSettingsScreenState();
}

class _WaterReminderSettingsScreenState
    extends State<WaterReminderSettingsScreen> {
  // Default reminder settings
  final Map<String, ReminderSetting> _reminders = {
    'After Wake up': ReminderSetting('08:30', true),
    'Before Breakfast': ReminderSetting('08:50', true),
    'After Breakfast': ReminderSetting('09:50', true),
    'Before Lunch': ReminderSetting('11:30', true),
    'After Lunch': ReminderSetting('13:30', true),
    'Before Dinner': ReminderSetting('17:30', false),
    'After Dinner': ReminderSetting('19:30', false),
    'Before Sleep': ReminderSetting('21:30', false),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF0F4F3), // Light greyish-green background
      appBar: AppBar(
        backgroundColor: const Color(0xFFF0F4F3),
        elevation: 0,
        leading: SoundIconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3748)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Reminder Settings',
          style: TextStyle(
            color: Color(0xFF2D3748),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'Set your daily water reminders',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _reminders.length,
                      itemBuilder: (context, index) {
                        final entry = _reminders.entries.elementAt(index);
                        return _buildReminderCard(entry.key, entry.value);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Save Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: SoundElevatedButton(
                onPressed: _saveReminders,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF48BB78),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  'Save Reminders',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(String label, ReminderSetting setting) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF718096),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => _selectTime(label, setting),
                      child: Text(
                        setting.time,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Transform.scale(
                scale: 1.2,
                child: Switch(
                  value: setting.isEnabled,
                  onChanged: (value) {
                    setState(() {
                      setting.isEnabled = value;
                    });
                  },
                  activeColor: const Color(0xFF48BB78),
                  activeTrackColor: const Color(0xFF48BB78).withOpacity(0.3),
                  inactiveThumbColor: Colors.grey[400],
                  inactiveTrackColor: Colors.grey[300],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectTime(String label, ReminderSetting setting) async {
    final currentTime = TimeOfDay(
      hour: int.parse(setting.time.split(':')[0]),
      minute: int.parse(setting.time.split(':')[1]),
    );

    final TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: currentTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF48BB78),
              onSurface: Color(0xFF2D3748),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedTime != null) {
      setState(() {
        setting.time =
            '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  void _saveReminders() {
    // Get enabled reminders
    final enabledReminders = _reminders.entries
        .where((entry) => entry.value.isEnabled)
        .map((entry) => '${entry.key}: ${entry.value.time}')
        .toList();

    // Schedule notifications with water provider
    Provider.of<WaterIntakeProvider>(context, listen: false)
        .scheduleReminders();

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('${enabledReminders.length} reminders saved successfully!'),
        backgroundColor: const Color(0xFF48BB78),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );

    Navigator.pop(context);
  }
}

class ReminderSetting {
  String time;
  bool isEnabled;

  ReminderSetting(this.time, this.isEnabled);
}
