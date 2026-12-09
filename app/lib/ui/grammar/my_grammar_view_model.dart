import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/domain/models/exercise.dart';

/// The three parts of a grammar point («كارت لكل قاعدة»).
enum GrammarPart { form, meaning, use }

final class GrammarCardView {
  const new({
    required this.card,
    required this.progress,
    required this.partsDone,
  });

  final GrammarCard card;
  final CardProgress progress;

  /// A part is done when every exercise of that rung in the lesson has a
  /// correct answer and none of them is due again.
  final Set<GrammarPart> partsDone;
}

/// Ladder rung → grammar part («كارت لكل قاعدة», «سلّم المهارة الجديدة»):
/// recognising trains meaning,
/// choosing and writing train form, producing trains use.
GrammarPart partOf(LadderRung r) => switch (r) {
  LadderRung.recognise => GrammarPart.meaning,
  LadderRung.choose || LadderRung.write => GrammarPart.form,
  LadderRung.produce => GrammarPart.use,
};

class MyGrammarViewModel extends AsyncNotifier<List<GrammarCardView>> {
  @override
  Future<List<GrammarCardView>> build() async {
    final packs = switch (await ref.watch(lessonRepositoryProvider).packs()) {
      Ok(:final value) => value,
      Err(:final failure) => throw MyGrammarError(failure),
    };
    final cards = [for (final p in packs) ...p.grammarCards];
    final lessons = {for (final p in packs) ...p.lessons};
    final featureIds = <String>{
      for (final c in cards)
        if (lessons[c.lessonId] case final l?)
          for (final e in l.exercises)
            if (e.kcIds.isEmpty) e.id else e.kcIds.first,
    };
    final learner = ref.watch(learnerRepositoryProvider);
    final states = switch (await learner.cards([
      ...cards.map((c) => c.id),
      ...featureIds,
    ])) {
      Ok(:final value) => value,
      Err(:final failure) => throw MyGrammarError(failure),
    };
    return [
      for (final c in cards)
        GrammarCardView(
          card: c,
          progress: states[c.id]!,
          partsDone: {
            if (lessons[c.lessonId] case final l?)
              for (final part in GrammarPart.values)
                if (_partDone(l, part, states)) part,
          },
        ),
    ];
  }

  static bool _partDone(
    Lesson l,
    GrammarPart part,
    Map<String, CardProgress> states,
  ) {
    final items = [
      for (final e in l.exercises)
        if (partOf(e.rung) == part) e,
    ];
    if (items.isEmpty) return false;
    return items.every((e) {
      final s = states[e.kcIds.isEmpty ? e.id : e.kcIds.first];
      return s != null &&
          s.status != CardStatus.locked &&
          s.status != CardStatus.due;
    });
  }
}

final class MyGrammarError implements Exception {
  const new(this.failure);
  final AppFailure failure;
}

final myGrammarViewModelProvider =
    AsyncNotifierProvider<MyGrammarViewModel, List<GrammarCardView>>(
      MyGrammarViewModel.new,
    );
