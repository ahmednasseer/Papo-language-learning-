import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/reminders.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/lesson_end/lesson_end_view_model.dart';
import 'package:papo/ui/lesson_end/widgets/celebration_series.dart';
import 'package:papo/ui/onboarding/sign_in_sheet.dart';
import 'package:papo/ui/shop/flame_moment.dart';

/// One lesson-end screen («احتفال قصير», «بداية ونهاية حلوة»): a short
/// celebration that stops,
/// "بقيت تقدر…" in Arabic and German, then a look at tomorrow. The next
/// lesson never starts by itself («خلصت النهارده»).
class LessonEndScreen extends ConsumerWidget {
  const new({required this.lessonId, super.key});

  final String lessonId;

  void _done(BuildContext context, WidgetRef ref) {
    ref.invalidate(homeViewModelProvider);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/learn');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(lessonEndViewModelProvider(lessonId));
    return Scaffold(
      body: SafeArea(
        child: switch (state) {
          AsyncValue(:final Object error) => StateMessage(
            message: failureMessage(
              l10n,
              error is LessonEndLoadError
                  ? error.failure
                  : const UnexpectedFailure(),
            ),
            actionLabel: l10n.backHome,
            onAction: () => _done(context, ref),
          ),
          AsyncValue(:final value?) => _EndFlow(
            state: value,
            onDone: () => _done(context, ref),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}

/// The celebration series first, then the summary. With «احتفالات قليلة» or
/// reduced motion it is the one still summary («سلسلة احتفال نهاية الدرس»،
/// «مدد الحركة»).
class _EndFlow extends StatefulWidget {
  const new({required this.state, required this.onDone});

  final LessonEndUiState state;
  final VoidCallback onDone;

  @override
  State<_EndFlow> createState() => _EndFlowState();
}

class _EndFlowState extends State<_EndFlow> {
  bool _seriesDone = false;
  bool _flameDone = false;

  @override
  Widget build(BuildContext context) {
    final still = widget.state.fewerCelebrations || context.motion.reduced;
    // «ولّع الشعلة»: once a day, after the series and before the summary.
    if ((still || _seriesDone) && widget.state.lightFlame && !_flameDone) {
      return FlameMoment(
        days: widget.state.result.streakDays,
        onDone: () => setState(() => _flameDone = true),
      );
    }
    if (still || _seriesDone) {
      return _EndBody(state: widget.state, onDone: widget.onDone);
    }
    return CelebrationSeries(
      result: widget.state.result,
      lesson: widget.state.lesson,
      onFinished: () => setState(() => _seriesDone = true),
    );
  }
}

class _EndBody extends ConsumerWidget {
  const new({required this.state, required this.onDone});

  final LessonEndUiState state;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final r = state.result;
    final lesson = state.lesson;
    final grammar = lesson?.kind == LessonKind.grammar;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.all(m.space5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: state.fewerCelebrations
                      ? const _CelebrationMark()
                      : PapoMascot(
                          size: m.nodeSizeCurrent * 1.6,
                          mood: PapoMood.celebrate,
                        ),
                ),
                SizedBox(height: m.space4),
                Semantics(
                  header: true,
                  child: Text(
                    lesson == null
                        ? l10n.doneReviewTitle
                        : l10n.doneTitle(r.perfect.toString()),
                    textAlign: TextAlign.center,
                    style: text.headlineSmall,
                  ),
                ),
                SizedBox(height: m.space5),
                if (lesson != null)
                  PapoCard(
                    color: c.brandSoft,
                    borderColor: c.brandSoft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Gender is not asked yet, so the neutral branch.
                        Text(l10n.doneCanNow('other'), style: text.titleMedium),
                        SizedBox(height: m.space1),
                        Text(lesson.canDoAr, style: text.bodyLarge),
                        SizedBox(height: m.space2),
                        GermanText(
                          lesson.canDoDe,
                          style: text.bodyLarge?.copyWith(color: c.brandDeep),
                        ),
                      ],
                    ),
                  ),
                if (grammar) ...[
                  SizedBox(height: m.space3),
                  PapoCard(
                    semanticsLabel: l10n.doneGrammarAdded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.doneGrammarAdded, style: text.titleMedium),
                        Text(
                          l10n.doneGrammarReview,
                          style: text.bodySmall?.copyWith(color: c.inkMuted),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: m.space4),
                Wrap(
                  spacing: m.space2,
                  runSpacing: m.space2,
                  alignment: WrapAlignment.center,
                  children: [
                    _Pill(label: l10n.doneXp(r.xp)),
                    if (r.newWords > 0)
                      _Pill(label: l10n.doneWords(r.newWords)),
                    _Pill(label: l10n.streakDays(r.streakDays)),
                  ],
                ),
                SizedBox(height: m.space2),
                Text(
                  l10n.donePendingNote,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: c.inkMuted),
                ),
                SizedBox(height: m.space5),
                Text(
                  lesson?.tomorrowAr ?? l10n.doneReviewTomorrow,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge,
                ),
                if (state.askReminder) ...[
                  SizedBox(height: m.space4),
                  const _ReminderAsk(),
                ],
                if (state.askSaveProgress) ...[
                  SizedBox(height: m.space3),
                  PapoCard(
                    onTap: () => showSignInSheet(context),
                    semanticsLabel: l10n.signInSaveTitle,
                    child: Row(
                      children: [
                        PapoIcon(PapoIcons.cloudDone, color: c.brand),
                        SizedBox(width: m.space3),
                        Expanded(
                          child: Text(
                            l10n.doneSaveProgress,
                            style: text.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Papo AI and live classes from inside the learning path, as
                // quiet cards under the one main button («إجراء رئيسي واحد»,
                // «Papo صاحبك مش أداة», «اللايف 6 بالكتير»).
                SizedBox(height: m.space5),
                _NextCard(
                  icon: PapoIcons.ai,
                  title: l10n.doneNextTalkTitle,
                  body: l10n.doneNextTalkBody,
                  onTap: () {
                    ref.invalidate(homeViewModelProvider);
                    context.go('/ai');
                  },
                ),
                SizedBox(height: m.space2),
                _NextCard(
                  icon: PapoIcons.live,
                  title: l10n.doneNextLiveTitle,
                  body: l10n.doneNextLiveBody,
                  onTap: () {
                    ref.invalidate(homeViewModelProvider);
                    context.go('/live');
                  },
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.all(m.space4),
          child: PapoButton(label: l10n.doneOk, onPressed: onDone),
        ),
      ],
    );
  }
}

/// «الصلاحية في وقتها»: the reminder is offered after the first success; the
/// system
/// permission is asked only after the learner picks a time.
class _ReminderAsk extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_ReminderAsk> createState() => _ReminderAskState();
}

class _ReminderAskState extends ConsumerState<_ReminderAsk> {
  bool _answered = false;

  Future<void> _yes() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 18, minute: 0),
      helpText: l10n.reminderPickTime,
    );
    if (picked == null || !mounted) return;
    await ref
        .read(settingsControllerProvider.notifier)
        .change(
          (s) => s.copyWith(reminderMinutes: picked.hour * 60 + picked.minute),
        );
    await ref.read(notificationServiceProvider).requestPermission();
    await ref.read(reminderSchedulerProvider).reschedule(l10n);
    if (mounted) setState(() => _answered = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final anchor = ref.watch(profileControllerProvider).value?.routineAnchor;
    if (_answered) {
      return Semantics(
        liveRegion: true,
        child: Text(
          l10n.reminderSaved,
          textAlign: TextAlign.center,
          style: text.bodyMedium,
        ),
      );
    }
    return PapoCard(
      color: c.rewardSoft,
      borderColor: c.rewardSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            anchor == null ? l10n.reminderAsk : l10n.reminderAskAnchor(anchor),
            style: text.titleMedium,
          ),
          Text(
            l10n.reminderOnlyOne,
            style: text.bodySmall?.copyWith(color: c.rewardDeep),
          ),
          SizedBox(height: m.space3),
          PapoButton(label: l10n.reminderYes, onPressed: _yes),
          TextButton(
            onPressed: () => setState(() => _answered = true),
            child: Text(l10n.reminderNo),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PapoTag(
      label: label,
      background: c.rewardSoft,
      foreground: c.rewardDeep,
    );
  }
}

/// "احتفالات قليلة": a single check that grows once and stops («احتفال قصير»).
/// With reduced motion it only fades («tokens تقليل الحركة»).
class _CelebrationMark extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final motion = context.motion;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motion.celebrate,
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.scale(
          scale: motion.reduced ? 1 : 0.6 + 0.4 * t,
          child: child,
        ),
      ),
      child: Container(
        width: m.nodeSizeCurrent * 1.4,
        height: m.nodeSizeCurrent * 1.4,
        decoration: BoxDecoration(
          color: c.correctSurface,
          shape: BoxShape.circle,
        ),
        child: PapoIcon(
          PapoIcons.check,
          color: c.correctAccent,
          size: m.nodeSizeCurrent,
        ),
      ),
    );
  }
}

/// One "what's next" card at lesson end: icon, title and a short line.
class _NextCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final PapoIconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return PapoCard(
      onTap: onTap,
      semanticsLabel: '$title. $body',
      child: Row(
        children: [
          PapoIcon(icon, color: c.brand, size: m.space6),
          SizedBox(width: m.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                SizedBox(height: m.space1),
                Text(body, style: text.bodySmall?.copyWith(color: c.inkMuted)),
              ],
            ),
          ),
          PapoIcon(PapoIcons.chevron, color: c.inkMuted),
        ],
      ),
    );
  }
}
