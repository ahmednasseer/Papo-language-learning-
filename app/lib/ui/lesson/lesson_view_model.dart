import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/audio_service.dart';
import 'package:papo/data/services/recorder_service.dart';
import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/domain/engine/review_builder.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/lesson/lesson_draft.dart';

export 'package:papo/ui/lesson/lesson_draft.dart';

/// Lesson id that builds a review of due words instead of loading one.
const String reviewLessonId = 'review';

/// Lesson id for the "استماع بس" ear-training session.
const String listenLessonId = 'listen';

final class LessonUiState {
  const new({
    required this.session,
    required this.draft,
    required this.mic,
    this.saveFailure,
    this.finished = false,
  });

  final LessonSession session;
  final Draft draft;
  final MicStep mic;

  /// Saving the finished lesson failed; shown with a retry («مفيش إعادة تلقائية
  /// للكتابة»: the
  /// learner retries, the app never does it silently).
  final AppFailure? saveFailure;
  final bool finished;

  bool get hasAnswer => switch (session.current) {
    PickImageExercise() => draft.optionId != null,
    ChoiceExercise() => draft.choiceIndex != null,
    WordBankExercise() => draft.placed.isNotEmpty,
    TypeAnswerExercise() ||
    ListenTypeExercise() => draft.typed.trim().isNotEmpty,
    // Speaking and matching submit themselves.
    SpeakExercise() ||
    MatchPairsExercise() ||
    SayWordsExercise() ||
    TeachingStep() => false,
  };

  LessonUiState copyWith({
    LessonSession? session,
    Draft? draft,
    MicStep? mic,
    AppFailure? saveFailure,
    bool clearFailure = false,
    bool? finished,
  }) => LessonUiState(
    session: session ?? this.session,
    draft: draft ?? this.draft,
    mic: mic ?? this.mic,
    saveFailure: clearFailure ? null : (saveFailure ?? this.saveFailure),
    finished: finished ?? this.finished,
  );
}

final class LessonLoadError implements Exception {
  const new(this.failure);
  final AppFailure failure;
}

/// Drives one lesson. Grading and order live in the pure [LessonSession]
/// («domain لمحرك التعلم»); this class connects it to repositories, audio and
/// the screen.
class LessonViewModel extends AsyncNotifier<LessonUiState> {
  new(this.lessonId);

  final String lessonId;
  Timer? _flash;

  @override
  Future<LessonUiState> build() async {
    ref.onDispose(() => _flash?.cancel());
    final lesson = lessonId == reviewLessonId
        ? await _buildReview()
        : lessonId == listenLessonId
        ? await _buildListening()
        : switch (await ref.watch(lessonRepositoryProvider).lesson(lessonId)) {
            Ok(:final value) => value,
            Err(:final failure) => throw LessonLoadError(failure),
          };
    final micOk = await ref.read(recorderServiceProvider).hasPermission();
    final s = LessonUiState(
      session: LessonSession.start(
        lesson,
        startedAt: ref.read(clockProvider).now(),
      ),
      draft: const Draft(),
      mic: micOk ? MicStep.ready : MicStep.ask,
    );
    _prepareAudio(s.session);
    return s;
  }

  Future<Lesson> _buildReview() async {
    final packs = await ref.read(lessonRepositoryProvider).packs();
    final words = switch (packs) {
      Ok(:final value) => [for (final p in value) ...p.words],
      Err(:final failure) => throw LessonLoadError(failure),
    };
    final due = await ref.read(learnerStoreProvider).dueWordIds();
    final byId = {for (final w in words) w.id: w};
    final stamp = ref.read(clockProvider).now().millisecondsSinceEpoch;
    final lesson = const ReviewBuilder().build(
      sessionId: '$reviewLessonId-$stamp',
      due: [
        for (final d in due)
          if (byId[d.id] case final w?) DueWord(word: w, recall: d.recall),
      ],
      pool: words,
    );
    if (lesson.items.isEmpty) {
      throw const LessonLoadError(ContentMissingFailure(reviewLessonId));
    }
    return lesson;
  }

  Future<Lesson> _buildListening() async {
    final packs = await ref.read(lessonRepositoryProvider).packs();
    final words = switch (packs) {
      Ok(:final value) => [for (final p in value) ...p.words],
      Err(:final failure) => throw LessonLoadError(failure),
    };
    final known = await ref.read(learnerStoreProvider).dictionary(words);
    final list = switch (known) {
      Ok(:final value) => [for (final (w, _) in value) w],
      Err(:final failure) => throw LessonLoadError(failure),
    };
    if (list.isEmpty) {
      throw const LessonLoadError(ContentMissingFailure(listenLessonId));
    }
    final stamp = ref.read(clockProvider).now().millisecondsSinceEpoch;
    return const ReviewBuilder().buildListening(
      sessionId: '$reviewLessonId-$listenLessonId-$stamp',
      known: list,
    );
  }

  LessonUiState? get _s => state.value;
  void _emit(LessonUiState next) => state = AsyncData(next);
  bool get _editable => _s?.session.step is Answering;

  bool get _haptics =>
      ref.read(settingsControllerProvider).value?.hapticsOn ?? true;

  void _select() {
    if (_haptics) PapoHaptics.select();
  }

  /// «تجهيز الصوت الجاي»: get the next clip ready while the learner answers
  /// this one.
  void _prepareAudio(LessonSession s) {
    if (s.isFinished) return;
    final id = switch (s.current) {
      PickImageExercise(:final audioId) => audioId,
      ListenTypeExercise(:final audioId) => audioId,
      SpeakExercise(:final promptAudioId) => promptAudioId,
      ListenExamplesStep(:final lines) when lines.isNotEmpty =>
        lines.first.audioId,
      _ => null,
    };
    if (id != null) unawaited(ref.read(audioServiceProvider).prepare(id));
  }

  void _updateDraft(Draft Function(Draft) f) {
    final s = _s;
    if (s == null || !_editable) return;
    _emit(s.copyWith(draft: f(s.draft)));
  }

  void selectOption(String id) {
    _select();
    _updateDraft((d) => d.copyWith(optionId: id));
  }

  void selectChoice(int index) {
    _select();
    _updateDraft((d) => d.copyWith(choiceIndex: index));
  }

  void placeWord(int bankIndex) {
    if (_s?.draft.placed.contains(bankIndex) ?? true) return;
    _select();
    _updateDraft((d) => d.copyWith(placed: [...d.placed, bankIndex]));
  }

  void removePlaced(int position) {
    _select();
    _updateDraft((d) => d.copyWith(placed: [...d.placed]..removeAt(position)));
  }

  void setTyped(String text) => _updateDraft((d) => d.copyWith(typed: text));

  /// Plays any clip. A missing clip shows the sentence written («المسموع يظهر
  /// مكتوب»).
  Future<void> play(String audioId, {bool slow = false}) async {
    final result = await ref
        .read(audioServiceProvider)
        .play(audioId, slow: slow);
    if (result is Err<void>) {
      final now = _s;
      if (now == null) return;
      _emit(
        now.copyWith(
          draft: now.draft.copyWith(audioMissing: true, showWritten: true),
        ),
      );
    }
  }

  void cantHearNow() {
    final s = _s;
    if (s == null) return;
    _emit(s.copyWith(draft: s.draft.copyWith(showWritten: true)));
  }

  /// Teaching steps: "فهمت، كمّل".
  Future<void> acknowledge() async {
    final s = _s;
    if (s == null) return;
    final next = s.session.acknowledge();
    _emit(s.copyWith(session: next, draft: const Draft()));
    _prepareAudio(next);
    if (next.isFinished) await save();
  }

  // ---- Matching --------------------------------------------------------

  void tapMatch({int? arIndex, int? deIndex}) {
    final s = _s;
    final ex = s?.session.currentExercise;
    if (s == null || ex is! MatchPairsExercise || !_editable) return;
    final d = s.draft;
    if (arIndex != null && d.matched.contains(arIndex)) return;
    if (deIndex != null && d.matched.contains(deIndex)) return;
    _select();
    // «اسمع ووصّل»: a sound tile speaks on every tap; that is the question.
    if (ex.audioOnly && deIndex != null) {
      unawaited(play(ex.pairs[deIndex].audioId));
    }
    final a = arIndex ?? d.selectedAr;
    final b = deIndex ?? d.selectedDe;
    if (a == null || b == null) {
      _emit(
        s.copyWith(
          draft: d.copyWith(selectedAr: a, selectedDe: b, clearWrong: true),
        ),
      );
      return;
    }
    if (a == b) {
      final matched = {...d.matched, a};
      // A sound tile was just heard; say the word again only for text tiles.
      if (!ex.audioOnly || deIndex == null) {
        unawaited(play(ex.pairs[a].audioId));
      }
      _emit(
        s.copyWith(
          draft: d.copyWith(
            matched: matched,
            clearSelection: true,
            clearWrong: true,
          ),
        ),
      );
      if (matched.length == ex.pairs.length) {
        _submit(MatchedAllPairs(wrongTaps: d.wrongTaps));
      }
      return;
    }
    // Wrong pair: a short shake only, no red X, no sound («الكلام من غير X
    // أحمر»).
    _emit(
      s.copyWith(
        draft: d.copyWith(
          wrongPair: (a, b),
          wrongTaps: d.wrongTaps + 1,
          clearSelection: true,
        ),
      ),
    );
    _flash?.cancel();
    _flash = Timer(const Duration(milliseconds: 600), () {
      final now = _s;
      if (now != null) {
        _emit(now.copyWith(draft: now.draft.copyWith(clearWrong: true)));
      }
    });
  }

  // ---- Speaking --------------------------------------------------------

  Future<void> allowMic() async {
    final result = await ref.read(recorderServiceProvider).requestPermission();
    final s = _s;
    if (s == null) return;
    _emit(
      s.copyWith(
        mic: result == MicPermission.granted ? MicStep.ready : MicStep.silent,
      ),
    );
  }

  void micLater() {
    final s = _s;
    if (s != null) _emit(s.copyWith(mic: MicStep.silent));
  }

  Future<void> toggleRecording() async {
    final s = _s;
    final ex = s?.session.currentExercise;
    if (s == null || ex is! SpeakExercise) return;
    final recorder = ref.read(recorderServiceProvider);
    if (s.mic == MicStep.ready) {
      final stamp = ref.read(clockProvider).now().millisecondsSinceEpoch;
      final started = await recorder.start('${ex.id}-$stamp');
      if (started is Ok<void>) _emit(s.copyWith(mic: MicStep.recording));
      return;
    }
    if (s.mic != MicStep.recording) return;
    final stopped = await recorder.stop();
    final now = _s;
    if (now == null) return;
    switch (stopped) {
      case Ok(value: final path):
        await ref
            .read(recordingsRepositoryProvider)
            .save(exerciseId: ex.id, sentence: ex.targetDe, path: path);
        _emit(
          now.copyWith(
            mic: MicStep.ready,
            draft: now.draft.copyWith(recordingPath: path),
          ),
        );
        _submit(const SpokeSentence(recorded: true));
      case Err():
        _emit(now.copyWith(mic: MicStep.ready));
    }
  }

  Future<void> playMyRecording() async {
    final path = _s?.draft.recordingPath;
    if (path != null) await ref.read(audioServiceProvider).playFile(path);
  }

  void saidSilently() => _submit(const SpokeSentence(recorded: false));

  /// «قول الكلمات»: the last card was said.
  void saidAllWords() => _submit(const SaidAllWords());

  // ---- Checking --------------------------------------------------------

  void check() {
    final s = _s;
    final ex = s?.session.currentExercise;
    if (s == null || ex == null || !s.hasAnswer || !_editable) return;
    final d = s.draft;
    final answer = switch (ex) {
      PickImageExercise() => PickedOption(d.optionId!),
      ChoiceExercise() => ChosenIndex(d.choiceIndex!),
      WordBankExercise(:final bank) => PlacedWords([
        for (final i in d.placed) bank[i],
      ]),
      TypeAnswerExercise() || ListenTypeExercise() => TypedText(d.typed),
      SpeakExercise() => const SpokeSentence(recorded: false),
      MatchPairsExercise() => MatchedAllPairs(wrongTaps: d.wrongTaps),
      SayWordsExercise() => const SaidAllWords(),
    };
    _submit(answer);
  }

  void _submit(Answer answer) {
    final s = _s;
    final ex = s?.session.currentExercise;
    if (s == null || ex == null) return;
    final next = s.session.submit(answer);
    _emit(s.copyWith(session: next));
    final audio = ref.read(audioServiceProvider);
    switch (next.step) {
      case ShowingCorrect():
        unawaited(audio.playFeedback(FeedbackSound.correct));
        if (_haptics) PapoHaptics.correct();
      // «قرّبت» is a second look, not a mistake: no wrong sound or buzz.
      case ShowingHint(nearMiss: true):
        if (_haptics) PapoHaptics.select();
      case ShowingHint() || ShowingAnswer():
        // «الكلام من غير صوت غلط»: never a wrong sound or buzz in speaking or
        // matching.
        if (!Grader.isAlwaysPractice(ex)) {
          unawaited(audio.playFeedback(FeedbackSound.wrongSoft));
          if (_haptics) PapoHaptics.softWrong();
        }
      case Answering():
        break;
    }
  }

  /// "كمّل" / "جرّب تاني" on the feedback panel.
  Future<void> next() async {
    final s = _s;
    if (s == null) return;
    final wasHint = s.session.step is ShowingHint;
    final session = s.session.advance();
    if (wasHint) {
      // Same exercise again, wrong answer cleared so it is a real retry.
      _emit(
        s.copyWith(
          session: session,
          draft: Draft(
            showWritten: s.draft.showWritten,
            audioMissing: s.draft.audioMissing,
          ),
        ),
      );
      return;
    }
    _emit(s.copyWith(session: session, draft: const Draft()));
    _prepareAudio(session);
    if (session.isFinished) await save();
  }

  /// Writes the lesson, memory and events once («outbox في نفس الـ
  /// transaction»). Called again only
  /// when the learner taps retry after a failure («مفيش إعادة تلقائية
  /// للكتابة»).
  Future<void> save() async {
    final s = _s;
    if (s == null || !s.session.isFinished || s.finished) return;
    final result = await ref
        .read(progressRepositoryProvider)
        .recordLessonFinished(s.session);
    switch (result) {
      case Ok():
        unawaited(
          ref.read(audioServiceProvider).playFeedback(FeedbackSound.celebrate),
        );
        _emit(s.copyWith(finished: true, clearFailure: true));
        // «مواعيد المزامنة»: try a sync at the end of every lesson; offline is
        // fine.
        unawaited(ref.read(outboxSyncerProvider).run());
      case Err(:final failure):
        _emit(s.copyWith(saveFailure: failure));
    }
  }
}

final AsyncNotifierProviderFamily<LessonViewModel, LessonUiState, String>
lessonViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<LessonViewModel, LessonUiState, String>(LessonViewModel.new);
