import 'package:flutter/widgets.dart' show CustomScrollView;
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/ui/home/chest_screen.dart';
import 'package:papo/ui/lesson/lesson_screen.dart';
import 'package:papo/ui/shop/flame_moment.dart';

import '../../testing/pump_app.dart';

/// Progress with some lessons already done, for the map, chest and flame
/// journeys («مفيش مسار مقطوع»: each one end to end).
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

  LessonResult get _result => const LessonResult(
    lessonId: 'a1-u1-l1',
    xp: 15,
    perfect: false,
    newWords: 4,
    streakDays: 1,
  );

  @override
  Future<Result<LessonResult>> recordLessonFinished(
    LessonSession session,
  ) async => Ok(_result);

  @override
  Future<Result<LessonResult>> lastResult(String lessonId) async => Ok(_result);

  @override
  Future<Result<LessonResult>> lastResultLike(String prefix) async =>
      Ok(_result);
}

Future<void> _tapLabel(WidgetTester t, String label) =>
    tapVisible(t, find.bySemanticsLabel(label));

void main() {
  testWidgets('map: unit header, current lesson card with its XP, the next '
      'unit, and the jump back to the current lesson', (t) async {
    await pumpPapo(t, textScale: 1);
    expect(find.textContaining('الوحدة 1 · A1'), findsWidgets);
    // The current lesson opens its card first («محطات قريبة باينة»).
    await _tapLabel(t, 'درس 1، ابدأ');
    expect(find.textContaining('الدرس 1 من 4'), findsOneWidget);
    expect(find.bySemanticsLabel('ابدأ · +15 XP'), findsOneWidget);
    await expectAccessible(t);
    // The chest stands mid-unit with its reward written on it.
    await revealIn(t, find.textContaining('20 جوهرة'));
    expect(find.textContaining('20 جوهرة'), findsWidgets);
    // The trophy ends the unit; the next unit follows in its own colour.
    await _tapLabel(t, 'كأس الوحدة 1');
    expect(find.textContaining('خلّص كل دروسها'), findsOneWidget);
    await revealIn(t, find.textContaining('الوحدة 2 · A1'));
    expect(find.textContaining('الوحدة 2 · A1'), findsWidgets);
    await t.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('ارجع للدرس الحالي'), findsOneWidget);
    // Let the trophy's snack bar leave; it sits over the button.
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('ارجع للدرس الحالي'));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('ارجع للدرس الحالي'), findsNothing);
    // The card is still open; start from it.
    await _tapLabel(t, 'ابدأ · +15 XP');
    expect(find.byType(LessonScreen), findsOneWidget);
  });

  testWidgets('chest: locked says when it opens and what is inside, never '
      'random («الصندوق محتواه باين»)', (t) async {
    await pumpPapo(t, textScale: 1);
    await tapVisible(t, find.textContaining('20 جوهرة').first);
    expect(find.byType(ChestScreen), findsNothing);
    expect(find.textContaining('الصندوق بيتفتح'), findsOneWidget);
  });

  testWidgets('chest: after the lessons before it, it opens with known '
      'contents, then counts as claimed on the map', (t) async {
    await pumpPapo(
      t,
      textScale: 1,
      overrides: [
        progressRepositoryProvider.overrideWithValue(
          _Progress(done: {'a1-u1-l1', 'a1-u1-l2'}),
        ),
      ],
    );
    await tapVisible(t, find.text('افتح الصندوق!'));
    expect(find.byType(ChestScreen), findsOneWidget);
    expect(find.text('هتكسب:'), findsOneWidget);
    expect(find.bySemanticsLabel('20 جوهرة'), findsOneWidget);
    await expectAccessible(t);
    await _tapLabel(t, 'افتح الصندوق');
    await t.pump(const Duration(milliseconds: 1500));
    await t.pumpAndSettle();
    expect(find.text('كسبت!'), findsOneWidget);
    await _tapLabel(t, 'اجمعهم');
    expect(find.byType(ChestScreen), findsNothing);
    expect(find.text('صندوق الوحدة اتفتح'), findsWidgets);
  });

  testWidgets('flame: after the first lesson today, swipe up to light it, '
      'then the count and this week («ولّع الشعلة»)', (t) async {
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
    if (find.text('تخطّي').evaluate().isNotEmpty) {
      await t.tap(find.text('تخطّي'));
      await t.pumpAndSettle();
    }
    expect(find.byType(FlameMoment), findsOneWidget);
    expect(find.text('اسحب لفوق علشان تولّع الشعلة!'), findsOneWidget);
    await expectAccessible(t);
    await t.fling(find.byType(FlameMoment), const Offset(0, -300), 1200);
    await t.pump(const Duration(milliseconds: 1800));
    await t.pumpAndSettle();
    expect(find.text('يوم واحد في سلسلتك!'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('ذاكرت|لسه')), findsWidgets);
    await _tapLabel(t, 'كمّل');
    expect(find.byType(FlameMoment), findsNothing);
  });

  testWidgets('flame: not after a second lesson the same day', (t) async {
    await pumpPapo(
      t,
      location: '/lesson/a1-u1-l1/done',
      textScale: 1,
      overrides: [
        progressRepositoryProvider.overrideWithValue(
          _Progress(done: {'a1-u1-l1'}, today: ['a1-u1-l2', 'a1-u1-l1']),
        ),
      ],
    );
    if (find.text('تخطّي').evaluate().isNotEmpty) {
      await t.tap(find.text('تخطّي'));
      await t.pumpAndSettle();
    }
    expect(find.byType(FlameMoment), findsNothing);
  });

  testWidgets('streak screen: hero count, this week and the next goal', (
    t,
  ) async {
    await pumpPapo(t, location: '/streak');
    expect(find.text('الأسبوع ده'), findsOneWidget);
    await revealIn(t, find.text('هدف السلسلة'));
    expect(find.text('هدف السلسلة'), findsOneWidget);
    expect(find.text('0 من 7 يوم'), findsOneWidget);
    await expectAccessible(t);
  });
}
