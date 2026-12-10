import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:papo/l10n/gen/app_localizations.dart';

/// «النهارده»، «بكرة» or the weekday, for class times.
String classDay(AppLocalizations l, DateTime at, DateTime now) =>
    switch (DateUtils.dateOnly(at).difference(DateUtils.dateOnly(now)).inDays) {
      0 => l.liveToday,
      1 => l.liveTomorrow,
      _ => DateFormat.EEEE('ar').format(at),
    };

/// 12-hour time with «ص» / «م», as on the class list (P10).
String classTime(AppLocalizations l, DateTime at) {
  final hour = at.hour % 12 == 0 ? 12 : at.hour % 12;
  final ampm = at.hour < 12 ? l.liveAm : l.livePm;
  return '$hour:${at.minute.toString().padLeft(2, '0')} $ampm';
}
