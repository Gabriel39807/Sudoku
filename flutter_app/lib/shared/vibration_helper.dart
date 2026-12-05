import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Whether the device has a motor at all: many tablets do not.
final vibrationMotorProvider = FutureProvider<bool>((ref) async {
  try {
    return await Vibration.hasVibrator();
  } catch (_) {
    return true; // Unknown: say nothing.
  }
});

class VibrationHelper {
  static Future<void> vibrateError() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator) {
        final hasAmplitude = await Vibration.hasAmplitudeControl();
        if (hasAmplitude) {
          await Vibration.vibrate(duration: 80, amplitude: 128);
        } else {
          await Vibration.vibrate(duration: 80);
        }
        return;
      }
    } catch (_) {}

    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {
      HapticFeedback.mediumImpact();
    }
  }
}
