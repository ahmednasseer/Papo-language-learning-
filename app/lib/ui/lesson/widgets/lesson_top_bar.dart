import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';

/// Close button, segmented progress («بداية ونهاية حلوة»), the retry badge
/// and «N صح ورا بعض» from 3 right first tries. From 5 in a row the bar
/// takes the reward colour, from 10 the gem colour; the short bolt itself is
/// `ComboBurst` («احتفال قصير»).
class LessonTopBar extends StatelessWidget {
  const new({
    required this.done,
    required this.total,
    required this.isRetry,
    required this.onClose,
    this.inARow = 0,
    super.key,
  });

  final int done;
  final int total;
  final bool isRetry;
  final VoidCallback onClose;
  final int inARow;

  /// 🔵 The counter shows from this many right answers in a row.
  static const int showInARowFrom = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: m.space2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onClose,
                tooltip: l10n.lessonClose,
                icon: const PapoIcon(PapoIcons.close),
              ),
              Expanded(
                child: Semantics(
                  label: l10n.lessonProgress(done, total),
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      for (var i = 0; i < total; i++)
                        Expanded(
                          child: AnimatedContainer(
                            duration: context.motion.select,
                            height: m.space2,
                            margin: EdgeInsetsDirectional.only(end: m.space1),
                            decoration: BoxDecoration(
                              color: i >= done
                                  ? c.border
                                  : inARow >= 10
                                  ? c.gem
                                  : inARow >= 5
                                  ? c.reward
                                  : c.correctAccent,
                              borderRadius: BorderRadius.circular(m.radiusPill),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: m.space2),
            ],
          ),
          AnimatedSwitcher(
            duration: context.motion.select,
            child: inARow >= showInARowFrom
                ? Padding(
                    key: ValueKey(inARow),
                    padding: EdgeInsetsDirectional.only(start: m.space4),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.lessonInARow(inARow),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: c.correctInk),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          // «بعد الغلط نسأل تاني»: the learner knows this one is a second
          // chance, so a miss here does not feel like a new failure.
          if (isRetry)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: m.space4,
                top: m.space1,
              ),
              child: PapoTag(
                label: l10n.lessonRetryBadge,
                icon: PapoIcons.replay,
                background: c.rewardSoft,
                foreground: c.rewardDeep,
              ),
            ),
        ],
      ),
    );
  }
}
