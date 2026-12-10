import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/lesson/lesson_view_model.dart';

final class LessonEndUiState {
  const new({
    required this.lesson,
    required this.result,
    required this.askReminder,
    required this.askSaveProgress,
    required this.fewerCelebrations,
    this.lightFlame = false,
  });

  /// The first lesson of the day: the learner lights the streak flame
  /// («ولّع الشعلة»). Not while the streak is paused («حماية السلسلة»).
  final bool lightFlame;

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
    final today = switch (await progress.snapshot()) {
      Ok(:final value) => value.todayLessonIds,
      Err() => const <String>[],
    };
    return switch (result) {
      Ok(:final value) => LessonEndUiState(
        lesson: lesson,
        result: value,
        askReminder: settings.reminderMinutes == null,
        askSaveProgress: auth.available && auth.currentUser == null,
        fewerCelebrations: settings.fewerCelebrations,
        lightFlame: !isReview && !settings.streakPaused && today.length == 1,
      ),
      Err(:final failure) => throw LessonEndLoadError(failure),
    };
  }
}

final AsyncNotifierProviderFamily<LessonEndViewModel, LessonEndUiState, String>
lessonEndViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<LessonEndViewModel, LessonEndUiState, String>(
      LessonEndViewModel.new,
    );
