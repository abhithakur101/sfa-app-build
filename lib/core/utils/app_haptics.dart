import 'package:flutter/services.dart';

enum HapticType {
  light,
  medium,
  heavy,
  selection,
  success,
  error,
}

/// Centralized Haptic Feedback utility mapping interaction intensity levels to native Flutter HapticFeedback APIs
class AppHaptics {
  static void play(HapticType type) {
    try {
      switch (type) {
        case HapticType.light:
          HapticFeedback.lightImpact();
          break;
        case HapticType.medium:
          HapticFeedback.mediumImpact();
          break;
        case HapticType.heavy:
          HapticFeedback.heavyImpact();
          break;
        case HapticType.selection:
          HapticFeedback.selectionClick();
          break;
        case HapticType.success:
          HapticFeedback.mediumImpact();
          break;
        case HapticType.error:
          HapticFeedback.heavyImpact();
          break;
      }
    } catch (_) {
      // Ignored if device haptics are unsupported or disabled
    }
  }

  static void light() => play(HapticType.light);
  static void medium() => play(HapticType.medium);
  static void heavy() => play(HapticType.heavy);
  static void selection() => play(HapticType.selection);
  static void success() => play(HapticType.success);
  static void error() => play(HapticType.error);
}
