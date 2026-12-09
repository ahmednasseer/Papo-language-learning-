import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/assessment_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';

final FutureProvider<AssessmentResult?> _latestProvider =
    FutureProvider.autoDispose<AssessmentResult?>((ref) async {
      final r = await ref.watch(assessmentRepositoryProvider).latest();
      return r is Ok<AssessmentResult?> ? r.value : null;
    });

/// Goethe prep (P8): readiness per part against the level's real pass line
/// («مؤشر الجاهزية»), always called «تقدير تدريبي» («تقدير تدريبي»), the
/// weakest part and a
/// plan («امتحان تجريبي كامل»), and a countdown to the learner's own exam date.
class GoetheScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final profile = ref.watch(profileControllerProvider).value;
    final latest = ref.watch(_latestProvider).value;
    final exam = profile?.goalLevel ?? 'A1';
    final weeks = profile?.examDate == null
        ? null
        : (profile!.examDate!.difference(DateTime.now()).inDays / 7).ceil();
    final skills = latest?.skills ?? const <SkillRange>[];
    final weakest = skills.isEmpty
        ? null
        : skills.reduce((a, b) => a.percent <= b.percent ? a : b);
    return Scaffold(
      appBar: PapoTopBar(title: l.practiceGoethe, onBack: () => context.pop()),
      body: ListView(
        padding: EdgeInsetsDirectional.all(m.space4),
        children: [
          Text(
            l.goetheReadyFor,
            style: text.bodyMedium?.copyWith(color: c.inkMuted),
          ),
          GermanText('Goethe-Zertifikat $exam', style: text.headlineSmall),
          Text(
            l.goethePracticeEstimate,
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space3),
          if (weakest != null)
            PapoCard(
              color: c.rewardSoft,
              borderColor: c.rewardSoft,
              child: Text(
                l.goetheWeakest(
                  _skillAr(l, weakest.skill),
                  profile?.dailyMinutes ?? 10,
                ),
                style: text.bodyMedium?.copyWith(color: c.rewardDeep),
              ),
            )
          else
            PapoCard(
              onTap: () => context.push('/goethe/placement'),
              semanticsLabel: l.accountMeasureLevel,
              child: Text(l.accountMeasureLevel, style: text.bodyMedium),
            ),
          SizedBox(height: m.space3),
          // The learner's own exam date; +/- moves it a week.
          Row(
            children: [
              Expanded(
                child: Text(
                  weeks == null
                      ? l.goetheNoDate
                      : l.goetheWeeksLeft(weeks < 0 ? 0 : weeks),
                  style: text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l.goetheEarlier,
                onPressed: () => _moveExam(ref, -7),
                icon: const PapoIcon(PapoIcons.minus),
              ),
              IconButton(
                tooltip: l.goetheLater,
                onPressed: () => _moveExam(ref, 7),
                icon: const PapoIcon(PapoIcons.plus),
              ),
            ],
          ),
          SizedBox(height: m.space4),
          SectionTitle(l.goetheParts),
          SizedBox(height: m.space2),
          for (final sk in Skill.values)
            _PartRow(
              name: _skillDe(sk),
              nameAr: _skillAr(l, sk),
              range: skills.where((s) => s.skill == sk).firstOrNull,
            ),
          SizedBox(height: m.space2),
          Text(
            l.goethePassLine(exam == 'B1' ? l.goethePassB1 : l.goethePassA1),
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space4),
          PapoButton(
            label: l.goetheFullMock,
            onPressed: () => context.push('/goethe/mock'),
          ),
          SizedBox(height: m.space2),
          PapoButton(
            label: l.goethePlacementAgain,
            tone: PapoButtonTone.quiet,
            onPressed: () => context.push('/goethe/placement'),
          ),
          SizedBox(height: m.space3),
          Text(
            l.goetheDisclaimer,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
        ],
      ),
    );
  }

  static Future<void> _moveExam(WidgetRef ref, int days) => ref
      .read(profileControllerProvider.notifier)
      .change(
        (p) => p.copyWith(
          examDate: (p.examDate ?? DateTime.now().add(const Duration(days: 56)))
              .add(Duration(days: days)),
        ),
      );

  static String _skillDe(Skill s) => switch (s) {
    Skill.hoeren => 'Hören',
    Skill.lesen => 'Lesen',
    Skill.schreiben => 'Schreiben',
    Skill.sprechen => 'Sprechen',
  };

  static String _skillAr(AppLocalizations l, Skill s) => switch (s) {
    Skill.hoeren => l.skillHoeren,
    Skill.lesen => l.skillLesen,
    Skill.schreiben => l.skillSchreiben,
    Skill.sprechen => l.skillSprechen,
  };
}

class _PartRow extends StatelessWidget {
  const new({required this.name, required this.nameAr, required this.range});

  final String name;
  final String nameAr;
  final SkillRange? range;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final r = range;
    final value = r == null
        ? l.goetheNotMeasured
        : l.goethePartPercent(r.percent);
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: m.space3),
      child: Semantics(
        label: '$nameAr: $value',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GermanText(name, style: text.titleMedium),
                Text(' · $nameAr', style: text.bodyMedium),
                const Spacer(),
                Text(
                  r == null
                      ? l.goetheNotMeasured
                      : l.goethePartPercent(r.percent),
                  style: text.labelLarge,
                ),
              ],
            ),
            SizedBox(height: m.space1),
            // The 60% pass line is drawn on every bar («مؤشر الجاهزية»).
            LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(m.radiusPill),
                    child: LinearProgressIndicator(
                      value: (r?.percent ?? 0) / 100,
                      minHeight: m.space3,
                      color: (r?.percent ?? 0) >= 60
                          ? c.correctAccent
                          : c.reward,
                      backgroundColor: c.border,
                    ),
                  ),
                  PositionedDirectional(
                    start: box.maxWidth * 0.6,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 2, color: c.ink),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
