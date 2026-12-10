import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/lesson/lesson_view_model.dart';

/// The title the learner earned in this lesson, only when it really happened
/// («سلسلة احتفال نهاية الدرس»: «نجم الكلام»، «من غير غلط»، «صلّحت 3 غلطات»).
enum EndTitleKind { speaking, noMistakes, fixed }

final class EndTitle {
  const new(this.kind, this.count);

  /// 🔵 Said German out loud this many times or more: «نجم الكلام».
  static const int speakingFrom = 3;

  /// Speaking first (the hardest skill, «الكلام جزء أساسي»), then a clean
  /// lesson, then fixed mistakes. `null` when nothing stood out.
  static EndTitle? from(LessonResult r) {
    if (r.spoken >= speakingFrom) {
      return EndTitle(EndTitleKind.speaking, r.spoken);
    }
    // Every graded answer right the first time; a hint is not «من غير غلط».
    if (r.graded > 0 && r.firstTry == r.graded) {
      return EndTitle(EndTitleKind.noMistakes, r.graded);
    }
    if (r.fixed > 0) return EndTitle(EndTitleKind.fixed, r.fixed);
    return null;
  }

  final EndTitleKind kind;
  final int count;
}

/// The learner's place in the weekly league, shown only when they joined it
/// («الدوري اختياري») and only as a rise («دوري آمن»).
final class EndLeague {
  const new({required this.tierAr, required this.rank});
  final String tierAr;
  final int rank;
}

final class LessonEndUiState {
  const new({
    required this.lesson,
    required this.result,
    required this.askReminder,
    required this.askSaveProgress,
    required this.fewerCelebrations,
    this.title,
    this.league,
    this.lessonNumber,
    this.lessonCount,
  });

  final EndTitle? title;
  final EndLeague? league;

  /// «الدرس 3 من 6» under «خلصت الدرس!»; `null` for a review session.
  final int? lessonNumber;
  final int? lessonCount;

  /// 🔵 Words of A1 («عدد كلمات كل مستوى»): the «طريقك لـ A1» bar.
  static const int a1Words = 650;

  int get a1Percent =>
      (result.totalWords * 100 / a1Words).round().clamp(0, 100);

  /// `null` for a review session: there is no authored lesson behind it.
  final Lesson? lesson;
  final LessonResult result;

  /// «الصلاحية في وقتها»: offer the one daily reminder after the first success,
  /// only
  /// if no time was chosen yet.
  final bool askReminder;

  /// «أول درس قبل الحساب»: after a lesson, a gentle "احفظ تقدمك" while not
  /// signed in.
  final bool askSaveProgress;
  final bool fewerCelebrations;
}

final class LessonEndLoadError implements Exception {
  const new(this.failure);
  final AppFailure failure;
}

/// Reads the saved result by lesson id, so the route carries only the id
/// («التنقل بـ go_router»).
class LessonEndViewModel extends AsyncNotifier<LessonEndUiState> {
  new(this.lessonId);

  final String lessonId;

  @override
  Future<LessonEndUiState> build() async {
    final progress = ref.watch(progressRepositoryProvider);
    final isReview = lessonId == reviewLessonId || lessonId == listenLessonId;
    final lesson = isReview
        ? null
        : switch (await ref.watch(lessonRepositoryProvider).lesson(lessonId)) {
            Ok(:final value) => value,
            Err(:final failure) => throw LessonEndLoadError(failure),
          };
    final result = await (isReview
        ? progress.lastResultLike('$reviewLessonId-')
        : progress.lastResult(lessonId));
    final settings = await ref.watch(settingsControllerProvider.future);
    final auth = ref.watch(authServiceProvider);
    final league = settings.leagueOn ? await _league() : null;
    final (number, count) = lesson == null
        ? (null, null)
        : await _position(lesson.id);
    return switch (result) {
      Ok(:final value) => LessonEndUiState(
        lesson: lesson,
        result: value,
        title: EndTitle.from(value),
        league: league,
        lessonNumber: number,
        lessonCount: count,
        askReminder: settings.reminderMinutes == null,
        askSaveProgress: auth.available && auth.currentUser == null,
        fewerCelebrations: settings.fewerCelebrations,
      ),
      Err(:final failure) => throw LessonEndLoadError(failure),
    };
  }

  /// Only a place the server confirmed; offline means no league card, never a
  /// guess («رقم السيرفر يكسب»).
  Future<EndLeague?> _league() async {
    final standing = await ref.read(leagueServiceProvider).standing();
    if (standing case Ok(:final value)) {
      final i = value.entries.indexWhere((e) => e.isMe);
      if (i >= 0) return EndLeague(tierAr: value.tierAr, rank: i + 1);
    }
    return null;
  }

  Future<(int?, int?)> _position(String id) async {
    final packs = await ref.read(lessonRepositoryProvider).packs();
    if (packs case Ok(:final value)) {
      for (final p in value) {
        final i = p.path.indexOf(id);
        if (i >= 0) return (i + 1, p.path.length);
      }
    }
    return (null, null);
  }
}

final AsyncNotifierProviderFamily<LessonEndViewModel, LessonEndUiState, String>
lessonEndViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<LessonEndViewModel, LessonEndUiState, String>(
      LessonEndViewModel.new,
    );
