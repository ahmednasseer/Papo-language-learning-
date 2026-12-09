import 'package:papo/domain/models/audio_id.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/domain/models/exercise.dart';

/// A word due for review, with how sure we are the learner remembers it.
final class DueWord {
  const new({required this.word, required this.recall});
  final VocabWord word;

  /// Predicted recall now (FSRS R). Lower = more urgent.
  final double recall;
}

/// Builds review exercises straight from vocabulary cards, so every learned
/// word can be reviewed without hand-written items.
///
/// Mix per session («خلطة الجلسة اليومية» 🔵): 30–40% due review, 40–50% new,
/// 10–20% mixed.
/// Each word is asked at most 3 times in one session («شكل درس الكلمات»).
/// Gender is its
/// own skill for nouns («جنس الكلمة مهارة»). Distractors come from the same
/// pack, so they
/// are words the learner has seen, not random noise («الاختيارات الغلط من أخطاء
/// العرب»).
class ReviewBuilder {
  const new();

  static const int maxItems = 12;

  Lesson build({
    required String sessionId,
    required List<DueWord> due,
    required List<VocabWord> pool,
  }) {
    final urgent = [...due]..sort((a, b) => a.recall.compareTo(b.recall));
    final words = urgent.take(maxItems ~/ 2).map((d) => d.word).toList();
    final items = <LessonItem>[];
    for (final (i, w) in words.indexed) {
      items.add(_meaning(sessionId, i, w, pool));
      if (w.article != null) {
        items.add(_gender(sessionId, i, w));
      } else {
        items.add(_produce(sessionId, i, w));
      }
      if (items.length >= maxItems) break;
    }
    return Lesson(
      id: sessionId,
      kind: LessonKind.vocabulary,
      titleAr: 'مراجعة كلماتك',
      titleDe: 'Wiederholung',
      minutes: (items.length / 2).ceil(),
      canDoAr: 'ثبّت ${words.length} كلمات قبل ما تبهت.',
      canDoDe: words.map((w) => w.display).take(3).join(' · '),
      tomorrowAr: 'الكلمات دي هترجعلك لما ييجي ميعادها.',
      newWords: const [],
      items: items,
    );
  }

  ChoiceExercise _meaning(
    String sid,
    int i,
    VocabWord w,
    List<VocabWord> pool,
  ) {
    final others = [
      for (final p in pool)
        if (p.id != w.id && p.ar != w.ar && p.partOfSpeech == w.partOfSpeech) p,
      for (final p in pool)
        if (p.id != w.id && p.ar != w.ar && p.partOfSpeech != w.partOfSpeech) p,
    ].take(2).map((p) => p.ar).toList();
    // Stable position for the right answer: varies by item, not random.
    final at = i % (others.length + 1);
    final options = [...others]..insert(at, w.ar);
    return ChoiceExercise(
      id: '$sid-m$i',
      kcIds: [w.id],
      labelAr: 'فهم',
      rung: LadderRung.recognise,
      questionAr: 'معناها إيه؟',
      questionDe: w.display,
      options: options,
      correctIndex: at,
      feedback: ExerciseFeedback(
        hint: 'افتكر الجملة: ${w.example}',
        answer: '${w.display} = ${w.ar}',
        reason: '${w.display} معناها ${w.ar}.',
        nextTime: 'قول الكلمة بصوت عالي مع معناها.',
      ),
    );
  }

  ChoiceExercise _gender(String sid, int i, VocabWord w) {
    const articles = ['der', 'die', 'das'];
    return ChoiceExercise(
      id: '$sid-g$i',
      kcIds: [w.id],
      labelAr: 'الجنس',
      questionAr: 'أداة الكلمة دي إيه؟',
      questionDe: w.de,
      options: articles,
      correctIndex: articles.indexOf(w.article!),
      optionsAreGerman: true,
      feedback: ExerciseFeedback(
        hint: 'جنس الكلمة في الألماني مش زي العربي دايماً.',
        answer: w.display,
        reason: '${w.de} أداتها ${w.article}.',
        nextTime: 'احفظ الكلمة دايماً مع أداتها: ${w.display}.',
      ),
    );
  }

  TypeAnswerExercise _produce(String sid, int i, VocabWord w) =>
      TypeAnswerExercise(
        id: '$sid-p$i',
        kcIds: [w.id],
        labelAr: 'اكتب',
        rung: LadderRung.produce,
        questionAr: 'اكتب بالألماني: «${w.ar}»',
        accepted: [w.de, w.display],
        feedback: ExerciseFeedback(
          hint: 'أول حرف: ${w.de.substring(0, 1)}',
          answer: w.display,
          reason: '${w.ar} = ${w.display}.',
          nextTime: 'اكتبها مرة من دماغك قبل ما تبص.',
        ),
      );

  /// "استماع بس": quick ear training on words the learner already met.
  /// Each item plays the word and asks to type it («الكتابة أقوى من الاختيار»,
  /// «المسموع يظهر مكتوب»).
  Lesson buildListening({
    required String sessionId,
    required List<VocabWord> known,
  }) {
    final words = known.take(8).toList();
    return Lesson(
      id: sessionId,
      kind: LessonKind.vocabulary,
      titleAr: 'استماع بس',
      titleDe: 'Hören',
      minutes: (words.length / 2).ceil(),
      canDoAr: 'ودنك بقت تلقط ${words.length} كلمات من غير ما تشوفها.',
      canDoDe: words.map((w) => w.display).take(3).join(' · '),
      tomorrowAr: 'الكلمات دي هترجعلك لما ييجي ميعادها.',
      newWords: const [],
      items: [
        for (final (i, w) in words.indexed)
          ListenTypeExercise(
            id: '$sessionId-l$i',
            kcIds: [w.id],
            audioId: AudioId.forGerman(w.display),
            expected: w.display,
            meaningAr: w.ar,
            feedback: ExerciseFeedback(
              hint: 'معناها «${w.ar}». اسمعها تاني بالبطيء.',
              answer: '${w.display} = ${w.ar}',
              reason: 'اسمعها واكتبها حرف حرف.',
              nextTime: 'دوس «بطيء» قبل ما تكتب.',
            ),
          ),
      ],
    );
  }
}
