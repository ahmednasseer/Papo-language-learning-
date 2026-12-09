import 'package:papo/data/content/content_codec.dart' show ContentCodec;
import 'package:papo/domain/models/assessment.dart';
import 'package:papo/domain/models/audio_id.dart';

/// Reads `assessment_*.json`. Strict like [ContentCodec]: a broken file is
/// rejected as a whole.
abstract final class AssessmentCodec {
  static AssessmentContent decode(Map<String, Object?> j) {
    final mock = _map(j['mock'], 'mock');
    return AssessmentContent(
      placement: [
        for (final raw in _list(j['placement'], 'placement'))
          () {
            final p = _map(raw, 'placement item');
            return PlacementItem(
              id: _str(p, 'id'),
              level: _str(p, 'level'),
              questionAr: _str(p, 'questionAr'),
              questionDe: p['questionDe'] as String?,
              options: _strings(p, 'options'),
              correct: _int(p, 'correct'),
              optionsDe: p['optionsDe'] == true,
            );
          }(),
      ],
      mock: MockExam(
        exam: _str(mock, 'exam'),
        titleDe: _str(mock, 'titleDe'),
        passPercent: _int(mock, 'passPercent'),
        examWords: [
          for (final w in _list(mock['examWords'], 'examWords'))
            ExamWord(
              de: _str(_map(w, 'word'), 'de'),
              ar: _str(_map(w, 'word'), 'ar'),
            ),
        ],
        parts: [
          for (final p in _list(mock['parts'], 'parts')) _part(_map(p, 'part')),
        ],
      ),
    );
  }

  static MockPart _part(Map<String, Object?> p) => MockPart(
    skill: ExamSkill.values.byName(_str(p, 'skill')),
    teil: _int(p, 'teil'),
    minutes: _int(p, 'minutes'),
    instructionsAr: _str(p, 'instructionsAr'),
    items: [for (final i in _list(p['items'], 'items')) _item(_map(i, 'item'))],
  );

  static MockItem _item(Map<String, Object?> i) {
    final id = _str(i, 'id');
    return switch (_str(i, 'type')) {
      'listenChoice' => ListenChoiceItem(
        id: id,
        audioDe: _str(i, 'audioDe'),
        audioId: AudioId.forGerman(_str(i, 'audioDe')),
        plays: _int(i, 'plays'),
        questionDe: _str(i, 'questionDe'),
        options: _strings(i, 'options'),
        correct: _int(i, 'correct'),
        whyAr: _str(i, 'whyAr'),
      ),
      'readChoice' => ReadChoiceItem(
        id: id,
        textDe: _str(i, 'textDe'),
        questionDe: _str(i, 'questionDe'),
        options: _strings(i, 'options'),
        correct: _int(i, 'correct'),
        whyAr: _str(i, 'whyAr'),
      ),
      'form' => FormItem(
        id: id,
        textDe: _str(i, 'textDe'),
        fields: [
          for (final f in _list(i['fields'], 'fields'))
            ExamFormField(
              labelDe: _str(_map(f, 'field'), 'labelDe'),
              accepted: _strings(_map(f, 'field'), 'accepted'),
            ),
        ],
      ),
      'speakChecklist' => SpeakChecklistItem(
        id: id,
        promptDe: _str(i, 'promptDe'),
        checklist: _strings(i, 'checklist'),
      ),
      final t => throw FormatException('unknown mock item type $t'),
    };
  }

  static Map<String, Object?> _map(Object? v, String w) =>
      v is Map<String, Object?>
      ? v
      : throw FormatException('$w is not an object');
  static List<Object?> _list(Object? v, String w) =>
      v is List<Object?> ? v : throw FormatException('$w is not a list');
  static String _str(Map<String, Object?> m, String k) =>
      m[k] is String ? m[k]! as String : throw FormatException('$k missing');
  static int _int(Map<String, Object?> m, String k) =>
      m[k] is int ? m[k]! as int : throw FormatException('$k missing');
  static List<String> _strings(Map<String, Object?> m, String k) => [
    for (final v in _list(m[k], k))
      if (v is String) v else throw FormatException('$k has a non-string'),
  ];
}
