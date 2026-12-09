import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/domain/engine/badges.dart';
import 'package:papo/domain/models/content_pack.dart';

/// An in-app notice (C-Notification): useful, calm, never guilt («إشعار فيه
/// قيمة»,
/// «إشعارات من غير ذنب»).
enum NoticeKind { chestReady, wordsFading, wordOfDay, grammarDue }

final class InAppNotice {
  const new({required this.kind, this.count = 0, this.de = '', this.ar = ''});
  final NoticeKind kind;
  final int count;
  final String de;
  final String ar;
}

final class SocialUiState {
  const new({required this.badges, required this.notices});
  final List<BadgeState> badges;
  final List<InAppNotice> notices;
}

T _or<T>(Result<T> r, T fallback) => switch (r) {
  Ok(:final value) => value,
  Err() => fallback,
};

class SocialViewModel extends AsyncNotifier<SocialUiState> {
  @override
  Future<SocialUiState> build() async {
    final packs = _or(
      await ref.watch(lessonRepositoryProvider).packs(),
      const <ContentPack>[],
    );
    final done = switch (await ref
        .watch(progressRepositoryProvider)
        .snapshot()) {
      Ok(:final value) => value.completedLessonIds,
      Err() => const <String>{},
    };
    final best = switch (await ref.watch(economyRepositoryProvider).streak()) {
      Ok(:final value) => value.best,
      Err() => 0,
    };
    final recordings = switch (await ref
        .watch(recordingsRepositoryProvider)
        .all()) {
      Ok(:final value) => value.length,
      Err() => 0,
    };
    final learner = ref.watch(learnerStoreProvider);
    final words = [for (final p in packs) ...p.words];
    final cards = [for (final p in packs) ...p.grammarCards];
    final known = _or(
      await learner.dictionary(words),
      const <(VocabWord, CardProgress)>[],
    );
    final grammar = _or(
      await learner.cards(cards.map((c) => c.id)),
      const <String, CardProgress>{},
    ).values;
    final due = _or(await learner.dueCount(), 0);
    final unitsDone = packs.where((p) => p.path.every(done.contains)).length;
    final facts = BadgeFacts(
      lessons: done.length,
      words: known.length,
      recordings: recordings,
      bestStreak: best,
      unitsDone: unitsDone,
      grammarMastered: grammar
          .where((g) => g.status == CardStatus.mastered)
          .length,
    );
    final day = ref.read(clockProvider).now().day;
    final wordOfDay = known.isEmpty ? null : known[day % known.length].$1;
    return SocialUiState(
      badges: Badges.evaluate(facts),
      notices: [
        if (unitsDone > 0) const InAppNotice(kind: NoticeKind.chestReady),
        if (due > 0) InAppNotice(kind: NoticeKind.wordsFading, count: due),
        if (grammar.any((g) => g.status == CardStatus.due))
          const InAppNotice(kind: NoticeKind.grammarDue),
        if (wordOfDay != null)
          InAppNotice(
            kind: NoticeKind.wordOfDay,
            de: wordOfDay.display,
            ar: wordOfDay.ar,
          ),
      ],
    );
  }
}

final socialViewModelProvider =
    AsyncNotifierProvider<SocialViewModel, SocialUiState>(SocialViewModel.new);
