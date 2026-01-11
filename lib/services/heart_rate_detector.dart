import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'dart:math' as math;

class HeartRateDetector {
  CameraController? _cameraController;
  List<double> _redValues = [];
  List<double> _greenValues = [];
  List<double> _blueValues = [];
  List<DateTime> _timestamps = [];
  int _frameCount = 0;

  bool _isDetecting = false;
  // ignore: unused_field
  final int _samplingRate = 30; // frames per second
  // ignore: unused_field
  final int _measurementDuration = 10; // seconds
  final int _requiredSamples = 300; // 10 seconds at 30fps

  bool get isDetecting => _isDetecting;

  Future<void> initialize(List<CameraDescription> cameras) async {
    if (cameras.isEmpty) {
      throw CameraException(
          'No cameras available', 'No cameras were detected on this device');
    }

    // Use the back camera (usually has flash)
    final backCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      backCamera,
      ResolutionPreset.low,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _cameraController!.initialize();
    debugPrint(
        'Camera initialized: ${backCamera.name} lens=${backCamera.lensDirection} initialized=${_cameraController!.value.isInitialized}');
  }

  // Expose the camera controller for preview rendering
  CameraController? get cameraController => _cameraController;

  Future<void> startDetection() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      throw Exception('Camera not initialized');
    }

    _resetDetection();
    _isDetecting = true;
    debugPrint('Starting detection — requiredSamples=$_requiredSamples');

    // Turn on flash
    await _cameraController!.setFlashMode(FlashMode.torch);

    // Start image stream
    await _cameraController!.startImageStream((CameraImage image) {
      if (_isDetecting) {
        _processImage(image);
      }
    });
    debugPrint('Image stream started');
  }

  Future<void> stopDetection() async {
    _isDetecting = false;

    if (_cameraController != null && _cameraController!.value.isInitialized) {
      try {
        // Only stop stream if it is running to avoid CameraException
        if (_cameraController!.value.isStreamingImages) {
          await _cameraController!.stopImageStream();
        }
      } catch (e) {
        debugPrint('stopImageStream skipped/failed: $e');
      }

      try {
        await _cameraController!.setFlashMode(FlashMode.off);
      } catch (e) {
        debugPrint('setFlashMode(off) failed: $e');
      }

      debugPrint(
          'Stopped image stream — frames=$_frameCount samples=${_redValues.length}');

      // Calculate and print heart rate when detection stops so you can see result in logs
      try {
        final result = calculateHeartRate();
        debugPrint('Heart rate result: $result');
      } catch (e) {
        debugPrint('Error while calculating heart rate after stop: $e');
      }
    }
  }

  Future<void> dispose() async {
    await stopDetection();
    if (_cameraController != null) {
      await _cameraController!.dispose();
      _cameraController = null;
      debugPrint('Camera controller disposed');
    }
  }

  void _resetDetection() {
    _redValues = [];
    _greenValues = [];
    _blueValues = [];
    _timestamps = [];
    _frameCount = 0;
  }

  void _processImage(CameraImage image) {
    if (_redValues.length >= _requiredSamples) {
      stopDetection();
      return;
    }

    try {
      // Extract average RGB values from the center portion of the image
      double redAvg = 0;
      double greenAvg = 0;
      double blueAvg = 0;
      int pixelCount = 0;

      // For YUV420 format
      if (image.format.group == ImageFormatGroup.yuv420) {
        final int width = image.width;
        final int height = image.height;

        // Sample the center region (20% of image)
        final int startX = (width * 0.4).round();
        final int endX = (width * 0.6).round();
        final int startY = (height * 0.4).round();
        final int endY = (height * 0.6).round();

        final yPlane = image.planes[0].bytes;
        final uPlane = image.planes[1].bytes;
        final vPlane = image.planes[2].bytes;

        final yRowStride = image.planes[0].bytesPerRow;
        final uvRowStride = image.planes[1].bytesPerRow;
        final uvPixelStride = image.planes[1].bytesPerPixel ?? 1;

        for (int y = startY; y < endY; y++) {
          for (int x = startX; x < endX; x++) {
            final int yIndex = y * yRowStride + x;
            final int uvIndex =
                (y ~/ 2) * uvRowStride + (x ~/ 2) * uvPixelStride;

            final int yValue = yPlane[yIndex];
            final int uValue = uPlane[uvIndex];
            final int vValue = vPlane[uvIndex];

            // Convert YUV to RGB
            int r = (yValue + 1.13983 * (vValue - 128))
                .round()
                .clamp(0, 255)
                .toInt();
            int g =
                (yValue - 0.39465 * (uValue - 128) - 0.58060 * (vValue - 128))
                    .round()
                    .clamp(0, 255)
                    .toInt();
            int b = (yValue + 2.03211 * (uValue - 128))
                .round()
                .clamp(0, 255)
                .toInt();

            redAvg += r;
            greenAvg += g;
            blueAvg += b;
            pixelCount++;
          }
        }
      }

      if (pixelCount > 0) {
        redAvg /= pixelCount;
        greenAvg /= pixelCount;
        blueAvg /= pixelCount;

        _redValues.add(redAvg);
        _greenValues.add(greenAvg);
        _blueValues.add(blueAvg);
        _timestamps.add(DateTime.now());
        _frameCount++;
        if (_frameCount % 30 == 0) {
          debugPrint(
              'Processed frame=$_frameCount pixelCount=$pixelCount samples=${_redValues.length}');
        }
      }
    } catch (e) {
      debugPrint('Error processing image: $e');
    }
  }

  Map<String, dynamic> calculateHeartRate() {
    debugPrint(
        'calculateHeartRate called — greenSamples=${_greenValues.length} timestamps=${_timestamps.length}');

    if (_redValues.length < _requiredSamples * 0.8) {
      // Not enough samples
      return {
        'success': false,
        'bpm': 0,
        'confidence': 0.0,
        'message': 'Insufficient data for heart rate calculation'
      };
    }

    try {
      // Use green channel for PPG as it's most effective for heart rate
      List<double> filteredSignal = _applyBandpassFilter(_greenValues);
      debugPrint('Filtered signal length=${filteredSignal.length}');

      // Find peaks in the filtered signal
      List<int> peaks = _findPeaks(filteredSignal);
      debugPrint(
          'Peaks detected=${peaks.length} (first10=${peaks.take(10).toList()})');

      if (peaks.length < 3) {
        return {
          'success': false,
          'bpm': 0,
          'confidence': 0.0,
          'message': 'Could not detect reliable heart rate'
        };
      }

      // Calculate average time between peaks
      double totalTimeBetweenPeaks = 0;
      int validIntervals = 0;

      for (int i = 1; i < peaks.length; i++) {
        int idx1 = peaks[i - 1];
        int idx2 = peaks[i];

        if (idx1 >= 0 &&
            idx1 < _timestamps.length &&
            idx2 >= 0 &&
            idx2 < _timestamps.length) {
          final interval =
              _timestamps[idx2].difference(_timestamps[idx1]).inMilliseconds;

          // Exclude intervals that are too short or too long
          if (interval > 250 && interval < 1500) {
            totalTimeBetweenPeaks += interval;
            validIntervals++;
          }
        }
      }

      debugPrint(
          'Valid intervals=$validIntervals totalTimeBetweenPeaks=${totalTimeBetweenPeaks}');

      if (validIntervals < 2) {
        return {
          'success': false,
          'bpm': 0,
          'confidence': 0.0,
          'message': 'Insufficient valid intervals between heartbeats'
        };
      }

      // Calculate average time between peaks in seconds
      double avgTimeBetweenPeaks =
          totalTimeBetweenPeaks / validIntervals / 1000;

      // Convert to BPM (beats per minute)
      int heartRate = (60 / avgTimeBetweenPeaks).round();

      // Calculate confidence based on variance in intervals
      double confidence = _calculateConfidence(peaks);

      // Clamp heart rate to reasonable values
      heartRate = heartRate.clamp(40, 220).toInt();

      debugPrint('Computed heartRate=$heartRate bpm confidence=$confidence');

      return {
        'success': true,
        'bpm': heartRate,
        'confidence': confidence,
        'message': 'Heart rate calculated successfully'
      };
    } catch (e) {
      debugPrint('Error calculating heart rate: $e');
      return {
        'success': false,
        'bpm': 0,
        'confidence': 0.0,
        'message': 'Error calculating heart rate: $e'
      };
    }
  }

  List<double> _applyBandpassFilter(List<double> signal) {
    // Simple moving average filter for demonstration
    const windowSize = 5;
    List<double> filteredSignal = List<double>.filled(signal.length, 0);

    for (int i = 0; i < signal.length; i++) {
      double sum = 0;
      int count = 0;

      // Fix: Convert windowSize calculation to ensure it results in an int
      for (int j = math.max(0, i - windowSize);
          j <= math.min(signal.length - 1, i + windowSize);
          j++) {
        sum += signal[j];
        count++;
      }

      filteredSignal[i] = sum / count;
    }

    return filteredSignal;
  }

  List<int> _findPeaks(List<double> signal) {
    if (signal.isEmpty) return <int>[];

    List<int> peaks = [];

    // Calculate moving average for threshold
    double sum = signal.reduce((a, b) => a + b);
    double mean = sum / signal.length;

    // Calculate standard deviation for threshold
    double variance =
        signal.map((x) => (x - mean) * (x - mean)).reduce((a, b) => a + b) /
            signal.length;
    double stdDev = math.sqrt(variance);

    double threshold = mean + stdDev * 0.5;

    // Find peaks
    for (int i = 1; i < signal.length - 1; i++) {
      if (signal[i] > signal[i - 1] &&
          signal[i] > signal[i + 1] &&
          signal[i] > threshold) {
        peaks.add(i);
      }
    }

    return peaks;
  }

  double _calculateConfidence(List<int> peaks) {
    if (peaks.length < 3) return 0.0;

    // Calculate intervals between peaks
    List<int> intervals = [];
    for (int i = 1; i < peaks.length; i++) {
      intervals.add(peaks[i] - peaks[i - 1]);
    }

    // Calculate mean interval
    double meanInterval = intervals.reduce((a, b) => a + b) / intervals.length;

    // Calculate variance in intervals
    double variance = 0;
    for (int interval in intervals) {
      variance += (interval - meanInterval) * (interval - meanInterval);
    }
    variance /= intervals.length;

    // Calculate coefficient of variation (CV)

    double cv = math.sqrt(variance) / meanInterval;

    // Convert CV to confidence (lower CV means higher confidence)
    double confidence = math.max(0.0, math.min(100.0, 100.0 * (1.0 - cv)));

    return confidence;
  }

  // (No helper functions required; use math.sqrt directly)
}
