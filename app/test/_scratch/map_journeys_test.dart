// Photographs the map, chest and flame journeys for the screens reference
// (not a check):
// flutter test test/_scratch/map_journeys_test.dart --update-goldens
// Output: test/_scratch/journeys/{map,chest,flame}_<nn>_<step>.png
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

import '../../testing/pump_app.dart';

class _Progress implements ProgressRepository {
  new({this.done = const {}, this.today = const []});

  final Set<String> done;
  final List<String> today;

  @override
  Future<Result<ProgressSnapshot>> snapshot() async => Ok(
    ProgressSnapshot(
      completedLessonIds: done,
      xp: 15 * done.length,
      streakDays: today.isEmpty ? 0 : 1,
      gems: 0,
      pendingSync: false,
      todayLessonIds: today,
    ),
  );

  LessonResult get _r => const LessonResult(
    lessonId: 'a1-u1-l1',
    xp: 15,
    perfect: false,
    newWords: 4,
    streakDays: 1,
  );

  @override
  Future<Result<LessonResult>> recordLessonFinished(LessonSession s) async =>
      Ok(_r);

  @override
  Future<Result<LessonResult>> lastResult(String lessonId) async => Ok(_r);

  @override
  Future<Result<LessonResult>> lastResultLike(String prefix) async => Ok(_r);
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

Future<void> _phone(WidgetTester t) async {
  t.view.devicePixelRatio = 1.5;
  t.view.physicalSize = const Size(390 * 1.5, 844 * 1.5);
  // Decode every scene still up front, so no shot catches one still loading.
  final ctx = t.element(find.byType(MaterialApp));
  await t.runAsync(() async {
    for (final s in PapoScene.values) {
      await precacheImage(AssetImage(s.still), ctx);
      await precacheImage(AssetImage(s.endStill), ctx);
    }
  });
  await t.pumpAndSettle();
}

int _n = 0;
Future<void> _shot(WidgetTester t, String flow, String step) async {
  await t.pump(const Duration(milliseconds: 400));
  _n++;
  final nn = _n.toString().padLeft(2, '0');
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('journeys/${flow}_${nn}_$step.png'),
  );
}

Future<void> _label(WidgetTester t, String s) =>
    tapVisible(t, find.bySemanticsLabel(s));

Future<void> _scroll(WidgetTester t, double dy) async {
  await t.drag(find.byType(Scrollable).first, Offset(0, -dy));
  await t.pumpAndSettle();
}

void main() {
  setUp(() => _n = 0);

  testWidgets('map', (t) async {
    await _fonts();
    await pumpPapo(
      t,
      textScale: 1,
      overrides: [
        progressRepositoryProvider.overrideWithValue(
          _Progress(done: {'a1-u1-l1'}, today: ['a1-u1-l1']),
        ),
      ],
    );
    await _phone(t);
    await _shot(t, 'map', 'path');
    await _label(t, 'درس 2، ابدأ');
    await _shot(t, 'map', 'lesson_card');
    await _scroll(t, 420);
    await _shot(t, 'map', 'chest_trophy');
    await _scroll(t, 600);
    await _shot(t, 'map', 'next_unit_header');
    await _label(t, 'ارجع للدرس الحالي');
    await _shot(t, 'map', 'jumped_back');
  });

  testWidgets('chest', (t) async {
    await _fonts();
    await pumpPapo(
      t,
      textScale: 1,
      overrides: [
        progressRepositoryProvider.overrideWithValue(
          _Progress(done: {'a1-u1-l1', 'a1-u1-l2'}),
        ),
      ],
    );
    await _phone(t);
    await revealIn(t, find.text('افتح الصندوق!'));
    await t.ensureVisible(find.text('افتح الصندوق!'));
    await t.pumpAndSettle();
    await _shot(t, 'chest', 'node_ready');
    await t.tap(find.text('افتح الصندوق!'));
    await t.pumpAndSettle();
    await _shot(t, 'chest', 'known_contents');
    await _label(t, 'افتح الصندوق');
    await _shot(t, 'chest', 'opening');
    await t.pump(const Duration(milliseconds: 1500));
    await t.pumpAndSettle();
    await _shot(t, 'chest', 'won');
    await _label(t, 'اجمعهم');
    await _shot(t, 'chest', 'map_claimed');
  });

  testWidgets('flame', (t) async {
    await _fonts();
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l1/done',
      textScale: 1,
      overrides: [
        progressRepositoryProvider.overrideWithValue(
          _Progress(done: {'a1-u1-l1'}, today: ['a1-u1-l1']),
        ),
      ],
    );
    await _phone(t);
    if (find.text('تخطّي').evaluate().isNotEmpty) {
      await t.tap(find.text('تخطّي'));
      await t.pumpAndSettle();
    }
    await _shot(t, 'flame', 'swipe');
    await t.fling(
      find.text('اسحب لفوق علشان تولّع الشعلة!'),
      const Offset(0, -300),
      1200,
    );
    await t.pump(const Duration(milliseconds: 1800));
    await t.pumpAndSettle();
    await _shot(t, 'flame', 'lit_count_week');
    await _label(t, 'كمّل');
    await _shot(t, 'flame', 'summary');
  });

  testWidgets('streak', (t) async {
    await _fonts();
    await pumpPapo(t, location: '/streak', textScale: 1);
    await _phone(t);
    await _shot(t, 'flame', 'streak_screen');
    await _scroll(t, 500);
    await _shot(t, 'flame', 'streak_screen_more');
  });
}
