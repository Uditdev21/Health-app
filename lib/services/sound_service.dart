import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Service to handle sound effects throughout the app
class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isSoundEnabled = true;

  /// Play button click sound
  Future<void> playButtonClick() async {
    if (!_isSoundEnabled) return;

    try {
      // Using system sound for now - lightweight and always available
      // Alternative: await _audioPlayer.play(AssetSource('sounds/click.mp3'));
      HapticFeedback.lightImpact();
      SystemSound.play(SystemSoundType.click);
    } catch (e) {
      // Fail silently - sound is not critical
      print('Sound playback error: $e');
    }
  }

  /// Play slider movement sound
  Future<void> playSliderSound() async {
    if (!_isSoundEnabled) return;

    try {
      // Use subtle haptic feedback for slider movement
      HapticFeedback.selectionClick();
    } catch (e) {
      // Fail silently - sound is not critical
      print('Sound playback error: $e');
    }
  }

  /// Toggle sound on/off
  void toggleSound() {
    _isSoundEnabled = !_isSoundEnabled;
  }

  /// Enable sound
  void enableSound() {
    _isSoundEnabled = true;
  }

  /// Disable sound
  void disableSound() {
    _isSoundEnabled = false;
  }

  /// Check if sound is enabled
  bool get isSoundEnabled => _isSoundEnabled;

  /// Dispose resources
  void dispose() {
    _audioPlayer.dispose();
  }
}
