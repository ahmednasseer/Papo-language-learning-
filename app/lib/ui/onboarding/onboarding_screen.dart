import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/repositories/settings_repository.dart';
import 'package:papo/domain/engine/study_plan.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/onboarding/sign_in_sheet.dart';

enum _Step { welcome, reason, level, goal, plan }

/// First run (P1): welcome, then 5 questions at most on 3 screens («5 أسئلة
/// بالكتير»),
/// then the plan, then the first lesson with no account («أول درس قبل الحساب»).
class OnboardingScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Step _step = _Step.welcome;
  LearnReason? _reason;
  String _target = 'A1';
  int _experience = 0;
  int _minutes = 10;
  int _anchor = 2;
  int _exam = -1;

  static const List<String> _levels = ['A1', 'A2', 'B1'];

  List<String> _anchors(AppLocalizations l) => [
    l.onbAnchorFajr,
    l.onbAnchorCommute,
    l.onbAnchorWork,
    l.onbAnchorDinner,
  ];

  void _go(_Step s) => setState(() => _step = s);

  void _back() => switch (_step) {
    _Step.welcome => null,
    _Step.reason => _go(_Step.welcome),
    _Step.level => _go(_Step.reason),
    _Step.goal => _go(_Step.level),
    _Step.plan => _go(_Step.goal),
  };

  Future<void> _finish({required bool placement}) async {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    await ref
        .read(profileControllerProvider.notifier)
        .change(
          (p) => p.copyWith(
            goalLevel: _target,
            reason: _reason,
            experience: _experience,
            dailyMinutes: _minutes,
            routineAnchor: _anchors(l)[_anchor],
            examDate: switch (_exam) {
              0 => now.add(const Duration(days: 90)),
              1 => now.add(const Duration(days: 180)),
              _ => null,
            },
            clearExamDate: _exam < 0 || _exam == 2,
            firstOpen: p.firstOpen ?? now,
          ),
        );
    await ref
        .read(settingsControllerProvider.notifier)
        .change((s) => s.copyWith(onboardingDone: true));
    // ADR-0032: an account comes before the first lesson now; the router
    // sends a learner without one to the sign-in page.
    if (ref.read(authServiceProvider).currentUser == null) return;
    // ADR-0012: lessons start after unit 1 is downloaded; until then home
    // shows the download.
    final ready = await ref.read(contentFilesProvider).installed() != null;
    if (!mounted) return;
    context.go(placement && ready ? '/goethe/placement' : '/learn');
    if (!placement && ready) unawaited(context.push('/lesson/a1-u1-l1'));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    const steps = 3;
    final progress = switch (_step) {
      _Step.reason => 1,
      _Step.level => 2,
      _Step.goal => steps,
      _ => 0,
    };
    return PopScope(
      canPop: _step == _Step.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              if (progress > 0)
                Padding(
                  padding: EdgeInsetsDirectional.all(m.space2),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _back,
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        icon: const PapoIcon(PapoIcons.back),
                      ),
                      Expanded(
                        child: Semantics(
                          label: l.onbStep(progress, steps),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(m.radiusPill),
                            child: LinearProgressIndicator(
                              value: progress / steps,
                              minHeight: m.space2,
                              color: context.colors.correctAccent,
                              backgroundColor: context.colors.border,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.all(m.space5),
                  child: switch (_step) {
                    _Step.welcome => _welcome(l),
                    _Step.reason => _reasonStep(l),
                    _Step.level => _levelStep(l),
                    _Step.goal => _goalStep(l),
                    _Step.plan => _planStep(l),
                  },
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.all(m.space4),
                child: _footer(l),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _footer(AppLocalizations l) => switch (_step) {
    _Step.welcome => Column(
      children: [
        PapoButton(label: l.onbStart, onPressed: () => _go(_Step.reason)),
        SizedBox(height: context.metrics.space2),
        PapoButton(
          label: l.onbHaveAccount,
          tone: PapoButtonTone.quiet,
          onPressed: () => showSignInSheet(context, returning: true),
        ),
      ],
    ),
    _Step.reason => PapoButton(
      label: l.onbNext,
      onPressed: _reason == null ? null : () => _go(_Step.level),
    ),
    _Step.level => PapoButton(
      label: l.onbNext,
      onPressed: () => _go(_Step.goal),
    ),
    _Step.goal => PapoButton(
      label: l.onbSeePlan,
      onPressed: () => _go(_Step.plan),
    ),
    _Step.plan => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PapoButton(
          label: l.onbFirstLesson,
          onPressed: () => _finish(placement: false),
        ),
        if (_experience > 0) ...[
          SizedBox(height: context.metrics.space2),
          PapoButton(
            label: l.onbPlacement,
            tone: PapoButtonTone.quiet,
            onPressed: () => _finish(placement: true),
          ),
        ],
        SizedBox(height: context.metrics.space2),
        Text(
          l.onbNoAccount,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.colors.inkMuted),
        ),
      ],
    ),
  };

  Widget _welcome(AppLocalizations l) {
    final text = Theme.of(context).textTheme;
    final m = context.metrics;
    return Column(
      children: [
        SizedBox(height: m.space5),
        PapoMascot(
          size: m.nodeSizeCurrent * 2,
          mood: PapoMood.wave,
          semanticLabel: l.papoName,
        ),
        SizedBox(height: m.space4),
        const GermanText('Hallo!'),
        Text(l.onbHello, style: text.titleLarge, textAlign: TextAlign.center),
        SizedBox(height: m.space4),
        Text(
          l.onbPitchTitle,
          style: text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: m.space2),
        Text(
          l.onbPitchBody,
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _question(String title, List<Widget> options, {String? sub}) {
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: text.headlineSmall)),
        if (sub != null)
          Text(
            sub,
            style: text.bodyMedium?.copyWith(color: context.colors.inkMuted),
          ),
        SizedBox(height: m.space4),
        for (final o in options) ...[o, SizedBox(height: m.space2)],
      ],
    );
  }

  Widget _reasonStep(AppLocalizations l) {
    final items = [
      (LearnReason.familyVisa, l.onbReasonFamily, PapoIcons.family),
      (LearnReason.work, l.onbReasonWork, PapoIcons.work),
      (LearnReason.study, l.onbReasonStudy, PapoIcons.teacher),
      (LearnReason.goetheExam, l.onbReasonGoethe, PapoIcons.goethe),
      (LearnReason.self, l.onbReasonSelf, PapoIcons.star),
    ];
    return _question(l.onbReasonQ, [
      for (final (r, label, icon) in items)
        PapoChoiceTile(
          label: label,
          selected: _reason == r,
          leading: PapoIcon(icon, color: context.colors.brand),
          onTap: () => setState(() => _reason = r),
        ),
    ]);
  }

  Widget _levelStep(AppLocalizations l) {
    final m = context.metrics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _question(l.onbLevelQ, [
          Wrap(
            spacing: m.space2,
            children: [
              for (final lv in _levels)
                ChoiceChip(
                  label: Text(lv),
                  selected: _target == lv,
                  onSelected: (_) => setState(() => _target = lv),
                ),
            ],
          ),
        ]),
        SizedBox(height: m.space4),
        _question(l.onbExperienceQ, [
          PapoChoiceTile(
            label: l.onbExpNew,
            detail: l.onbExpNewSub,
            selected: _experience == 0,
            onTap: () => setState(() => _experience = 0),
          ),
          PapoChoiceTile(
            label: l.onbExpSome,
            detail: l.onbExpSomeSub,
            selected: _experience > 0,
            onTap: () => setState(() => _experience = 1),
          ),
        ]),
      ],
    );
  }

  Widget _goalStep(AppLocalizations l) {
    final m = context.metrics;
    final details = [
      l.onbMinLight,
      l.onbMinNormal,
      l.onbMinSerious,
      l.onbMinIntense,
    ];
    final exams = [l.onbExam3, l.onbExam6, l.onbExamNone];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _question(l.onbMinutesQ, [
          for (final (i, mins) in StudyPlan.dailyMinuteOptions.indexed)
            PapoChoiceTile(
              label: l.onbMinutes(mins),
              detail: details[i],
              selected: _minutes == mins,
              onTap: () => setState(() => _minutes = mins),
            ),
        ], sub: l.onbChangeLater),
        SizedBox(height: m.space4),
        _question(l.onbAnchorQ, [
          Wrap(
            spacing: m.space2,
            runSpacing: m.space2,
            children: [
              for (final (i, a) in _anchors(l).indexed)
                ChoiceChip(
                  label: Text(a),
                  selected: _anchor == i,
                  onSelected: (_) => setState(() => _anchor = i),
                ),
            ],
          ),
        ]),
        SizedBox(height: m.space4),
        _question(l.onbExamQ, [
          Wrap(
            spacing: m.space2,
            runSpacing: m.space2,
            children: [
              for (final (i, e) in exams.indexed)
                ChoiceChip(
                  label: Text(e),
                  selected: _exam == i,
                  onSelected: (_) =>
                      setState(() => _exam = _exam == i ? -1 : i),
                ),
            ],
          ),
        ], sub: l.onbOptional),
      ],
    );
  }

  Widget _planStep(AppLocalizations l) {
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final months = StudyPlan.monthsTo(_target, _minutes);
    final future = switch (_reason) {
      LearnReason.familyVisa => l.onbFutureFamily,
      LearnReason.work => l.onbFutureWork,
      LearnReason.study => l.onbFutureStudy,
      LearnReason.goetheExam => l.onbFutureGoethe,
      LearnReason.self || null => l.onbFutureSelf,
    };
    final milestone = switch (_target) {
      'A2' => l.onbMilestoneA2,
      'B1' => l.onbMilestoneB1,
      _ => l.onbMilestoneA1,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l.onbPlanTitle, style: text.headlineSmall),
        ),
        SizedBox(height: m.space2),
        Text(
          l.onbPlanLine(_minutes, _anchors(l)[_anchor], _target),
          style: text.titleMedium,
        ),
        SizedBox(height: m.space4),
        PapoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.onbMilestones, style: text.titleMedium),
              SizedBox(height: m.space2),
              Text('· ${l.onbMilestoneWeek}', style: text.bodyMedium),
              Text('· ${l.onbMilestoneMonth}', style: text.bodyMedium),
              Text('· $milestone', style: text.bodyMedium),
            ],
          ),
        ),
        SizedBox(height: m.space3),
        PapoCard(
          color: c.rewardSoft,
          borderColor: c.rewardSoft,
          child: Text(
            l.onbHonestTime(_target, months, _minutes),
            style: text.bodyMedium?.copyWith(color: c.rewardDeep),
          ),
        ),
        SizedBox(height: m.space3),
        PapoCard(
          color: c.brandSoft,
          borderColor: c.brandSoft,
          child: Text(
            l.onbFutureSelfLine(future),
            style: text.bodyLarge?.copyWith(color: c.brandDeep),
          ),
        ),
      ],
    );
  }
}
