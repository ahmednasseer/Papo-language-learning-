import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/assessment_repository.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/data/repositories/recordings_repository.dart';
import 'package:papo/data/repositories/settings_repository.dart';
import 'package:papo/data/services/auth_service.dart';
import 'package:papo/domain/models/content_pack.dart';

final class AccountUiState {
  const new({
    required this.user,
    required this.profile,
    required this.progress,
    required this.canDoAlone,
    required this.knownWords,
    required this.recordings,
    required this.assessment,
    required this.unit,
    required this.monthLessons,
  });

  final AuthUser? user;
  final LearnerProfile profile;
  final ProgressSnapshot progress;

  /// "أقدر لوحدي": can-do lines of finished lessons («تقدير CEFR بمدى»).
  final List<String> canDoAlone;
  final List<VocabWord> knownWords;
  final List<SavedRecording> recordings;

  /// `null` until the learner took «اعرف مستواك» or a mock exam: the
  /// ranges are measured, never guessed («المستوى من المحطات»).
  final AssessmentResult? assessment;
  final int unit;

  /// «ملخص الشهر والسنة»: this month's finished lessons, for the monthly
  /// summary.
  final int monthLessons;
}

final class AccountLoadError implements Exception {
  const new(this.failure);
  final AppFailure failure;
}

/// Tab 5 "حسابي" (P4).
class AccountViewModel extends AsyncNotifier<AccountUiState> {
  @override
  Future<AccountUiState> build() async {
    final packs = await ref.watch(lessonRepositoryProvider).packs();
    final progress = await ref.watch(progressRepositoryProvider).snapshot();
    final profile = await ref.watch(settingsRepositoryProvider).profile();
    final recordings = await ref.watch(recordingsRepositoryProvider).all();
    final assessment = await ref.watch(assessmentRepositoryProvider).latest();
    final (p, snap, prof) = switch ((packs, progress, profile)) {
      (Ok(value: final a), Ok(value: final b), Ok(value: final c)) => (a, b, c),
      (Err(:final failure), _, _) ||
      (_, Err(:final failure), _) ||
      (_, _, Err(:final failure)) => throw AccountLoadError(failure),
    };
    final words = [for (final pack in p) ...pack.words];
    final known = switch (await ref
        .watch(learnerStoreProvider)
        .dictionary(words)) {
      Ok(:final value) => [for (final (w, _) in value) w],
      Err() => const <VocabWord>[],
    };
    final lessons = {for (final pack in p) ...pack.lessons};
    return AccountUiState(
      user: ref.watch(authServiceProvider).currentUser,
      profile: prof,
      progress: snap,
      canDoAlone: [
        for (final id in snap.completedLessonIds)
          if (lessons[id] case final l?) l.canDoAr,
      ],
      knownWords: known,
      recordings: switch (recordings) {
        Ok(:final value) => value,
        Err() => const [],
      },
      assessment: switch (assessment) {
        Ok(:final value) => value,
        Err() => null,
      },
      unit: p.isEmpty ? 1 : p.first.unit,
      monthLessons: snap.completedLessonIds.where(lessons.containsKey).length,
    );
  }

  /// «Papo بيحفظ كلماتك وصوتك»: words and progress as a JSON file the learner
  /// can keep.
  Future<void> exportAll() async {
    final s = state.value;
    if (s == null) return;
    await ref.read(exportServiceProvider).shareJson('papo-export.json', {
      'app': 'Papo',
      'exportedAt': ref.read(clockProvider).now().toIso8601String(),
      'words': [
        for (final w in s.knownWords)
          {
            'de': w.display,
            'ar': w.ar,
            'plural': w.plural,
            'example': w.example,
          },
      ],
      'canDo': s.canDoAlone,
      'xp': s.progress.xp,
      'streakDays': s.progress.streakDays,
    });
  }
}

final accountViewModelProvider =
    AsyncNotifierProvider<AccountViewModel, AccountUiState>(
      AccountViewModel.new,
    );
