import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// This week, Saturday to Friday (as in Egypt and the Gulf): a ticked flame
/// for each studied day, today ringed. A mark and a label, never colour alone
/// («أدوار الألوان»). Missed days stay plain, never red («سلسلة بتسامح»).
class StreakWeek extends StatelessWidget {
  const new({
    required this.studied,
    required this.today,
    this.onDark = false,
    super.key,
  });

  final Set<DateTime> studied;
  final DateTime today;

  /// On the flame screen's night sky.
  final bool onDark;

  static const _keys = ['sat', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri'];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final heads = [
      l.daySat,
      l.daySun,
      l.dayMon,
      l.dayTue,
      l.dayWed,
      l.dayThu,
      l.dayFri,
    ];
    final day = DateTime(today.year, today.month, today.day);
    // Saturday = column 0.
    final saturday = day.subtract(Duration(days: (day.weekday % 7 + 1) % 7));
    final ink = onDark ? c.onBrand : c.ink;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _Day(
              letter: heads[i],
              label: l.weekdayStudied(
                _keys[i],
                _has(saturday.add(Duration(days: i))) ? 'yes' : 'no',
              ),
              done: _has(saturday.add(Duration(days: i))),
              today: saturday.add(Duration(days: i)) == day,
              ink: ink,
              text: text,
              size: m.minTouch * .8,
            ),
          ),
      ],
    );
  }

  bool _has(DateTime d) => studied.any(
    (s) => s.year == d.year && s.month == d.month && s.day == d.day,
  );
}

class _Day extends StatelessWidget {
  const new({
    required this.letter,
    required this.label,
    required this.done,
    required this.today,
    required this.ink,
    required this.text,
    required this.size,
  });

  final String letter;
  final String label;
  final bool done;
  final bool today;
  final Color ink;
  final TextTheme text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Column(
        children: [
          Text(letter, style: text.labelLarge?.copyWith(color: ink)),
          SizedBox(height: m.space1),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: done ? c.rewardSoft : c.locked,
              shape: BoxShape.circle,
              border: today
                  ? Border.all(color: c.rewardEdge, width: 3)
                  : done
                  ? Border.all(color: c.rewardSoftEdge, width: 2)
                  : null,
            ),
            alignment: Alignment.center,
            child: done ? PapoIcon(PapoIcons.flame, size: size * .6) : null,
          ),
        ],
      ),
    );
  }
}
