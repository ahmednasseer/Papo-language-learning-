import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/data/repositories/settings_repository.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/domain/models/content_pack.dart';

enum NodeStatus { done, current, locked, soon }

enum UnitStatus { done, current, locked }

final class HomeNode {
  const new({
    required this.number,
    required this.status,
    required this.lessonId,
    required this.titleAr,
    this.minutes = 0,
  });
  final int number;
  final NodeStatus status;
  final String? lessonId;
  final String titleAr;

  /// About how long the lesson takes, for the lesson card on the map.
  final int minutes;
}

/// One unit on the map («الخريطة»): its own colour, its lessons, the chest in
/// the middle and the trophy at the end. A unit that is not downloaded yet
/// ([packId] `null`) shows its title and waiting nodes, never a dead end
/// («مفيش مسار مقطوع»).
final class HomeUnit {
  const new({
    required this.number,
    required this.level,
    required this.titleAr,
    required this.titleDe,
    required this.status,
    required this.nodes,
    this.packId,
    this.chest,
  });

  final int number;
  final String level;
  final String titleAr;
  final String titleDe;
  final UnitStatus status;
  final List<HomeNode> nodes;
  final String? packId;

  /// Fixed and written before it opens («الصندوق محتواه باين»); `null` for a
  /// unit that is not downloaded.
  final ChestReward? chest;

  /// The chest stands after this many lessons: the middle of the unit.
  int get chestAt => (nodes.length / 2).ceil();

  /// The lessons before the chest are done: it opens by learning, never by
  /// buying («الجواهر من التعلم أو المتجر»).
  bool get chestReady =>
      packId != null &&
      nodes.take(chestAt).every((n) => n.status == NodeStatus.done);

  int get lessonsDone => nodes.where((n) => n.status == NodeStatus.done).length;

  bool get done => status == UnitStatus.done;
}

final class HomeUiState {
  const new({
    required this.pack,
    required this.progress,
    required this.nodes,
    required this.chestOpen,
    required this.grammarDone,
    required this.todayMinutes,
    required this.goalMinutes,
    required this.levelPercent,
    this.units = const [],
    this.welcomeBack = false,
  });

  /// The learner is back after [welcomeBackAfterDays]+ quiet days and has not
  /// studied yet today: Papo greets them with the «رجعت!» hug scene, never
  /// with blame («Papo عمره ما يحسّس بالذنب»).
  final bool welcomeBack;

  static const int welcomeBackAfterDays = 3;

  /// True after [welcomeBackAfterDays]+ days since the last lesson, before
  /// any study today. Never for a brand-new learner.
  static bool isWelcomeBack({
    required DateTime now,
    required DateTime? lastLessonAt,
    required int todayMinutes,
  }) =>
      todayMinutes == 0 &&
      lastLessonAt != null &&
      now.difference(lastLessonAt).inDays >= welcomeBackAfterDays;

  final ContentPack pack;
  final ProgressSnapshot progress;
  final List<HomeNode> nodes;

  /// Every unit on the map, in order, the current one included.
  final List<HomeUnit> units;

  /// All lessons of the unit are done: the fixed chest reward is ready.
  final bool chestOpen;
  final bool grammarDone;

  /// «بداية ونهاية حلوة»: "النهارده X من Y دقايق" — real minutes against the
  /// learner's
  /// own daily goal.
  final int todayMinutes;
  final int goalMinutes;

  /// «محطات قريبة باينة»: share of the A1 path done, honest even when tiny.
  final double levelPercent;

  int get lessonsDone => nodes.where((n) => n.status == NodeStatus.done).length;

  /// XP a new lesson gives, written on its card before it starts.
  int get lessonXp => XpPreview.lesson;
}

final class HomeLoadError implements Exception {
  const new(this.failure);
  final AppFailure failure;
}

/// A1 is about 24 units («وحدة لكل موقف من الحياة» 🔵) of 5 lessons each, for
/// the honest
/// "x% من طريقك لـ A1" line.
const int lessonsPerLevel = 24 * 5;

/// Home path. Reads repositories only; no widget touches them («طبقتين في
/// الكود»).
class HomeViewModel extends AsyncNotifier<HomeUiState> {
  @override
  Future<HomeUiState> build() async {
    final packs = await ref.watch(lessonRepositoryProvider).packs();
    final progress = await ref.watch(progressRepositoryProvider).snapshot();
    final profile = await ref.watch(settingsRepositoryProvider).profile();
    return switch ((packs, progress, profile)) {
      (Ok(value: final p), Ok(value: final snap), Ok(value: final prof)) =>
        p.isEmpty
            ? throw const HomeLoadError(ContentMissingFailure('a1-u1'))
            : buildState(p, snap, prof, now: ref.read(clockProvider).now()),
      (Err(:final failure), _, _) => throw HomeLoadError(failure),
      (_, Err(:final failure), _) => throw HomeLoadError(failure),
      (_, _, Err(:final failure)) => throw HomeLoadError(failure),
    };
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }

  /// The map: units before the current one are done, the current one carries
  /// [currentNodes], later downloaded units wait, and the next unit that is
  /// not downloaded yet closes the map with waiting nodes.
  static List<HomeUnit> units(
    List<ContentPack> packs,
    ContentPack current,
    List<HomeNode> currentNodes,
    ProgressSnapshot snap,
  ) {
    final at = packs.indexOf(current);
    final out = <HomeUnit>[];
    for (final (i, p) in packs.indexed) {
      final status = i < at
          ? UnitStatus.done
          : i == at
          ? (currentNodes.every((n) => n.status == NodeStatus.done)
                ? UnitStatus.done
                : UnitStatus.current)
          : UnitStatus.locked;
      out.add(
        HomeUnit(
          number: p.unit,
          level: p.level,
          titleAr: p.titleAr,
          titleDe: p.titleDe,
          status: status,
          packId: p.packId,
          chest: p.chest,
          nodes: i == at ? currentNodes : _nodesOf(p, snap, done: i < at),
        ),
      );
    }
    final next = packs.last.next;
    if (next != null && packs.every((p) => p.unit != next.unit)) {
      out.add(
        HomeUnit(
          number: next.unit,
          level: packs.last.level,
          titleAr: next.titleAr,
          titleDe: next.titleDe,
          status: UnitStatus.locked,
          nodes: [
            for (var n = 1; n <= soonNodes; n++)
              HomeNode(
                number: n,
                status: NodeStatus.soon,
                lessonId: null,
                titleAr: '',
              ),
          ],
        ),
      );
    }
    return out;
  }

  /// How many waiting nodes a not-downloaded unit shows.
  static const int soonNodes = 4;

  static List<HomeNode> _nodesOf(
    ContentPack p,
    ProgressSnapshot snap, {
    required bool done,
  }) => [
    for (final (i, id) in p.path.indexed)
      HomeNode(
        number: i + 1,
        status: p.lessons[id] == null
            ? NodeStatus.soon
            : done || snap.completedLessonIds.contains(id)
            ? NodeStatus.done
            : NodeStatus.locked,
        lessonId: p.lessons[id] == null ? null : id,
        titleAr: p.lessons[id]?.titleAr ?? '',
        minutes: p.lessons[id]?.minutes ?? 0,
      ),
  ];

  /// Finished lessons are done, the first unfinished lesson is current,
  /// the rest wait. Lessons not in the pack yet say "جاي قريب".
  static HomeUiState buildState(
    List<ContentPack> packs,
    ProgressSnapshot snap,
    LearnerProfile profile, {
    DateTime? now,
  }) {
    // The current unit is the first one not fully done.
    final pack = packs.firstWhere(
      (p) => !p.path.every(snap.completedLessonIds.contains),
      orElse: () => packs.last,
    );
    var currentGiven = false;
    final nodes = <HomeNode>[];
    for (final (i, id) in pack.path.indexed) {
      final lesson = pack.lessons[id];
      final NodeStatus status;
      if (lesson == null) {
        status = NodeStatus.soon;
      } else if (snap.completedLessonIds.contains(id)) {
        status = NodeStatus.done;
      } else if (!currentGiven) {
        status = NodeStatus.current;
        currentGiven = true;
      } else {
        status = NodeStatus.locked;
      }
      nodes.add(
        HomeNode(
          number: i + 1,
          status: status,
          lessonId: lesson == null ? null : id,
          titleAr: lesson?.titleAr ?? '',
          minutes: lesson?.minutes ?? 0,
        ),
      );
    }
    final minutesById = {
      for (final p in packs)
        for (final l in p.lessons.values) l.id: l.minutes,
    };
    final today = snap.todayLessonIds.fold<int>(
      0,
      (sum, id) => sum + (minutesById[id] ?? 0),
    );
    return HomeUiState(
      pack: pack,
      units: List.unmodifiable(units(packs, pack, nodes, snap)),
      progress: snap,
      nodes: List.unmodifiable(nodes),
      chestOpen: nodes.every((n) => n.status == NodeStatus.done),
      grammarDone:
          pack.grammarLessonId != null &&
          snap.completedLessonIds.contains(pack.grammarLessonId),
      todayMinutes: today,
      goalMinutes: profile.dailyMinutes,
      levelPercent:
          snap.completedLessonIds.where(minutesById.containsKey).length /
          lessonsPerLevel *
          100,
      welcomeBack:
          now != null &&
          HomeUiState.isWelcomeBack(
            now: now,
            lastLessonAt: snap.lastLessonAt,
            todayMinutes: today,
          ),
    );
  }
}

final homeViewModelProvider = AsyncNotifierProvider<HomeViewModel, HomeUiState>(
  HomeViewModel.new,
);
