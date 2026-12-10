import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:papo/core/logging/app_logger.dart';

/// The Android home-screen widget «السلسلة · صغير» (board Widgets, design 1):
/// the streak and Papo. The widget only shows what the app wrote here; the
/// app opens on tap. Android only; other platforms get [NoHomeWidgetService].
abstract interface class HomeWidgetService {
  /// Whether this device has Papo's home-screen widget at all.
  bool get available;

  /// Whether the launcher can add the widget from inside the app.
  Future<bool> canPin();

  /// Asks the launcher to add the widget. The system shows its own sheet; the
  /// learner can still say no there.
  Future<bool> pin();

  /// Writes the streak shown on the widget and redraws it.
  Future<void> showStreak({required int days, required String label});
}

/// Matches `android/app/src/main/kotlin/app/papo/papo/PapoStreakWidget.kt`.
const String papoStreakWidget = 'PapoStreakWidget';

class DeviceHomeWidgetService implements HomeWidgetService {
  new({required this._logger});

  final AppLogger _logger;

  @override
  bool get available => true;

  @override
  Future<bool> canPin() async {
    try {
      return await HomeWidget.isRequestPinWidgetSupported() ?? false;
    } on Object catch (e) {
      _logger.warn('widget pin check', {'failure': '${e.runtimeType}'});
      return false;
    }
  }

  @override
  Future<bool> pin() async {
    try {
      await HomeWidget.requestPinWidget(androidName: papoStreakWidget);
      return true;
    } on Object catch (e) {
      _logger.warn('widget pin', {'failure': '${e.runtimeType}'});
      return false;
    }
  }

  @override
  Future<void> showStreak({required int days, required String label}) async {
    try {
      await HomeWidget.saveWidgetData<int>('streak_days', days);
      await HomeWidget.saveWidgetData<String>('streak_label', label);
      await HomeWidget.updateWidget(androidName: papoStreakWidget);
    } on Object catch (e) {
      // A missing widget never breaks the app.
      _logger.warn('widget update', {'failure': '${e.runtimeType}'});
    }
  }
}

/// iOS, web and tests: no home-screen widget yet.
class NoHomeWidgetService implements HomeWidgetService {
  const new();

  @override
  bool get available => false;
  @override
  Future<bool> canPin() async => false;
  @override
  Future<bool> pin() async => false;
  @override
  Future<void> showStreak({required int days, required String label}) async {}
}

/// Android has the widget; everything else does not.
bool get homeWidgetSupported => !kIsWeb && Platform.isAndroid;
