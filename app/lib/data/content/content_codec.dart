import 'package:papo/domain/models/audio_id.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/domain/models/exercise.dart';

/// Reads a content pack from its JSON («المحتوى المعتمد بس يوصل»: content is
/// data).
///
/// Strict on purpose: an unknown item type or a missing field throws
/// [FormatException], so a broken pack is rejected as a whole («باقات المحتوى
/// بـ hash»)
/// instead of showing a half-empty lesson.
abstract final class ContentCodec {
  static const int supportedSchema = 1;

  static ContentPack decode(Map<String, Object?> json) {
    final r = _Reader(json, 'pack');
    final schema = r.integer('schema');
    if (schema > supportedSchema) {
      throw FormatException('pack schema $schema is newer than the app');
    }
    final next = r.objectOrNull('next');
    final lessons = [
      for (final l in r.list('lessons')) _lesson(_Reader(l, 'lesson')),
    ];
    final chest = r.object('chest');
    return ContentPack(
      packId: r.string('packId'),
      version: r.integer('version'),
      level: r.string('level'),
      unit: r.integer('unit'),
      titleAr: r.string('titleAr'),
      titleDe: r.string('titleDe'),
      status: _status(r.string('status')),
      path: r.strings('path'),
      grammarLessonId: r.stringOrNull('grammarLesson'),
      chest: ChestReward(
        gems: chest.integer('gems'),
        freezes: chest.integer('freezes'),
      ),
      next: next == null
          ? null
          : NextUnit(
              unit: next.integer('unit'),
              titleAr: next.string('titleAr'),
              titleDe: next.string('titleDe'),
            ),
      words: [
        for (final w in r.list('words'))
          () {
            final x = _Reader(w, 'word');
            return VocabWord(
              id: x.string('id'),
              de: x.string('de'),
              ar: x.string('ar'),
              partOfSpeech: x.string('pos'),
              lessonId: x.string('lesson'),
              example: x.string('example'),
              article: x.stringOrNull('article'),
              plural: x.stringOrNull('plural'),
            );
          }(),
      ],
      grammarCards: [
        for (final g in r.list('grammarCards'))
          () {
            final x = _Reader(g, 'grammarCard');
            return GrammarCard(
              id: x.string('id'),
              de: x.string('de'),
              ar: x.string('ar'),
              unit: x.integer('unit'),
              lessonId: x.stringOrNull('lesson'),
            );
          }(),
      ],
      lessons: {for (final l in lessons) l.id: l},
    );
  }

  static ContentStatus _status(String s) => switch (s) {
    'draft' => ContentStatus.draft,
    'auto_checked' => ContentStatus.autoChecked,
    'expert_approved' => ContentStatus.expertApproved,
    'live' => ContentStatus.live,
    'flagged' => ContentStatus.flagged,
    'retired' => ContentStatus.retired,
    _ => throw FormatException('unknown status $s'),
  };

  static Lesson _lesson(_Reader r) => Lesson(
    id: r.string('id'),
    kind: switch (r.string('kind')) {
      'grammar' => LessonKind.grammar,
      'vocabulary' => LessonKind.vocabulary,
      final k => throw FormatException('unknown lesson kind $k'),
    },
    titleAr: r.string('titleAr'),
    titleDe: r.string('titleDe'),
    minutes: r.integer('minutes'),
    canDoAr: r.string('canDoAr'),
    canDoDe: r.string('canDoDe'),
    tomorrowAr: r.string('tomorrowAr'),
    newWords: r.strings('newWords'),
    grammarCardId: r.stringOrNull('grammarCard'),
    items: [for (final i in r.list('items')) _item(_Reader(i, 'item'))],
  );

  static GermanLine _line(_Reader r) => GermanLine(
    de: r.string('de'),
    ar: r.string('ar'),
    audioId: AudioId.forGerman(r.string('de')),
    highlight: r.stringOrNull('highlight'),
  );

  static ExerciseFeedback _feedback(_Reader r) => ExerciseFeedback(
    hint: r.string('hint'),
    answer: r.string('answer'),
    reason: r.string('reason'),
    nextTime: r.string('nextTime'),
  );

  static LadderRung? _rung(_Reader r) => switch (r.stringOrNull('rung')) {
    null => null,
    'recognise' => LadderRung.recognise,
    'choose' => LadderRung.choose,
    'write' => LadderRung.write,
    'produce' => LadderRung.produce,
    final x => throw FormatException('unknown rung $x'),
  };

  static LessonItem _item(_Reader r) {
    final id = r.string('id');
    final type = r.string('type');
    final rung = _rung(r);
    switch (type) {
      case 'listenExamples':
        return ListenExamplesStep(
          id: id,
          titleAr: r.string('titleAr'),
          lines: [for (final l in r.list('lines')) _line(_Reader(l, 'line'))],
        );
      case 'ruleTable':
        return RuleTableStep(
          id: id,
          titleDe: r.string('titleDe'),
          titleAr: r.string('titleAr'),
          rows: [for (final l in r.list('rows')) _line(_Reader(l, 'row'))],
          noteAr: r.string('noteAr'),
        );
      case 'pickImage':
        final prompt = r.string('promptDe');
        return PickImageExercise(
          id: id,
          feedback: _feedback(r),
          kcIds: r.stringsOrEmpty('kc'),
          promptDe: prompt,
          audioId: AudioId.forGerman(prompt),
          correctOptionId: r.string('correct'),
          options: [
            for (final o in r.list('options'))
              () {
                final x = _Reader(o, 'option');
                return ImageOption(
                  id: x.string('id'),
                  labelAr: x.string('ar'),
                  asset: x.string('asset'),
                );
              }(),
          ],
        );
      case 'choice':
        return ChoiceExercise(
          id: id,
          feedback: _feedback(r),
          kcIds: r.stringsOrEmpty('kc'),
          labelAr: r.stringOrNull('labelAr'),
          rung: rung ?? LadderRung.choose,
          questionAr: r.string('questionAr'),
          questionDe: r.stringOrNull('questionDe'),
          options: r.strings('options'),
          correctIndex: r.integer('correct'),
          optionsAreGerman: r.boolean('optionsDe'),
        );
      case 'wordBank':
        return WordBankExercise(
          id: id,
          feedback: _feedback(r),
          kcIds: r.stringsOrEmpty('kc'),
          labelAr: r.stringOrNull('labelAr'),
          rung: rung ?? LadderRung.write,
          promptAr: r.string('promptAr'),
          bank: r.strings('bank'),
          correctOrder: r.strings('correct'),
          targetedReasons: [
            for (final t in r.listOrEmpty('targeted'))
              () {
                final x = _Reader(t, 'targeted');
                return TargetedReason(
                  ifContains: x.string('ifContains'),
                  ifMissing: x.string('ifMissing'),
                  reason: x.string('reason'),
                );
              }(),
          ],
        );
      case 'type':
        return TypeAnswerExercise(
          id: id,
          feedback: _feedback(r),
          kcIds: r.stringsOrEmpty('kc'),
          labelAr: r.stringOrNull('labelAr'),
          rung: rung ?? LadderRung.write,
          questionAr: r.string('questionAr'),
          questionDe: r.stringOrNull('questionDe'),
          accepted: r.strings('accepted'),
        );
      case 'listenType':
        final expected = r.string('expected');
        return ListenTypeExercise(
          id: id,
          feedback: _feedback(r),
          kcIds: r.stringsOrEmpty('kc'),
          audioId: AudioId.forGerman(expected),
          expected: expected,
          meaningAr: r.string('meaningAr'),
        );
      case 'speak':
        final prompt = r.string('promptDe');
        final target = r.string('targetDe');
        return SpeakExercise(
          id: id,
          feedback: _feedback(r),
          kcIds: r.stringsOrEmpty('kc'),
          promptDe: prompt,
          promptAr: r.string('promptAr'),
          promptAudioId: AudioId.forGerman(prompt),
          targetDe: target,
          targetAudioId: AudioId.forGerman(target),
        );
      case 'sayWords':
        return SayWordsExercise(
          id: id,
          feedback: _feedback(r),
          kcIds: r.stringsOrEmpty('kc'),
          words: [
            for (final w in r.list('words'))
              () {
                final x = _Reader(w, 'word');
                final de = x.string('de');
                return SayWord(
                  ar: x.string('ar'),
                  de: de,
                  audioId: AudioId.forGerman(de),
                );
              }(),
          ],
        );
      case 'match':
        final pairs = [
          for (final p in r.list('pairs'))
            () {
              final x = _Reader(p, 'pair');
              final de = x.string('de');
              return MatchPair(
                ar: x.string('ar'),
                de: de,
                audioId: AudioId.forGerman(de),
              );
            }(),
        ];
        final order = r.integers('germanOrder');
        final sorted = [...order]..sort();
        if (sorted.length != pairs.length ||
            !List.generate(
              pairs.length,
              (i) => i,
            ).every((i) => sorted[i] == i)) {
          throw FormatException('germanOrder of $id is not a permutation');
        }
        return MatchPairsExercise(
          id: id,
          feedback: _feedback(r),
          kcIds: r.stringsOrEmpty('kc'),
          pairs: pairs,
          germanOrder: order,
          audioOnly: r.boolean('audioOnly'),
        );
      default:
        throw FormatException('unknown item type $type in $id');
    }
  }
}

/// Typed access to one JSON object, with the path in every error message.
final class _Reader {
  new(Object? raw, this.where)
    : _m = raw is Map<String, Object?>
          ? raw
          : throw FormatException('$where is not an object');

  final Map<String, Object?> _m;
  final String where;

  T _req<T>(String key) {
    final v = _m[key];
    if (v is T) return v;
    throw FormatException('$where.$key must be $T, got ${v.runtimeType}');
  }

  String string(String key) => _req<String>(key);
  String? stringOrNull(String key) =>
      _m[key] is String ? _m[key]! as String : null;
  int integer(String key) => _req<int>(key);
  bool boolean(String key) => _m[key] == true;
  List<Object?> list(String key) => _req<List<Object?>>(key);
  List<Object?> listOrEmpty(String key) =>
      _m[key] is List ? _m[key]! as List<Object?> : const [];
  List<String> strings(String key) => [
    for (final v in list(key))
      if (v is String)
        v
      else
        throw FormatException('$where.$key has a non-string'),
  ];
  List<String> stringsOrEmpty(String key) =>
      _m[key] is List ? strings(key) : const [];
  List<int> integers(String key) => [
    for (final v in list(key))
      if (v is int) v else throw FormatException('$where.$key has a non-int'),
  ];
  _Reader object(String key) => _Reader(_m[key], '$where.$key');
  _Reader? objectOrNull(String key) =>
      _m[key] == null ? null : _Reader(_m[key], '$where.$key');
}
