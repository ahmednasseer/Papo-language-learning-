import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/lesson/widgets/fixed_peek.dart';
import 'package:papo/ui/lesson_end/lesson_end_screen.dart';
import 'package:papo/ui/lesson_end/lesson_end_view_model.dart';

import '../../testing/fakes.dart';
import '../../testing/pump_app.dart';

Finder _de(String w) => find.text(w, findRichText: true);
Future<void> _label(WidgetTester t, String s) =>
    tapVisible(t, find.bySemanticsLabel(s));

ProviderContainer _container(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(MaterialApp)));

/// Pick image, then the match: the shortest lesson-1 walk.
const _short = ['a1-u1-l1-e1', 'a1-u1-l1-e5'];

Future<void> _pickImage(WidgetTester t, String first) async {
  await _label(t, first);
  await _label(t, 'تحقّق');
}

Future<void> _match(WidgetTester t) async {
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
}

/// Taps once to the next series screen and lets its motion finish.
Future<void> _next(WidgetTester t) async {
  expect(t.takeException(), isNull, reason: 'before leaving the screen');
  await t.tap(find.text('المس في أي حتة علشان تكمّل'));
  await t.pumpAndSettle();
}

/// «سلسلة احتفال نهاية الدرس», «احتفال قصير», «احتفالات قليلة», «بعد الغلط
/// نسأل تاني», «اسمع ووصّل»: the daily lesson's end and its new pieces, in
/// Arabic RTL at text scale 2 («اختبار RTL بتكبير 2»).
void main() {
  testWidgets('the end series: done, title, numbers, can-now, streak, then '
      'the summary with one way on', (t) async {
    final clock = FakeClock(DateTime(2026, 12, 9, 18));
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l1',
      lessons: OnlyItemsLessons('a1-u1-l1', _short),
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    await _pickImage(t, 'قهوة');
    await _label(t, 'متابعة');
    clock.current = clock.current.add(const Duration(minutes: 2, seconds: 20));
    await _match(t);

    // 1 · Papo's entrance, on the brand colour.
    expect(find.byType(LessonEndScreen), findsOneWidget);
    expect(find.text('خلصت الدرس!'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('شاشة 1 من 5')), findsOneWidget);
    expect(find.textContaining('الدرس 1 من'), findsOneWidget);
    await expectAccessible(t);

    // 2 · Earned title: a clean lesson.
    await _next(t);
    expect(find.text('لقبك النهارده'), findsOneWidget);
    expect(find.text('من غير ولا غلطة'), findsOneWidget);

    // 3 · Three cards that counted up to the real numbers.
    await _next(t);
    expect(find.text('أرقامك'), findsOneWidget);
    expect(find.text('2:20'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);
    await expectAccessible(t);

    // 4 · «بقيت تقدر» with the German and the way to A1.
    await _next(t);
    expect(find.text('بقيت تقدر'), findsOneWidget);
    expect(_de('Ich kann jetzt einen Kaffee bestellen.'), findsOneWidget);
    expect(find.text('طريقك لـ A1'), findsOneWidget);

    // 5 · The streak, first lesson of the day.
    await _next(t);
    expect(find.text('أول يوم في سلسلتك!'), findsOneWidget);
    await expectAccessible(t);

    // The summary: «الجاي؟», no league card for a learner who never joined
    // («الدوري اختياري»), and one button to the map.
    await _next(t);
    expect(find.text('الجاي؟'), findsOneWidget);
    expect(find.textContaining('في المركز'), findsNothing);
    expect(find.text('على الخريطة'), findsOneWidget);
    expect(t.takeException(), isNull);
    await expectAccessible(t);
  });

  testWidgets('«تخطّي» goes straight to the summary', (t) async {
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l1',
      lessons: OnlyItemsLessons('a1-u1-l1', _short),
    );
    await _pickImage(t, 'قهوة');
    await _label(t, 'متابعة');
    await _match(t);
    await t.tap(find.text('تخطّي'));
    await t.pumpAndSettle();
    expect(find.text('الجاي؟'), findsOneWidget);
    expect(find.text('أرقامك'), findsNothing);
  });

  testWidgets('a joined league shows the place on the summary, a rise only '
      '(«دوري آمن»)', (t) async {
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l1',
      lessons: OnlyItemsLessons('a1-u1-l1', _short),
      overrides: [leagueServiceProvider.overrideWithValue(FakeLeagueService())],
    );
    await _container(t)
        .read(settingsControllerProvider.notifier)
        .change((s) => s.copyWith(leagueOn: true));
    await _pickImage(t, 'قهوة');
    await _label(t, 'متابعة');
    await _match(t);
    await t.tap(find.text('تخطّي'));
    await t.pumpAndSettle();
    expect(find.text('إنت في المركز 4 في دوري الفضة'), findsOneWidget);
    expect(find.text('صعود بس، ومفيش نزول'), findsOneWidget);
  });

  testWidgets('«احتفالات قليلة»: one still screen with every fact', (t) async {
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l1',
      lessons: OnlyItemsLessons('a1-u1-l1', _short),
    );
    await _container(t)
        .read(settingsControllerProvider.notifier)
        .change((s) => s.copyWith(fewerCelebrations: true));
    await _pickImage(t, 'قهوة');
    await _label(t, 'متابعة');
    await _match(t);
    expect(find.text('تخطّي'), findsNothing, reason: 'no series');
    expect(find.text('من غير ولا غلطة'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget, reason: 'no count, final value');
    expect(find.text('بقيت تقدر'), findsOneWidget);
    expect(find.text('على الخريطة'), findsOneWidget);
    await expectAccessible(t);
  });

  testWidgets('a missed question comes back with «خطأ سابق»; fixing it '
      'brings Papo up and earns «صلّحت غلطة»', (t) async {
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l1',
      lessons: OnlyItemsLessons('a1-u1-l1', _short),
    );
    // Wrong twice: hint, then the answer; the question goes to the end.
    await _pickImage(t, 'عيش');
    await _label(t, 'جرّب تاني');
    await _pickImage(t, 'عيش');
    expect(find.text('خطأ سابق'), findsNothing);
    await _label(t, 'متابعة');
    await _match(t);

    // Second pass, marked, then fixed.
    expect(find.text('خطأ سابق'), findsOneWidget);
    await expectAccessible(t);
    await _label(t, 'قهوة');
    await _label(t, 'تحقّق');
    await t.pump();
    expect(find.byType(FixedPeek), findsOneWidget);
    expect(find.bySemanticsLabel('صلّحتها!'), findsOneWidget);
    await t.pumpAndSettle();
    await _label(t, 'متابعة');

    await _next(t);
    expect(find.text('صلّحت غلطة'), findsOneWidget);
    await _next(t);
    expect(find.text('0%'), findsOneWidget, reason: 'right only on retry');
  });

  testWidgets('«اسمع ووصّل»: German tiles are sound until matched, then '
      'written («المسموع يظهر مكتوب»)', (t) async {
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l3',
      lessons: OnlyItemsLessons('a1-u1-l3', ['a1-u1-l3-e6']),
    );
    expect(find.text('اسمع ووصّل كل صوت بمعناه'), findsOneWidget);
    expect(_de('eins'), findsNothing, reason: 'sound only');
    await expectAccessible(t);

    final ones = find.bySemanticsLabel(RegExp(r'^اسمع الكلمة \d$'));
    expect(ones, findsNWidgets(5));
    // Find the sound tile for "eins" by trying each against «1».
    var matched = false;
    for (var i = 1; i <= 5 && !matched; i++) {
      await tapVisible(t, find.text('1'));
      await tapVisible(t, find.bySemanticsLabel('اسمع الكلمة $i'));
      await t.pump(const Duration(milliseconds: 700));
      matched = _de('eins').evaluate().isNotEmpty;
    }
    expect(matched, isTrue);
    expect(
      find.bySemanticsLabel(RegExp(r'^اسمع الكلمة \d$')),
      findsNWidgets(4),
    );
  });

  testWidgets('Papo stands over the sign-in buttons', (t) async {
    await pumpPapo(
      t,
      location: '/sign-in',
      signedIn: false,
      overrides: [authServiceProvider.overrideWithValue(SignedOutAuth())],
    );
    final line = find.text('احفظ تقدمك وكمّل من أي موبايل.');
    final google = find.bySemanticsLabel(RegExp('Google'));
    expect(line, findsOneWidget);
    expect(google, findsOneWidget);
    expect(
      t.getTopLeft(line).dy,
      lessThan(t.getTopLeft(google).dy),
      reason: 'Papo and his line sit above the buttons',
    );
    await expectAccessible(t);
  });

  test('the earned title is only what really happened', () {
    LessonResult r({
      int graded = 3,
      int firstTry = 3,
      int spoken = 0,
      int fixed = 0,
    }) => LessonResult(
      lessonId: 'x',
      xp: 15,
      perfect: true,
      newWords: 0,
      streakDays: 1,
      graded: graded,
      firstTry: firstTry,
      spoken: spoken,
      fixed: fixed,
    );
    expect(EndTitle.from(r(spoken: 3))?.kind, EndTitleKind.speaking);
    expect(EndTitle.from(r())?.kind, EndTitleKind.noMistakes);
    expect(
      EndTitle.from(r(firstTry: 2, fixed: 1))?.kind,
      EndTitleKind.fixed,
      reason: 'right after a hint is a fix, not «من غير غلط»',
    );
    expect(EndTitle.from(r(firstTry: 2)), isNull);
  });
}
