import 'package:flutter/material.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/svga/svga_view.dart';

/// Home counters. They show numbers only and open nothing: each page has
/// one door, in حسابي («باب واحد لكل صفحة»). Device numbers carry "لسه
/// بيتأكد" until the server confirms them («رقم السيرفر يكسب»). No
/// countdowns, no loss framing («ممنوع العداد وبيع حماية السلسلة»).
class StatsBar extends StatelessWidget {
  const new({required this.progress, super.key});

  final ProgressSnapshot progress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final xp = PapoNumbers.format(progress.xp);
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: m.space3,
        vertical: m.space1,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border, width: 2)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceAround,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: m.space1,
        children: [
          _Counter(icon: PapoIcons.flagDe, semantics: l10n.homeCourseLabel),
          // Numbers use the deep tone of each family: the design's orange
          // and blue text miss 4.5:1 («أدوار الألوان» wins, see AUDIT.md).
          _Counter(
            icon: PapoIcons.flame,
            animation: progress.streakDays > 0 ? 'flame' : null,
            value: PapoNumbers.format(progress.streakDays),
            valueColor: c.rewardDeep,
            semantics: l10n.streakDays(progress.streakDays),
          ),
          _Counter(
            icon: PapoIcons.gem,
            value: PapoNumbers.format(progress.gems),
            valueColor: c.gemDeep,
            semantics: l10n.gemsCount(progress.gems),
          ),
          _Counter(
            icon: PapoIcons.bolt,
            value: xp,
            valueColor: c.brandText,
            semantics: progress.pendingSync
                ? '${l10n.xpCount(xp)}، ${l10n.pendingSync}'
                : l10n.xpCount(xp),
          ),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const new({
    required this.icon,
    required this.semantics,
    this.value,
    this.valueColor,
    this.animation,
  });

  final PapoIconData icon;

  /// An SVGA loop from assets/svga («Rive للشخصية وSVGA للأيقونات»).
  final String? animation;
  final String? value;
  final Color? valueColor;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: m.minTouch, minWidth: m.minTouch),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: m.space2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (animation case final a?)
              SvgaIcon(a, fallback: icon, size: m.space5)
            else
              PapoIcon(icon, size: m.space5),
            if (value != null) ...[
              SizedBox(width: m.space1),
              Text(
                value!,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: valueColor,
                  fontWeight: PapoTypeScale.number.weight,
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return Semantics(label: semantics, excludeSemantics: true, child: content);
  }
}
