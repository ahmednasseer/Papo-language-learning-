import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';

/// After the class («مفيش مسار مقطوع»). The learner goes to practice with
/// Papo AI, where the teacher's marked mistakes arrive («اللايف 6 بالكتير»:
/// «الذكاء الاصطناعي بيديك وقت كلام أكتر بين الحصص»); the teacher goes
/// back to the dashboard. Only true lines: no invented numbers.
class LiveEndScreen extends StatelessWidget {
  const new({required this.classId, this.asTeacher = false, super.key});

  final String classId;
  final bool asTeacher;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsetsDirectional.all(m.space5),
          children: [
            SizedBox(height: m.space6),
            Center(
              child: IconTile(
                asTeacher ? PapoIcons.medal : PapoIcons.party,
                tint: PapoTint.reward,
                size: m.iconTile * 1.5,
              ),
            ),
            SizedBox(height: m.space4),
            Semantics(
              header: true,
              child: Text(
                asTeacher ? l.liveEndedTeacherTitle : l.liveEndedTitle,
                style: text.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: m.space2),
            Text(
              asTeacher ? l.liveEndedTeacherBody : l.liveEndedBody,
              style: text.bodyLarge,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: m.space6),
            if (asTeacher)
              PapoButton(
                label: l.liveEndedTeacherBack,
                onPressed: () => context.go('/teacher'),
              )
            else ...[
              PapoButton(
                label: l.liveEndedPractice,
                onPressed: () => context.go('/ai'),
              ),
              SizedBox(height: m.space2),
              PapoButton(
                label: l.liveBackToClasses,
                tone: PapoButtonTone.quiet,
                onPressed: () => context.go('/live'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
