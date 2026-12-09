import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// Month grid of studied days. Weeks start on Saturday, as in Egypt and the
/// Gulf. Studied days carry a mark and a label, not colour alone («أدوار
/// الألوان»).
class StreakCalendar extends StatelessWidget {
  const new({required this.studied, required this.month, super.key});

  final Set<DateTime> studied;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final first = DateTime(month.year, month.month);
    final days = DateTime(month.year, month.month + 1, 0).day;
    // Saturday = column 0.
    final offset = (first.weekday % 7 + 1) % 7;
    final today = DateTime.now();
    final heads = [
      l.daySat,
      l.daySun,
      l.dayMon,
      l.dayTue,
      l.dayWed,
      l.dayThu,
      l.dayFri,
    ];
    return Column(
      children: [
        // «شكل الأرقام متثبّت»: month name in Arabic, year in pinned Western
        // digits.
        Text(
          '${DateFormat.MMMM('ar').format(first)} ${first.year}',
          style: text.titleMedium,
        ),
        SizedBox(height: m.space2),
        Row(
          children: [
            for (final h in heads)
              Expanded(
                child: Center(child: Text(h, style: text.labelMedium)),
              ),
          ],
        ),
        SizedBox(height: m.space1),
        for (var week = 0; week * 7 < offset + days; week++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final day = week * 7 + col - offset + 1;
                      if (day < 1 || day > days) {
                        return SizedBox(height: m.minTouch);
                      }
                      final date = DateTime(month.year, month.month, day);
                      final done = studied.contains(date);
                      final isToday =
                          date.year == today.year &&
                          date.month == today.month &&
                          date.day == today.day;
                      return Semantics(
                        label:
                            '$day، ${done
                                ? l.calStudied
                                : isToday
                                ? l.calToday
                                : ''}',
                        excludeSemantics: true,
                        child: Container(
                          height: m.minTouch,
                          margin: EdgeInsetsDirectional.all(m.space1 / 2),
                          decoration: BoxDecoration(
                            color: done ? c.reward : c.card,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isToday ? c.brand : c.border,
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: done
                              ? PapoIcon(
                                  PapoIcons.flame,
                                  size: m.space4,
                                  color: c.ink,
                                )
                              : Text('$day', style: text.labelMedium),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
