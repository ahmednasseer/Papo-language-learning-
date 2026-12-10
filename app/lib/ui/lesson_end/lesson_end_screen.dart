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
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/lesson_end/lesson_end_view_model.dart';
import 'package:papo/ui/lesson_end/widgets/celebration_series.dart';
import 'package:papo/ui/lesson_end/widgets/end_stat_cards.dart';
import 'package:papo/ui/lesson_end/widgets/end_step_pages.dart';
import 'package:papo/ui/lesson_end/widgets/end_steps.dart';
import 'package:papo/ui/onboarding/sign_in_sheet.dart';

/// Lesson end («سلسلة احتفال نهاية الدرس», «احتفال قصير», «بداية ونهاية
/// حلوة»): the short series, then one summary with the way on. The next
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
/// reduced motion it is the one still summary with every fact on it
/// («سلسلة احتفال نهاية الدرس»، «مدد الحركة»).
class _EndFlow extends StatefulWidget {
  const new({required this.state, required this.onDone});

  final LessonEndUiState state;
  final VoidCallback onDone;

  @override
  State<_EndFlow> createState() => _EndFlowState();
}

class _EndFlowState extends State<_EndFlow> {
  bool _seriesDone = false;

  @override
  Widget build(BuildContext context) {
    final still = widget.state.fewerCelebrations || context.motion.reduced;
    if (still || _seriesDone) {
      return _EndBody(
        state: widget.state,
        onDone: widget.onDone,
        allFacts: still,
      );
    }
    return CelebrationSeries(
      steps: endStepsFor(widget.state),
      onFinished: () => setState(() => _seriesDone = true),
    );
  }
}

/// The last screen (step 6 of the board): the league place if the learner
/// joined it, «الجاي؟» with Papo AI and live, the one-time asks, and one
/// button to the map («إجراء رئيسي واحد»). With [allFacts] it also carries
/// everything the series would have said, without motion.
class _EndBody extends ConsumerWidget {
  const new({
    required this.state,
    required this.onDone,
    required this.allFacts,
  });

  final LessonEndUiState state;
  final VoidCallback onDone;
  final bool allFacts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final r = state.result;
    final lesson = state.lesson;
    final grammar = lesson?.kind == LessonKind.grammar;
    final league = state.league;
    final title = state.title;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.all(m.space5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (allFacts) ...[
                  const Center(child: _CelebrationMark()),
                  SizedBox(height: m.space4),
                  Semantics(
                    header: true,
                    child: Text(
                      lesson == null
                          ? l10n.doneReviewTitle
                          : l10n.doneTitle(
                              (r.perfect && r.firstTry == r.graded).toString(),
                            ),
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                    ),
                  ),
                  if (title != null) ...[
                    SizedBox(height: m.space2),
                    Center(
                      child: PapoTag(
                        label: switch (title.kind) {
                          EndTitleKind.speaking => l10n.endTitleSpeaking,
                          EndTitleKind.noMistakes => l10n.endNoMistakesTitle,
                          EndTitleKind.fixed => l10n.endTitleFixed(title.count),
                        },
                        icon: PapoIcons.medal,
                        background: c.rewardSoft,
                        foreground: c.rewardDeep,
                      ),
                    ),
                  ],
                  SizedBox(height: m.space5),
                  EndStatCards(result: r, animate: false),
                  SizedBox(height: m.space2),
                  Text(
                    l10n.donePendingNote,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: c.inkMuted),
                  ),
                  if (lesson != null) ...[
                    SizedBox(height: m.space4),
                    Text(l10n.endCanNowTitle, style: text.titleMedium),
                    SizedBox(height: m.space2),
                    EndCanNowCard(
                      canDoAr: lesson.canDoAr,
                      canDoDe: lesson.canDoDe,
                    ),
                  ],
                  if (r.streakDays > 0) ...[
                    SizedBox(height: m.space4),
                    PapoCard(
                      color: c.rewardSoft,
                      borderColor: c.rewardSoft,
                      child: Row(
                        children: [
                          PapoIcon(PapoIcons.flame, color: c.reward),
                          SizedBox(width: m.space3),
                          Expanded(
                            child: Text(
                              l10n.endStreakDays(r.streakDays),
                              style: text.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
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
                if (league != null) ...[
                  SizedBox(height: m.space3),
                  _LeagueCard(league: league),
                ],
                SizedBox(height: m.space4),
                Semantics(
                  header: true,
                  child: Text(l10n.endNextTitle, style: text.titleLarge),
                ),
                SizedBox(height: m.space1),
                Text(
                  lesson?.tomorrowAr ?? l10n.doneReviewTomorrow,
                  style: text.bodyMedium?.copyWith(color: c.inkMuted),
                ),
                SizedBox(height: m.space3),
                // Papo AI and live classes from inside the learning path, as
                // quiet cards under the one main button («إجراء رئيسي واحد»,
                // «Papo صاحبك مش أداة», «اللايف 6 بالكتير»).
                _NextCard(
                  leading: PapoMascot(size: m.space7, mood: PapoMood.happy),
                  title: l10n.doneNextTalkTitle,
                  body: l10n.doneNextTalkBody,
                  highlight: true,
                  onTap: () {
                    ref.invalidate(homeViewModelProvider);
                    context.go('/ai');
                  },
                ),
                SizedBox(height: m.space2),
                _NextCard(
                  leading: PapoIcon(
                    PapoIcons.live,
                    color: c.live,
                    size: m.space6,
                  ),
                  title: l10n.doneNextLiveTitle,
                  body: l10n.doneNextLiveBody,
                  onTap: () {
                    ref.invalidate(homeViewModelProvider);
                    context.go('/live');
                  },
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
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.all(m.space4),
          child: PapoButton(label: l10n.endToMap, onPressed: onDone),
        ),
      ],
    );
  }
}

/// The learner's league place, a rise only («دوري آمن»).
class _LeagueCard extends StatelessWidget {
  const new({required this.league});

  final EndLeague league;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return PapoCard(
      child: Row(
        children: [
          Container(
            width: m.space7 + m.space2,
            height: m.space7 + m.space2,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.correctSurface,
              borderRadius: BorderRadius.circular(m.radiusSmall),
            ),
            child: PapoIcon(PapoIcons.trophy, color: c.correctInk),
          ),
          SizedBox(width: m.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.endLeagueRank(league.rank, league.tierAr),
                  style: text.titleMedium,
                ),
                Text(
                  l10n.endLeagueSafe,
                  style: text.bodySmall?.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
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
    required this.leading,
    required this.title,
    required this.body,
    required this.onTap,
    this.highlight = false,
  });

  final Widget leading;
  final bool highlight;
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
      color: highlight ? c.brandSoft : null,
      borderColor: highlight ? c.brandSoft : null,
      semanticsLabel: '$title. $body',
      child: Row(
        children: [
          leading,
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
