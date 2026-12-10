import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:papo/data/content/assessment_codec.dart';
import 'package:papo/data/content/content_codec.dart';
import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/models/audio_id.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/domain/models/story.dart';

import '../../testing/fakes.dart';

Map<String, Object?> _json(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as Map).cast<String, Object?>();

/// Content checks before anything ships («المحتوى المعتمد بس يوصل», «فحص تغطية
/// المنهج», «باقات المحتوى بـ hash»).
void main() {
  final pack = loadUnit1();

  test('unit 1 decodes and is a draft until an expert '
      'signs it («المحتوى المعتمد بس يوصل»)', () {
    expect(pack.packId, 'a1-u1');
    expect(pack.status, ContentStatus.draft);
    expect(pack.status.reachesLearners, isFalse);
  });

  test('every path lesson and the grammar lesson exist', () {
    for (final id in [...pack.path, pack.grammarLessonId!]) {
      expect(pack.lessons[id], isNotNull, reason: id);
    }
  });

  test('every new word of a lesson is a real word card', () {
    final ids = {for (final w in pack.words) w.id};
    for (final l in pack.lessons.values) {
      for (final w in l.newWords) {
        expect(ids, contains(w), reason: '${l.id} → $w');
      }
    }
  });

  test('nouns always carry an article («شكل درس '
      'الكلمات», «جنس الكلمة مهارة»)', () {
    for (final w in pack.words.where((w) => w.partOfSpeech == 'noun')) {
      expect(w.article, isIn(['der', 'die', 'das']), reason: w.id);
    }
  });

  test('every exercise has feedback for hint-first '
      'correction («تلميح قبل الإجابة»)', () {
    for (final l in pack.lessons.values) {
      for (final e in l.exercises) {
        // Practice items never mark wrong, so they carry no hint.
        if (Grader.isAlwaysPractice(e)) continue;
        expect(e.feedback.hint, isNotEmpty, reason: e.id);
        expect(e.feedback.reason, isNotEmpty, reason: e.id);
        expect(e.feedback.nextTime, isNotEmpty, reason: e.id);
      }
    }
  });

  test('ids are unique across the pack', () {
    final ids = [
      for (final l in pack.lessons.values)
        for (final i in l.items) i.id,
    ];
    expect(ids.toSet().length, ids.length);
  });

  test('a broken pack is rejected whole («باقات المحتوى بـ hash»)', () {
    final j = _json('../content/packs/a1_u1.json');
    ((j['lessons']! as List).first as Map)['items'] = [
      {'id': 'x', 'type': 'nonsense'},
    ];
    expect(() => ContentCodec.decode(j), throwsFormatException);
  });

  test('audio ids are stable and readable', () {
    expect(
      AudioId.forGerman('Ich möchte einen Kaffee, bitte.'),
      'de_ich_moechte_einen_kaffee_bitte',
    );
    expect(AudioId.forGerman('Tschüss', slow: true), 'de_tschuess__slow');
  });

  test('assessment and stories decode («امتحان تجريبي '
      'كامل», «المواسم والأحداث»)', () {
    final a = AssessmentCodec.decode(
      _json('../content/packs/assessment_a1.json'),
    );
    expect(a.placement.length, 6);
    expect(a.mock.parts.length, 4);
    final s = StorySeries.fromJson(_json('../content/packs/stories_a1.json'));
    expect(s.stories.first.written, isTrue);
    final words = {for (final w in pack.words) w.id};
    for (final id in s.stories.first.wordIds) {
      expect(words, contains(id));
    }
  });

  test('«اسمع ووصّل» is marked in content, plain matching is not', () {
    MatchPairsExercise match(String id) =>
        lessonById(id.substring(0, 8)).items.firstWhere((i) => i.id == id)
            as MatchPairsExercise;
    expect(match('a1-u1-l3-e6').audioOnly, isTrue);
    expect(match('a1-u1-l1-e5').audioOnly, isFalse);
  });
}
