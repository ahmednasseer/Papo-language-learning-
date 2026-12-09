import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/domain/engine/challenges.dart';
import 'package:papo/domain/models/content_pack.dart';

final class PracticeUiState {
  const new({
    required this.dueWords,
    required this.mistakes,
    required this.knownWords,
    required this.grammarCards,
    required this.grammarDue,
    required this.challenges,
    required this.pack,
  });

  final int dueWords;
  final int mistakes;
  final int knownWords;
  final int grammarCards;
  final int grammarDue;

  final List<Challenge> challenges;
  final ContentPack pack;
}

final class PracticeLoadError implements Exception {
  const new(this.failure);
  final AppFailure failure;
}

/// Tab 2 "تدريب": every way to review in one place (A-Map).
class PracticeViewModel extends AsyncNotifier<PracticeUiState> {
  @override
  Future<PracticeUiState> build() async {
    final packs = await ref.watch(lessonRepositoryProvider).packs();
    final progress = await ref.watch(progressRepositoryProvider).snapshot();
    final learner = ref.watch(learnerStoreProvider);
    final (pList, snap) = switch ((packs, progress)) {
      (Ok(value: final p), Ok(value: final s)) when p.isNotEmpty => (p, s),
      (Err(:final failure), _) ||
      (_, Err(:final failure)) => throw PracticeLoadError(failure),
      _ => throw const PracticeLoadError(ContentMissingFailure('pack')),
    };
    final words = [for (final p in pList) ...p.words];
    final cards = [for (final p in pList) ...p.grammarCards];
    final due = switch (await learner.dueCount()) {
      Ok(:final value) => value,
      Err() => 0,
    };
    final mistakes = switch (await learner.openMistakes()) {
      Ok(:final value) => value.length,
      Err() => 0,
    };
    final known = switch (await learner.dictionary(words)) {
      Ok(:final value) => value.length,
      Err() => 0,
    };
    final grammar = switch (await learner.cards(cards.map((c) => c.id))) {
      Ok(:final value) => value.values,
      Err() => const <CardProgress>[],
    };
    final pack = pList.first;
    return PracticeUiState(
      dueWords: due,
      mistakes: mistakes,
      knownWords: known,
      grammarCards: cards.length,
      grammarDue: grammar.where((g) => g.status == CardStatus.due).length,
      challenges: DailyChallenges.forToday(snap.today),
      pack: pack,
    );
  }
}

final practiceViewModelProvider =
    AsyncNotifierProvider<PracticeViewModel, PracticeUiState>(
      PracticeViewModel.new,
    );
