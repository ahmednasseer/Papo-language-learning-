// Photographs Papo inside its flows for the screens reference (not a check):
// flutter test test/_scratch/journeys_test.dart --update-goldens
// Output: test/_scratch/journeys/<flow>_<nn>_<step>.png
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/ui/core/settings_controller.dart';

import '../../testing/fakes.dart';
import '../../testing/pump_app.dart';
import '../ui/live_browse_test.dart' show classesForLook;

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

/// A shot with its own name, outside the running count.
Future<void> _shotAs(WidgetTester t, String name, {int ms = 400}) async {
  await t.pump(Duration(milliseconds: ms));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('journeys/$name.png'),
  );
}

/// The next lesson-end screen, its motion finished.
Future<void> _nextEnd(WidgetTester t) async {
  await t.tap(find.text('المس في أي حتة علشان تكمّل'));
  await t.pumpAndSettle();
}

Finder _de(String w) => find.text(w, findRichText: true);
Future<void> _label(WidgetTester t, String s) =>
    tapVisible(t, find.bySemanticsLabel(s));
Future<void> _text(WidgetTester t, String s) => tapVisible(t, find.text(s));

void main() {
  setUp(() => _n = 0);

  testWidgets('lesson', (t) async {
    await _fonts();
    final clock = FakeClock(DateTime(2026, 12, 9, 18));
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l1',
      textScale: 1,
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    await _phone(t);
    await _shot(t, 'lesson', 'teach');
    await _label(t, 'فهمت، كمّل');
    await _shot(t, 'lesson', 'pick_image');
    await _label(t, 'عيش');
    await _label(t, 'تحقّق');
    await _shot(t, 'lesson', 'wrong_hint');
    await _label(t, 'جرّب تاني');
    await _label(t, 'قهوة');
    await _label(t, 'تحقّق');
    await _shot(t, 'lesson', 'correct');
    await _label(t, 'متابعة');
    await _shot(t, 'lesson', 'word_bank');
    for (final w in ['Ich', 'möchte', 'einen', 'Kaffee', 'bitte']) {
      await tapVisible(t, _de(w).last);
    }
    await _shot(t, 'lesson', 'word_bank_filled');
    await _label(t, 'تحقّق');
    await _shot(t, 'lesson', 'word_bank_correct');
    await _label(t, 'متابعة');
    await _shot(t, 'lesson', 'listen_type');
    await t.enterText(find.byType(TextField), 'guten morgen');
    await t.pumpAndSettle();
    await _label(t, 'تحقّق');
    await _label(t, 'متابعة');
    await _shot(t, 'lesson', 'speak_mic_ask');
    await _text(t, 'بعدين');
    await _shot(t, 'lesson', 'speak');
    await _label(t, 'قلتها');
    await _shot(t, 'lesson', 'speak_done');
    await _label(t, 'متابعة');
    await _shot(t, 'lesson', 'match');
    clock.current = clock.current.add(const Duration(minutes: 2, seconds: 20));
    for (final (ar, de) in const [
      ('أهلاً', 'Hallo'),
      ('شكراً', 'Danke'),
      ('مع السلامة', 'Tschüss'),
      ('من فضلك', 'Bitte'),
      ('أيوه', 'Ja'),
    ]) {
      await tapVisible(t, find.text(ar));
      await tapVisible(t, _de(de));
    }
    await t.pump(const Duration(milliseconds: 700));
    await _label(t, 'متابعة');
    await t.pumpAndSettle();
    await _shotAs(t, 'end_01_done');
    await _nextEnd(t);
    await _shotAs(t, 'end_02_title');
    await _nextEnd(t);
    await _shotAs(t, 'end_03_numbers');
    await _nextEnd(t);
    await _shotAs(t, 'end_04_can_now');
    await _nextEnd(t);
    await _shotAs(t, 'end_05_streak');
    await _nextEnd(t);
    await _shotAs(t, 'end_06_summary');
  });

  testWidgets('lesson_end_more', (t) async {
    await _fonts();
    // A joined league, the still «احتفالات قليلة» screen and a timed lesson.
    final clock = FakeClock(DateTime(2026, 12, 9, 18));
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l1',
      textScale: 1,
      lessons: OnlyItemsLessons('a1-u1-l1', ['a1-u1-l1-e1', 'a1-u1-l1-e5']),
      overrides: [
        clockProvider.overrideWithValue(clock),
        leagueServiceProvider.overrideWithValue(FakeLeagueService()),
      ],
    );
    await _phone(t);
    await ProviderScope.containerOf(t.element(find.byType(MaterialApp)))
        .read(settingsControllerProvider.notifier)
        .change((s) => s.copyWith(leagueOn: true));
    // Missed twice: the question comes back marked «خطأ سابق».
    for (var i = 0; i < 2; i++) {
      await _label(t, 'عيش');
      await _label(t, 'تحقّق');
      await _label(t, i == 0 ? 'جرّب تاني' : 'متابعة');
    }
    for (final (ar, de) in const [
      ('أهلاً', 'Hallo'),
      ('شكراً', 'Danke'),
      ('مع السلامة', 'Tschüss'),
      ('من فضلك', 'Bitte'),
      ('أيوه', 'Ja'),
    ]) {
      await tapVisible(t, find.text(ar));
      await tapVisible(t, _de(de));
    }
    await t.pump(const Duration(milliseconds: 700));
    await _label(t, 'متابعة');
    await _shotAs(t, 'lesson_13_retry_badge');
    clock.current = clock.current.add(const Duration(minutes: 3, seconds: 5));
    await _label(t, 'قهوة');
    // Tap without settling, to catch Papo while he is up.
    await t.tap(find.bySemanticsLabel('تحقّق'));
    await t.pump(const Duration(milliseconds: 300));
    await _shotAs(t, 'lesson_14_fixed_peek', ms: 300);
    await t.pumpAndSettle();
    await ProviderScope.containerOf(t.element(find.byType(MaterialApp)))
        .read(settingsControllerProvider.notifier)
        .change((s) => s.copyWith(fewerCelebrations: true));
    await _label(t, 'متابعة');
    await t.pumpAndSettle();
    await _shotAs(t, 'end_07_still_with_league');
  });

  testWidgets('listen_match', (t) async {
    await _fonts();
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l3',
      textScale: 1,
      lessons: OnlyItemsLessons('a1-u1-l3', ['a1-u1-l3-e6']),
    );
    await _phone(t);
    await _shotAs(t, 'lesson_15_listen_match');
    for (var i = 1; i <= 5; i++) {
      await tapVisible(t, find.text('2'));
      await tapVisible(t, find.bySemanticsLabel('اسمع الكلمة $i'));
      await t.pump(const Duration(milliseconds: 700));
      if (_de('zwei').evaluate().isNotEmpty) break;
    }
    await _shotAs(t, 'lesson_16_listen_match_one');
  });

  testWidgets('sign_in', (t) async {
    await _fonts();
    await pumpPapo(
      t,
      location: '/sign-in',
      textScale: 1,
      signedIn: false,
      overrides: [authServiceProvider.overrideWithValue(SignedOutAuth())],
    );
    await _phone(t);
    // Let the still Papo image decode before the shot.
    await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    await t.pumpAndSettle();
    await _shotAs(t, 'lesson_00_sign_in_papo');
  });

  testWidgets('welcome_back', (t) async {
    await _fonts();
    await pumpPapo(t, location: '/welcome-back', textScale: 1);
    await _phone(t);
    await _shot(t, 'return', 'hello');
    await _label(t, 'يلا بينا');
    await _shot(t, 'return', 'why');
    await _text(t, 'امتحان Goethe أو DTZ');
    await _text(t, 'شغل في ألمانيا');
    await _shot(t, 'return', 'why_picked');
    await _label(t, 'كمّل');
    await _shot(t, 'return', 'daily');
    await _label(t, 'ألتزم بـ 10 دقايق');
    await _shot(t, 'return', 'promise');
    await _label(t, 'ده وعدي');
    if (find.text('يلا نراجع').evaluate().isNotEmpty) {
      await _shot(t, 'return', 'review');
      await _text(t, 'بعدين');
    }
    await _shot(t, 'return', 'streak_goal');
    await _label(t, 'ألتزم بـ 7 أيام');
    await _shot(t, 'return', 'reminder');
    await _text(t, 'بعدين');
    await _shot(t, 'return', 'ready');
  });

  testWidgets('ai', (t) async {
    await _fonts();
    final ai = FakeAiService();
    await pumpPapo(
      t,
      location: '/ai',
      textScale: 1,
      overrides: [aiServiceProvider.overrideWithValue(ai)],
    );
    await _phone(t);
    await _shot(t, 'ai', 'call');
    await t.ensureVisible(find.bySemanticsLabel('اكتب بدل ما تتكلم'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('اكتب بدل ما تتكلم'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Ich habe in Montag gearbeitet');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    await _shot(t, 'ai', 'reply');
    await t.ensureVisible(find.text('ترجم'));
    await t.pumpAndSettle();
    await t.tap(find.text('ترجم'));
    await t.pumpAndSettle();
    await _shot(t, 'ai', 'translate');
    await t.ensureVisible(find.text('غلطة نراجعها'));
    await t.pumpAndSettle();
    await t.tap(find.text('غلطة نراجعها'));
    await t.pumpAndSettle();
    await _shot(t, 'ai', 'mistake');
  });

  testWidgets('live', (t) async {
    await _fonts();
    final live = FakeLiveService(list: classesForLook());
    await pumpPapo(
      t,
      location: '/live',
      textScale: 1,
      overrides: [liveServiceProvider.overrideWithValue(live)],
    );
    await _phone(t);
    await _shot(t, 'live', 'list');
    if (find.text('ادخل الحصة').evaluate().isNotEmpty) {
      await tapVisible(t, find.text('ادخل الحصة'));
      await t.pump(const Duration(seconds: 1));
      await _shot(t, 'live', 'room');
    }
  });
}
