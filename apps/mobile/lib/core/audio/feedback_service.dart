import 'package:flutter/services.dart';

class FeedbackService {
  const FeedbackService._();

  static Future<void> tapMove({
    required bool haptics,
    required bool sound,
  }) async {
    if (haptics) {
      await HapticFeedback.lightImpact();
    }
    if (sound) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  static Future<void> rejectMove({required bool haptics}) async {
    if (haptics) {
      await HapticFeedback.vibrate();
    }
  }

  static Future<void> matchComplete({
    required bool haptics,
    required bool sound,
  }) async {
    if (haptics) {
      await HapticFeedback.mediumImpact();
    }
    if (sound) {
      await SystemSound.play(SystemSoundType.click);
    }
  }
}
