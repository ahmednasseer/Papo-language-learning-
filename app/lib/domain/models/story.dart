import 'package:papo/domain/models/audio_id.dart';

/// Stories are chapters of "رحلة Papo لفيينا", tied to path units («المواسم
/// والأحداث»,
/// «الأربع محاور بالتساوي»: listening and reading for meaning).
enum Speaker { narrator, lina, karim }

sealed class StoryStep {
  const new();
}

final class StoryLine extends StoryStep {
  const new({required this.who, required this.de, required this.ar});
  final Speaker who;
  final String de;
  final String ar;
  String get audioId => AudioId.forGerman(de);
}

/// A meaning check inside the story. Retry until right, no penalty.
final class StoryQuestion extends StoryStep {
  const new({
    required this.question,
    required this.options,
    required this.correct,
    required this.why,
  });
  final String question;
  final List<String> options;
  final int correct;
  final String why;
}

final class Story {
  const new({
    required this.id,
    required this.titleDe,
    required this.titleAr,
    required this.minutes,
    required this.unlockAfterPack,
    required this.canDoAr,
    required this.newWords,
    required this.steps,
    this.wordIds = const [],
  });

  /// Word cards this story introduces into memory («مخزن حالة المتعلم»).
  final List<String> wordIds;
  final String id;
  final String titleDe;
  final String titleAr;
  final int minutes;

  /// `null` = open from the start; else opens when that unit is done.
  final String? unlockAfterPack;
  final String canDoAr;
  final List<(String, String)> newWords;
  final List<StoryStep> steps;

  /// No steps yet: the chapter is announced but not written.
  bool get written => steps.isNotEmpty;
}

final class StorySeries {
  const new({
    required this.titleAr,
    required this.introAr,
    required this.seasonTitleAr,
    required this.seasonBodyAr,
    required this.stories,
  });

  factory fromJson(Map<String, Object?> j) {
    final season = (j['season']! as Map).cast<String, Object?>();
    return StorySeries(
      titleAr: j['seriesAr']! as String,
      introAr: j['seriesIntroAr']! as String,
      seasonTitleAr: season['titleAr']! as String,
      seasonBodyAr: season['bodyAr']! as String,
      stories: [
        for (final raw in j['stories']! as List<Object?>)
          () {
            final s = (raw! as Map).cast<String, Object?>();
            return Story(
              id: s['id']! as String,
              titleDe: s['titleDe']! as String,
              titleAr: s['titleAr']! as String,
              minutes: s['minutes']! as int,
              unlockAfterPack: s['unlockAfterPack'] as String?,
              canDoAr: s['canDoAr']! as String,
              newWords: [
                for (final w in s['newWords']! as List<Object?>)
                  (
                    (w! as List<Object?>)[0]! as String,
                    (w as List<Object?>)[1]! as String,
                  ),
              ],
              wordIds: [
                for (final w in s['wordIds'] as List<Object?>? ?? const [])
                  w! as String,
              ],
              steps: [
                for (final st in s['steps']! as List<Object?>)
                  () {
                    final m = (st! as Map).cast<String, Object?>();
                    if (m.containsKey('question')) {
                      return StoryQuestion(
                        question: m['question']! as String,
                        options: [
                          for (final o in m['options']! as List<Object?>)
                            o! as String,
                        ],
                        correct: m['correct']! as int,
                        why: m['why']! as String,
                      );
                    }
                    return StoryLine(
                      who: Speaker.values.byName(m['who']! as String),
                      de: m['de']! as String,
                      ar: m['ar']! as String,
                    );
                  }(),
              ],
            );
          }(),
      ],
    );
  }
  final String titleAr;
  final String introAr;
  final String seasonTitleAr;
  final String seasonBodyAr;
  final List<Story> stories;
}
