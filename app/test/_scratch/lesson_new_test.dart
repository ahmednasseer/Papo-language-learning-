// Photographs the new lesson pieces for the screens reference (not a check):
// flutter test test/_scratch/lesson_new_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/lesson_repository.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/domain/models/exercise.dart';

import '../../testing/fakes.dart';
import '../../testing/pump_app.dart';

/// Lesson 2 cut down to the items being photographed.
class _Only implements LessonRepository {
  _Only(this.ids);
  final List<String> ids;
  final _real = PackLessonRepository(
    source: const FilePackSource(),
    showDrafts: true,
    logger: AppLogger(),
    decodeOffMainIsolate: false,
  );

  @override
  Future<Result<List<ContentPack>>> packs() => _real.packs();

  @override
  Future<Result<Lesson>> lesson(String lessonId) async {
    final r = await _real.lesson('a1-u1-l2');
    if (r case Ok(:final value)) {
      return Ok(
        Lesson(
          id: lessonId,
          kind: value.kind,
          titleAr: value.titleAr,
          titleDe: value.titleDe,
          minutes: value.minutes,
          canDoAr: value.canDoAr,
          canDoDe: value.canDoDe,
          tomorrowAr: value.tomorrowAr,
          newWords: value.newWords,
          items: [
            for (final id in ids) value.items.firstWhere((i) => i.id == id),
          ],
        ),
      );
    }
    return r;
  }
}

Future<void> _fonts() async {
  final l = FontLoader('Rubik');
  for (final f in ['Regular', 'Bold', 'ExtraBold']) {
    l.addFont(rootBundle.load('assets/fonts/Rubik-$f.ttf'));
  }
  await l.load();
  final ar = FontLoader('Roboto')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File(r'C:\Windows\Fonts\segoeui.ttf').readAsBytesSync(),
        ),
      ),
    );
  await ar.load();
}

Future<void> _shot(WidgetTester t, String name) async {
  await t.pump(const Duration(milliseconds: 500));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('journeys/$name.png'),
  );
}

void main() {
  testWidgets('fill the blank and say the words', (t) async {
    await _fonts();
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l2',
      textScale: 1,
      lessons: _Only(['a1-u1-l2-e7', 'a1-u1-l2-e8', 'a1-u1-l2-e1']),
    );
    t.view.devicePixelRatio = 1.5;
    t.view.physicalSize = const Size(390 * 1.5, 844 * 1.5);
    await t.pumpAndSettle();
    await _shot(t, 'new_01_fill_blank');
    await tapVisible(t, find.text('komme', findRichText: true).last);
    await _shot(t, 'new_02_fill_blank_picked');
    await tapVisible(t, find.bySemanticsLabel('تحقّق'));
    await _shot(t, 'new_03_fill_blank_correct');
    await tapVisible(t, find.bySemanticsLabel('متابعة'));
    await _shot(t, 'new_04_say_words');
    await tapVisible(t, find.bySemanticsLabel('قلتها'));
    await t.pump(const Duration(milliseconds: 250));
    await _shot(t, 'new_05_say_words_flip');
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(seconds: 1));
      await tapVisible(t, find.bySemanticsLabel('قلتها'));
    }
    await t.pump(const Duration(seconds: 2));
    await _shot(t, 'new_06_say_words_all');
    await tapVisible(t, find.bySemanticsLabel('متابعة'));
    await _shot(t, 'new_07_papo_says_choice');
  });
}
