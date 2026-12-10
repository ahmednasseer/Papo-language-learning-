import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/l10n/gen/app_localizations.dart';

/// Writes the streak to the Android home-screen widget («السلسلة · صغير»).
/// The widget never shows a number the app does not.
Future<void> syncHomeWidget(WidgetRef ref, AppLocalizations l, int days) => ref
    .read(homeWidgetServiceProvider)
    .showStreak(days: days, label: l.widgetStreak(days));
