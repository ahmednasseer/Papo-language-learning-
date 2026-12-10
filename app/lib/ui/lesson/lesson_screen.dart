import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/lesson/lesson_view_model.dart';
import 'package:papo/ui/lesson/widgets/choice_view.dart';
import 'package:papo/ui/lesson/widgets/combo_burst.dart';
import 'package:papo/ui/lesson/widgets/feedback_panel.dart';
import 'package:papo/ui/lesson/widgets/fixed_peek.dart';
import 'package:papo/ui/lesson/widgets/lesson_top_bar.dart';
import 'package:papo/ui/lesson/widgets/listen_type_view.dart';
import 'package:papo/ui/lesson/widgets/match_view.dart';
import 'package:papo/ui/lesson/widgets/papo_says.dart';
import 'package:papo/ui/lesson/widgets/pick_image_view.dart';
import 'package:papo/ui/lesson/widgets/say_words_view.dart';
import 'package:papo/ui/lesson/widgets/speak_view.dart';
import 'package:papo/ui/lesson/widgets/teaching_views.dart';
import 'package:papo/ui/lesson/widgets/word_bank_view.dart';

/// A lesson, full screen without the tab bar (A-Map). Never shows a loading
/// state: content is local and ready («الدرس من غير تحميل»).
class LessonScreen extends ConsumerWidget {
  const new({required this.lessonId, super.key});

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = lessonViewModelProvider(lessonId);
    final l10n = AppLocalizations.of(context);

    ref.listen(provider, (previous, next) {
      final now = next.value;
      if (now != null &&
          now.finished &&
          !(previous?.value?.finished ?? false)) {
        context.pushReplacement('/lesson/$lessonId/done');
      }
    });

    final state = ref.watch(provider);
    return Scaffold(
      body: SafeArea(
        child: switch (state) {
          AsyncValue(:final Object error) => StateMessage(
            message:
                error is LessonLoadError &&
                    error.failure is ContentMissingFailure &&
                    (lessonId == reviewLessonId || lessonId == listenLessonId)
                ? l10n.reviewNothingDue
                : failureMessage(
                    l10n,
                    error is LessonLoadError
                        ? error.failure
                        : const UnexpectedFailure(),
                  ),
            actionLabel: l10n.backHome,
            onAction: () => context.pop(),
          ),
          AsyncValue(:final value?) => _LessonBody(
            lessonId: lessonId,
            state: value,
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}

class _LessonBody extends ConsumerWidget {
  const new({required this.lessonId, required this.state});

  final String lessonId;
  final LessonUiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(lessonViewModelProvider(lessonId).notifier);
    final l10n = AppLocalizations.of(context);
    final m = context.metrics;
    final session = state.session;

    if (session.isFinished) {
      final failure = state.saveFailure;
      return failure == null
          ? const SizedBox.shrink()
          : StateMessage(
              message: failureMessage(l10n, failure),
              actionLabel: l10n.retry,
              onAction: vm.save,
            );
    }

    final step = session.step;
    final current = session.current;
    final exercise = session.currentExercise;
    final calm =
        (ref.watch(settingsControllerProvider).value?.fewerCelebrations ??
            false) ||
        context.motion.reduced;
    // A miss fixed on its second pass («بعد الغلط نسأل تاني»).
    final fixed = !calm && step is ShowingCorrect && session.isRetry;
    final footer = switch (current) {
      ListenExamplesStep() => _Footer(
        child: PapoButton(label: l10n.lessonGotIt, onPressed: vm.acknowledge),
      ),
      RuleTableStep() => _Footer(
        child: PapoButton(
          label: l10n.lessonLetsPractice,
          onPressed: vm.acknowledge,
        ),
      ),
      // Speaking and matching finish by themselves: no check button.
      SpeakExercise() ||
      MatchPairsExercise() ||
      SayWordsExercise() when step is Answering => const SizedBox.shrink(),
      _ when step is Answering => _Footer(
        child: PapoButton(
          label: l10n.check,
          onPressed: state.hasAnswer ? vm.check : null,
        ),
      ),
      _ => FeedbackPanel(
        key: ValueKey('fb-${session.position}-$step'),
        step: step,
        practice: exercise != null && Grader.isAlwaysPractice(exercise),
        peek: !fixed,
        onNext: vm.next,
      ),
    };

    final burst =
        !calm &&
        step is ShowingCorrect &&
        ComboBurst.showsAt(session.correctInARow);
    final body = Column(
      children: [
        LessonTopBar(
          done: session.completed,
          total: session.total,
          isRetry: session.isRetry,
          inARow: session.correctInARow,
          onClose: () => _confirmLeave(context, session),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.all(m.space4),
                  child: KeyedSubtree(
                    key: ValueKey('item-${session.position}'),
                    child: _ItemView(lessonId: lessonId, state: state),
                  ),
                ),
              ),
              if (fixed)
                Positioned.fill(
                  child: FixedPeek(key: ValueKey('fixed-${session.position}')),
                ),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: context.motion.feedbackIn,
          reverseDuration: context.motion.feedbackOut,
          child: footer,
        ),
      ],
    );
    return Stack(
      children: [
        body,
        if (burst)
          Positioned.fill(
            child: ComboBurst(
              key: ValueKey('burst-${session.position}'),
              count: session.correctInARow,
            ),
          ),
      ],
    );
  }

  Future<void> _confirmLeave(BuildContext context, LessonSession s) async {
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.quitTitle),
        content: Text(l10n.quitBody(s.total - s.completed)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.quitContinue),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.quitExit),
          ),
        ],
      ),
    );
    if ((leave ?? false) && context.mounted) context.pop();
  }
}

class _Footer extends StatelessWidget {
  const new({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.all(context.metrics.space4),
    child: child,
  );
}

class _ItemView extends ConsumerWidget {
  const new({required this.lessonId, required this.state});

  final String lessonId;
  final LessonUiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(lessonViewModelProvider(lessonId).notifier);
    final open = state.session.step is Answering;
    final d = state.draft;
    return switch (state.session.current) {
      final ListenExamplesStep s => ListenExamplesView(
        step: s,
        onPlay: vm.play,
      ),
      final RuleTableStep s => RuleTableView(step: s, onPlay: vm.play),
      final PickImageExercise e => PickImageView(
        exercise: e,
        selectedId: d.optionId,
        onSelect: open ? vm.selectOption : null,
        onPlay: () => vm.play(e.audioId),
        newWords: ref.watch(newWordsProvider(lessonId)).value ?? const [],
      ),
      final ChoiceExercise e => ChoiceView(
        exercise: e,
        selected: d.choiceIndex,
        onSelect: open ? vm.selectChoice : null,
      ),
      final WordBankExercise e => WordBankView(
        exercise: e,
        placed: d.placed,
        onPlace: open ? vm.placeWord : null,
        onRemove: open ? vm.removePlaced : null,
      ),
      final TypeAnswerExercise e => TypeAnswerView(
        exercise: e,
        typed: d.typed,
        enabled: open,
        onChanged: vm.setTyped,
      ),
      final ListenTypeExercise e => ListenTypeView(
        exercise: e,
        draft: d,
        enabled: open,
        onPlay: () => vm.play(e.audioId),
        onPlaySlow: () => vm.play(e.audioId, slow: true),
        onCantHear: vm.cantHearNow,
        onChanged: vm.setTyped,
      ),
      final SpeakExercise e => SpeakView(
        exercise: e,
        mic: state.mic,
        enabled: open,
        onPlayPrompt: () => vm.play(e.promptAudioId),
        onPlayTarget: () => vm.play(e.targetAudioId),
        onAllowMic: vm.allowMic,
        onLater: vm.micLater,
        onToggleRecord: vm.toggleRecording,
        onSaidSilently: vm.saidSilently,
      ),
      final SayWordsExercise e => SayWordsView(
        exercise: e,
        enabled: open,
        onPlay: vm.play,
        onDone: vm.saidAllWords,
      ),
      final MatchPairsExercise e => MatchView(
        exercise: e,
        draft: d,
        onTapAr: (i) => vm.tapMatch(arIndex: i),
        onTapDe: (i) => vm.tapMatch(deIndex: i),
      ),
    };
  }
}
