import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/settings_repository.dart';
import 'package:papo/domain/engine/study_plan.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/reminders.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/home/home_view_model.dart';

enum _Step { hello, why, goal, routine, review, streak, reminder, summary }

enum _Why { exam, work, study, family, travel, love }

/// The welcome-back journey after 3+ quiet days («رحلة الالتزام»، «رجوع اللي
/// غاب»): short screens, one promise each, with real learning in the middle
/// (the review), and «بعدين» on every one. Papo is glad, never blaming
/// («Papo عمره ما يحسّس بالذنب»). Design: board «Return» in
/// `papo-brain/ARTIFACTS.md`.
class ReturnJourneyScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ReturnJourneyScreen> createState() =>
      _ReturnJourneyScreenState();
}

class _ReturnJourneyScreenState extends ConsumerState<ReturnJourneyScreen> {
  _Step _step = _Step.hello;
  final Set<_Why> _why = {};
  int _minutes = 10;
  int _anchor = 1;
  TimeOfDay _time = const TimeOfDay(hour: 7, minute: 30);
  DateTime? _exam;
  int _streakGoal = 7;
  int _due = 0;

  static const List<int> _minuteOptions = [5, 10, 15, 20];
  static const List<int> _streakOptions = [7, 14, 30, 50];

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileControllerProvider).value;
    if (p != null) {
      _minutes = _minuteOptions.contains(p.dailyMinutes) ? p.dailyMinutes : 10;
      _exam = p.examDate;
      _why.addAll(switch (p.reason) {
        LearnReason.goetheExam => [_Why.exam],
        LearnReason.work => [_Why.work],
        LearnReason.study => [_Why.study],
        LearnReason.familyVisa => [_Why.family],
        LearnReason.self => [_Why.love],
        null => const <_Why>[],
      });
    }
    unawaited(_loadDue());
  }

  Future<void> _loadDue() async {
    final r = await ref.read(learnerRepositoryProvider).dueCount();
    if (!mounted) return;
    if (r case Ok(:final int value)) setState(() => _due = value);
  }

  List<String> _anchors(AppLocalizations l) => [
    l.retAnchorFajr,
    l.retAnchorCommute,
    l.retAnchorLunch,
    l.retAnchorTea,
    l.retAnchorSleep,
  ];

  String _timeText(BuildContext context) =>
      MaterialLocalizations.of(context).formatTimeOfDay(_time);

  void _next() {
    var i = _step.index + 1;
    // Nothing faded: no review to sit through.
    if (i == _Step.review.index && _due == 0) i++;
    if (i >= _Step.values.length) return _close();
    setState(() => _step = _Step.values[i]);
  }

  void _close() {
    ref.invalidate(homeViewModelProvider);
    context.go('/learn');
  }

  LearnReason? get _reason => switch (_why) {
    _ when _why.contains(_Why.exam) => LearnReason.goetheExam,
    _ when _why.contains(_Why.work) => LearnReason.work,
    _ when _why.contains(_Why.study) => LearnReason.study,
    _ when _why.contains(_Why.family) => LearnReason.familyVisa,
    _ when _why.isNotEmpty => LearnReason.self,
    _ => null,
  };

  Future<void> _saveWhy() async {
    final reason = _reason;
    if (reason != null) {
      await ref
          .read(profileControllerProvider.notifier)
          .change((p) => p.copyWith(reason: reason));
    }
    _next();
  }

  Future<void> _saveGoal() async {
    await ref
        .read(profileControllerProvider.notifier)
        .change((p) => p.copyWith(dailyMinutes: _minutes));
    _next();
  }

  Future<void> _saveRoutine() async {
    final l = AppLocalizations.of(context);
    await ref
        .read(profileControllerProvider.notifier)
        .change(
          (p) =>
              p.copyWith(routineAnchor: _anchors(l)[_anchor], examDate: _exam),
        );
    _next();
  }

  Future<void> _review() async {
    await context.push('/lesson/review');
    if (mounted) _next();
  }

  Future<void> _saveStreak() async {
    await ref
        .read(settingsControllerProvider.notifier)
        .change((s) => s.copyWith(streakGoalDays: _streakGoal));
    _next();
  }

  Future<void> _saveReminder() async {
    final l = AppLocalizations.of(context);
    await ref
        .read(settingsControllerProvider.notifier)
        .change(
          (s) => s.copyWith(reminderMinutes: _time.hour * 60 + _time.minute),
        );
    // «الصلاحية في وقتها»: the system asks only after the learner said yes.
    await ref.read(notificationServiceProvider).requestPermission();
    await ref.read(reminderSchedulerProvider).reschedule(l);
    _next();
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null && mounted) setState(() => _time = t);
  }

  Future<void> _pickExam() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
      initialDate: _exam ?? now.add(const Duration(days: 90)),
    );
    if (d != null && mounted) setState(() => _exam = d);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final review = _step == _Step.review;
    final progress = (_step.index + 1) / _Step.values.length;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                m.space4,
                m.space3,
                m.space2,
                m.space1,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(m.radiusPill),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: m.space2,
                        color: review ? c.correctAccent : c.brand,
                        backgroundColor: c.border,
                      ),
                    ),
                  ),
                  if (_step != _Step.summary)
                    TextButton(
                      onPressed: _step == _Step.hello ? _close : _next,
                      child: Text(
                        _step == _Step.hello ? l.retSkipAll : l.retLater,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.all(m.space4),
                child: switch (_step) {
                  _Step.hello => _hello(l),
                  _Step.why => _whyStep(l),
                  _Step.goal => _goalStep(l),
                  _Step.routine => _routineStep(l),
                  _Step.review => _reviewStep(l),
                  _Step.streak => _streakStep(l),
                  _Step.reminder => _reminderStep(l),
                  _Step.summary => _summaryStep(l),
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
    );
  }

  Widget _footer(AppLocalizations l) => switch (_step) {
    _Step.hello => PapoButton(label: l.welcomeBackGo, onPressed: _next),
    _Step.why => PapoButton(
      label: l.retNext,
      onPressed: _why.isEmpty ? null : _saveWhy,
    ),
    _Step.goal => PapoButton(
      label: l.retCommitMinutes(_minutes),
      onPressed: _saveGoal,
    ),
    _Step.routine => PapoButton(label: l.retPromise, onPressed: _saveRoutine),
    _Step.review => PapoButton(
      label: l.retReviewGo,
      tone: PapoButtonTone.correct,
      onPressed: _review,
    ),
    _Step.streak => PapoButton(
      label: l.retCommitStreak(_streakGoal),
      onPressed: _saveStreak,
    ),
    _Step.reminder => PapoButton(
      label: l.retReminderGo,
      onPressed: _saveReminder,
    ),
    _Step.summary => PapoButton(label: l.retToMap, onPressed: _close),
  };

  Widget _hello(AppLocalizations l) {
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        SizedBox(height: m.space5),
        PapoMascot(
          size: m.nodeSizeCurrent * 2.2,
          scene: PapoScene.hug,
          semanticLabel: l.papoName,
        ),
        SizedBox(height: m.space4),
        Semantics(
          header: true,
          child: Text(
            l.welcomeBackTitle,
            textAlign: TextAlign.center,
            style: text.headlineMedium,
          ),
        ),
        SizedBox(height: m.space3),
        Text(
          l.welcomeBackBody,
          textAlign: TextAlign.center,
          style: text.bodyLarge?.copyWith(color: context.colors.inkMuted),
        ),
      ],
    );
  }

  String _reply(AppLocalizations l) => switch (_why) {
    _ when _why.contains(_Why.exam) && _why.contains(_Why.work) =>
      l.retReplyExamWork,
    _ when _why.contains(_Why.exam) => l.retReplyExam,
    _ when _why.contains(_Why.work) => l.retReplyWork,
    _ when _why.contains(_Why.study) => l.retReplyStudy,
    _ when _why.contains(_Why.family) => l.retReplyFamily,
    _ => l.retReplySelf,
  };

  Widget _whyStep(AppLocalizations l) {
    final labels = {
      _Why.exam: l.retWhyExam,
      _Why.work: l.retWhyWork,
      _Why.study: l.retWhyStudy,
      _Why.family: l.retWhyFamily,
      _Why.travel: l.retWhyTravel,
      _Why.love: l.retWhyLove,
    };
    return _Asked(
      question: l.retWhyAsk,
      children: [
        for (final e in labels.entries)
          _Option(
            selected: _why.contains(e.key),
            onTap: () => setState(
              () => _why.contains(e.key) ? _why.remove(e.key) : _why.add(e.key),
            ),
            child: Text(e.value),
          ),
        if (_why.isNotEmpty) _Note(_reply(l), highlight: true),
      ],
    );
  }

  Widget _goalStep(AppLocalizations l) {
    final kinds = [
      l.retGoalLight,
      l.retGoalSteady,
      l.retGoalSerious,
      l.retGoalIntense,
    ];
    final level = ref.watch(profileControllerProvider).value?.goalLevel ?? 'A1';
    return _Asked(
      question: l.retGoalAsk,
      children: [
        for (final (i, min) in _minuteOptions.indexed)
          _Option(
            selected: _minutes == min,
            onTap: () => setState(() => _minutes = min),
            trailing: Text(
              l.retMonths(StudyPlan.monthsTo(level, min)),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            child: Text('${l.retMinutes(min)} · ${kinds[i]}'),
          ),
        _Note(l.retGoalNote),
      ],
    );
  }

  Widget _routineStep(AppLocalizations l) {
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final anchors = _anchors(l);
    final exam = _exam;
    return _Asked(
      question: l.retRoutineAsk,
      children: [
        Wrap(
          spacing: m.space2,
          runSpacing: m.space2,
          children: [
            for (final (i, a) in anchors.indexed)
              ChoiceChip(
                label: Text(a),
                selected: _anchor == i,
                onSelected: (_) => setState(() => _anchor = i),
              ),
          ],
        ),
        _Option(
          onTap: _pickTime,
          trailing: Text(
            _timeText(context),
            style: text.titleLarge?.copyWith(color: c.brand),
          ),
          child: Text(l.retTimeAsk),
        ),
        _Option(
          onTap: _pickExam,
          trailing: Text(
            exam == null
                ? l.retExamPick
                : MaterialLocalizations.of(context).formatMediumDate(exam),
            style: text.titleSmall?.copyWith(color: c.brand),
          ),
          child: Text('${l.retExamAsk} ${l.retOptional}'),
        ),
        _Note(
          l.retWhenThen(anchors[_anchor], _timeText(context)),
          highlight: true,
        ),
      ],
    );
  }

  Widget _reviewStep(AppLocalizations l) => _Asked(
    question: l.retReviewTitle,
    children: [_Note(l.retReviewBody(_due)), _Note(l.retReviewNote)],
  );

  Widget _streakStep(AppLocalizations l) => _Asked(
    question: l.retStreakAsk,
    children: [
      for (final d in _streakOptions)
        _Option(
          selected: _streakGoal == d,
          onTap: () => setState(() => _streakGoal = d),
          child: Text(l.retStreakDays(d)),
        ),
      _Note(l.retStreakNote),
    ],
  );

  Widget _reminderStep(AppLocalizations l) {
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return _Asked(
      question: l.retReminderAsk(_timeText(context)),
      children: [
        SizedBox(height: m.space4),
        // What the one daily message looks like, before the system asks
        // («إشعار فيه قيمة»).
        Container(
          padding: EdgeInsetsDirectional.all(m.space4),
          decoration: BoxDecoration(
            color: scheme.inverseSurface,
            borderRadius: BorderRadius.circular(m.radiusCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.retReminderTitle(_timeText(context)),
                style: text.titleSmall?.copyWith(
                  color: scheme.onInverseSurface,
                ),
              ),
              SizedBox(height: m.space1),
              Text(
                l.retReminderPreview,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onInverseSurface,
                ),
              ),
            ],
          ),
        ),
        _Note(l.retReminderNote),
      ],
    );
  }

  Widget _summaryStep(AppLocalizations l) {
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final days = switch (ref.watch(_streakNowProvider)) {
      AsyncData(:final value) => value,
      _ => 0,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l.retPlanReady, style: text.headlineSmall),
        ),
        SizedBox(height: m.space4),
        _Card(color: c.rewardSoft, child: Text(l.retStreakNow(days))),
        SizedBox(height: m.space3),
        _Card(
          color: c.brandSoft,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l.retFreezeTitle} ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: l.retFreezeBody),
              ],
            ),
          ),
        ),
        SizedBox(height: m.space3),
        _Card(
          color: c.brandSoft,
          child: Text(
            l.retSummary(
              _minutes,
              _anchors(l)[_anchor],
              _timeText(context),
              _streakGoal,
            ),
            style: text.bodyLarge?.copyWith(color: c.brandDeep),
          ),
        ),
      ],
    );
  }
}

final FutureProvider<int> _streakNowProvider = FutureProvider.autoDispose<int>((
  ref,
) async {
  final r = await ref.read(progressRepositoryProvider).snapshot();
  return switch (r) {
    Ok(:final value) => value.streakDays,
    Err() => 0,
  };
});

/// Papo asks, beside his small picture, then the choices.
class _Asked extends StatelessWidget {
  const new({required this.question, required this.children});

  final String question;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PapoMascot(size: m.nodeSize),
            SizedBox(width: m.space2),
            Expanded(
              child: Semantics(header: true, child: _Bubble(text: question)),
            ),
          ],
        ),
        SizedBox(height: m.space3),
        for (final w in children) ...[w, SizedBox(height: m.space2)],
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    return Container(
      padding: EdgeInsetsDirectional.all(m.space3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: c.border, width: 2),
        borderRadius: BorderRadius.circular(m.radiusCard),
      ),
      child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}

class _Option extends StatelessWidget {
  const new({
    required this.child,
    required this.onTap,
    this.selected = false,
    this.trailing,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool selected;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final trailing = this.trailing;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(m.radiusCard),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: m.space4,
            vertical: m.space3,
          ),
          decoration: BoxDecoration(
            color: selected
                ? c.brandSoft
                : Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(color: selected ? c.brand : c.border, width: 2),
              left: BorderSide(color: selected ? c.brand : c.border, width: 2),
              right: BorderSide(color: selected ? c.brand : c.border, width: 2),
              bottom: BorderSide(
                color: selected ? c.brand : c.border,
                width: 4,
              ),
            ),
            borderRadius: BorderRadius.circular(m.radiusCard),
          ),
          child: Row(
            children: [
              Expanded(
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : null,
                    color: selected ? c.brandDeep : null,
                  ),
                  child: child,
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: m.space2),
                Flexible(child: trailing),
              ],
              if (selected && trailing == null)
                Icon(Icons.check_rounded, color: c.brand),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const new(this.text, {this.highlight = false});

  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = Theme.of(context).textTheme.bodyMedium;
    if (!highlight) {
      return Text(text, style: style?.copyWith(color: c.inkMuted));
    }
    return _Card(
      color: c.brandSoft,
      child: Text(text, style: style?.copyWith(color: c.brandDeep)),
    );
  }
}

class _Card extends StatelessWidget {
  const new({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Container(
      padding: EdgeInsetsDirectional.all(m.space4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(m.radiusCard),
      ),
      child: child,
    );
  }
}
