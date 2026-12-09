import 'dart:async';

import 'package:flutter/services.dart';

/// The three allowed haptic patterns, short and system-provided («3 أنماط
/// اهتزاز»).
/// Fire-and-forget: a haptic never delays the UI. A separate on/off setting
/// comes with the settings screen.
abstract final class PapoHaptics {
  static void select() => unawaited(HapticFeedback.selectionClick());
  static void correct() => unawaited(HapticFeedback.lightImpact());

  /// Soft on purpose: a mistake is normal, not an alarm («شكل الرد على
  /// الإجابة»).
  static void softWrong() => unawaited(HapticFeedback.selectionClick());
}
