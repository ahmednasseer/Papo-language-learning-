import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';

/// «مستني الموافقة»: the application arrived; what happens next, step by
/// step, with no countdown («ممنوع العداد»).
class TeacherPending extends StatelessWidget {
  const new({required this.name, required this.onRefresh, super.key});

  final String name;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final steps = [
      (l.teacherStepSent, true),
      (l.teacherStepReview, false),
      (l.teacherStepCall, false),
      (l.teacherStepFirst, false),
    ];
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space5),
      children: [
        Center(
          child: IconTile(
            PapoIcons.clock,
            tint: PapoTint.reward,
            size: m.iconTile * 1.5,
          ),
        ),
        SizedBox(height: m.space4),
        Semantics(
          header: true,
          child: Text(
            l.teacherPendingTitle,
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: m.space2),
        Text(
          l.teacherPendingBody(name),
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: m.space4),
        PapoCard(
          child: Column(
            children: [
              for (final (i, (label, done)) in steps.indexed)
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(vertical: m.space1),
                  child: Row(
                    children: [
                      PapoIcon(
                        done
                            ? PapoIcons.checkCircle
                            : i == 1
                            ? PapoIcons.clock
                            : PapoIcons.lock,
                        color: done
                            ? c.correctAccent
                            : i == 1
                            ? c.rewardDeep
                            : c.inkMuted,
                      ),
                      SizedBox(width: m.space2),
                      Expanded(
                        child: Text(
                          label,
                          style: text.bodyLarge?.copyWith(
                            color: done || i == 1 ? c.ink : c.inkMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: m.space3),
        Text(
          l.teacherAfter,
          style: text.bodySmall?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space5),
        PapoButton(label: l.teacherRefresh, onPressed: onRefresh),
        SizedBox(height: m.space2),
        TextButton(
          onPressed: () => context.go('/live'),
          child: Text(l.liveBackToClasses),
        ),
      ],
    );
  }
}
