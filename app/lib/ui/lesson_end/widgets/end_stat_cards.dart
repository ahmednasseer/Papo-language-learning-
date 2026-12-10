import 'package:flutter/material.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/lesson_end/widgets/end_motion.dart';

/// The three lesson-end numbers: time, accuracy and XP («سلسلة احتفال نهاية
/// الدرس», step 3). A card shows only when its number is real: no time for a
/// lesson nobody timed, no accuracy when nothing was graded. XP stays
/// «لسه بيتأكد» until the server answers («رقم السيرفر يكسب»).
///
/// Each card is a coloured band with its label over a big number, so the
/// meaning is in words, not colour alone («شكل الرد على الإجابة»).
class EndStatCards extends StatelessWidget {
  const new({required this.result, this.animate = true, super.key});

  final LessonResult result;
  final bool animate;

  static String time(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final r = result;
    final accuracy = r.accuracy;
    final cards = [
      if (r.seconds > 0)
        (l10n.endStatTime, r.seconds, time, c.brandDeep, c.brandSoft),
      if (accuracy != null)
        (
          l10n.endStatAccuracy,
          accuracy,
          (int v) => '$v%',
          c.correctInk,
          c.correctSurface,
        ),
      (l10n.endStatXp, r.xp, (int v) => '+$v', c.rewardDeep, c.rewardSoft),
    ];
    return Semantics(
      label: l10n.endStatsLabel(
        r.seconds > 0 ? time(r.seconds) : '-',
        accuracy == null ? '-' : '$accuracy%',
        '+${r.xp} XP',
      ),
      excludeSemantics: true,
      child: Row(
        children: [
          for (final (i, (label, value, format, ink, soft))
              in cards.indexed) ...[
            if (i > 0) SizedBox(width: m.space3),
            Expanded(
              child: _Card(
                label: label,
                ink: ink,
                soft: soft,
                animate: animate,
                delay: Duration(milliseconds: 100 + 150 * i),
                value: CountUp(
                  value: value,
                  format: format,
                  animate: animate,
                  delay: Duration(milliseconds: 250 + 150 * i),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: ink, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const new({
    required this.label,
    required this.ink,
    required this.soft,
    required this.value,
    required this.animate,
    required this.delay,
  });

  final String label;
  final Color ink;
  final Color soft;
  final Widget value;
  final bool animate;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final card = Container(
      decoration: BoxDecoration(
        color: c.card,
        border: Border.all(color: ink, width: 3),
        borderRadius: BorderRadius.circular(m.radiusCard),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: ink,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(vertical: m.space1),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: c.onBrand, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          ColoredBox(
            color: soft,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                vertical: m.space4,
                horizontal: m.space1,
              ),
              child: FittedBox(fit: BoxFit.scaleDown, child: value),
            ),
          ),
        ],
      ),
    );
    return animate
        ? Enter(kind: EnterKind.drop, delay: delay, child: card)
        : card;
  }
}
