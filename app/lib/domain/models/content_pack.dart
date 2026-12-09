import 'package:papo/domain/models/exercise.dart';

/// Review state of content («المحتوى المعتمد بس يوصل»). Only approved or live
/// content reaches
/// learners in the prod flavor; dev and staging also show drafts so the team
/// can review them inside the app.
enum ContentStatus {
  draft,
  autoChecked,
  expertApproved,
  live,
  flagged,
  retired;

  bool get reachesLearners => this == expertApproved || this == live;
}

/// One vocabulary card («شكل درس الكلمات»: always with article and plural).
final class VocabWord {
  const new({
    required this.id,
    required this.de,
    required this.ar,
    required this.partOfSpeech,
    required this.lessonId,
    required this.example,
    this.article,
    this.plural,
  });

  final String id;
  final String de;
  final String ar;
  final String partOfSpeech;
  final String lessonId;
  final String example;
  final String? article;
  final String? plural;

  /// "der Kaffee" for nouns, the plain word otherwise.
  String get display => article == null ? de : '$article $de';
}

/// A grammar point as a reviewable card («كارت لكل قاعدة»).
final class GrammarCard {
  const new({
    required this.id,
    required this.de,
    required this.ar,
    required this.unit,
    required this.lessonId,
  });

  final String id;
  final String de;
  final String ar;
  final int unit;

  /// `null` while the lesson for this point is not written yet.
  final String? lessonId;
}

/// Fixed, shown-up-front chest reward («ممنوع العشوائية», «الصندوق محتواه
/// باين»): never random.
final class ChestReward {
  const new({required this.gems, required this.freezes});
  final int gems;
  final int freezes;
}

final class NextUnit {
  const new({required this.unit, required this.titleAr, required this.titleDe});
  final int unit;
  final String titleAr;
  final String titleDe;
}

/// A downloadable unit: lessons, words and grammar cards («باقات المحتوى بـ
/// hash»).
final class ContentPack {
  const new({
    required this.packId,
    required this.version,
    required this.level,
    required this.unit,
    required this.titleAr,
    required this.titleDe,
    required this.status,
    required this.path,
    required this.grammarLessonId,
    required this.chest,
    required this.next,
    required this.words,
    required this.grammarCards,
    required this.lessons,
  });

  final String packId;
  final int version;
  final String level;
  final int unit;
  final String titleAr;
  final String titleDe;
  final ContentStatus status;

  /// Vocabulary lessons on the home path, in order.
  final List<String> path;
  final String? grammarLessonId;
  final ChestReward chest;
  final NextUnit? next;
  final List<VocabWord> words;
  final List<GrammarCard> grammarCards;
  final Map<String, Lesson> lessons;
}
