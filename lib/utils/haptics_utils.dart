import 'package:flutter/services.dart';

/// A utility class for providing haptic feedback.
class HapticsUtils {
  const HapticsUtils._();

  /// A light impact haptic feedback.
  static Future<void> lightImpact() async {
    await HapticFeedback.lightImpact();
  }

  /// A medium impact haptic feedback.
  static Future<void> mediumImpact() async {
    await HapticFeedback.mediumImpact();
  }

  /// A heavy impact haptic feedback.
  static Future<void> heavyImpact() async {
    await HapticFeedback.heavyImpact();
  }

  /// A selection click haptic feedback, typically used for scrolling or selecting items.
  static Future<void> selectionClick() async {
    await HapticFeedback.selectionClick();
  }

  /// A standard vibration.
  static Future<void> vibrate() async {
    await HapticFeedback.vibrate();
  }
}
