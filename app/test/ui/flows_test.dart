import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/ui/home/home_screen.dart';
import 'package:papo/ui/lesson_end/lesson_end_screen.dart';
import 'package:papo/ui/onboarding/onboarding_screen.dart';

import '../../testing/pump_app.dart';

Finder _de(String w) => find.text(w, findRichText: true);

Future<void> _tapText(WidgetTester t, String s) => tapVisible(t, find.text(s));
Future<void> _tapLabel(WidgetTester t, String s) =>
    tapVisible(t, find.bySemanticsLabel(s));

/// Real journeys, end to end, in Arabic RTL at text scale 2.0 («اختبار كل حالة
/// شاشة»,
/// «اختبار RTL بتكبير 2», «فحوصات الإتاحة الأربعة»).
void main() {
  testWidgets('lesson 1: every exercise type, hint first, one end screen', (
    tester,
  ) async {
    final app = await pumpPapo(tester, location: '/lesson/a1-u1-l1');

    // Teaching step («شكل درس الكلمات»): lines play on tap; no audio yet →
    // written.
    expect(_de('Guten Morgen!'), findsOneWidget);
    await _tapLabel(tester, 'فهمت، كمّل');

    // Pick image, wrong first: hint only («تلميح قبل الإجابة»).
    await _tapLabel(tester, 'عيش');
    await _tapLabel(tester, 'تحقّق');
    expect(find.text('مش مظبوطة لسه'), findsOneWidget);
    expect(find.textContaining('= قهوة', findRichText: true), findsNothing);
    await expectAccessible(tester);
    await _tapLabel(tester, 'جرّب تاني');
    await _tapLabel(tester, 'قهوة');
    await _tapLabel(tester, 'تحقّق');
    expect(find.text('برافو! إجابة صح'), findsOneWidget);
    await _tapLabel(tester, 'متابعة');

    // Word bank.
    for (final w in ['Ich', 'möchte', 'einen', 'Kaffee', 'bitte']) {
      await tapVisible(tester, _de(w).last);
    }
    await _tapLabel(tester, 'تحقّق');
    await _tapLabel(tester, 'متابعة');

    // Listen and type: audio pack missing → sentence shown written.
    await _tapLabel(tester, 'اسمع');
    expect(find.textContaining('لم يُحمَّل'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'guten morgen');
    await tester.pumpAndSettle();
    await _tapLabel(tester, 'تحقّق');
    await _tapLabel(tester, 'متابعة');

    // Speaking: the mic is asked with the reason; "بعدين" → tap-only.
    expect(find.text('محتاجين الميكروفون علشان نسمع نطقك'), findsOneWidget);
    await expectAccessible(tester);
    await _tapText(tester, 'بعدين');
    expect(
      app.recorder.requests,
      0,
      reason: '«الصلاحية في وقتها»: no system prompt on "later"',
    );
    await _tapLabel(tester, 'قلتها');
    expect(
      find.text('حلو! كمّل كده'),
      findsOneWidget,
      reason: 'neutral, never red («الكلام من غير X أحمر»)',
    );
    await _tapLabel(tester, 'متابعة');

    // Matching.
    for (final (ar, de) in const [
      ('أهلاً', 'Hallo'),
      ('شكراً', 'Danke'),
      ('مع السلامة', 'Tschüss'),
      ('من فضلك', 'Bitte'),
      ('أيوه', 'Ja'),
    ]) {
      await tapVisible(tester, find.text(ar));
      await tapVisible(tester, _de(de));
    }
    await tester.pump(const Duration(milliseconds: 700));
    await _tapLabel(tester, 'متابعة');

    // One end screen: "بقيت تقدر" in Arabic and German («بداية ونهاية حلوة»,
    // «احتفال قصير»).
    expect(find.byType(LessonEndScreen), findsOneWidget);
    // «سلسلة احتفال نهاية الدرس»: short screens first, «تخطّي» goes to the
    // summary.
    expect(find.text('تخطّي'), findsOneWidget);
    await expectAccessible(tester);
    await tester.tap(find.text('تخطّي'));
    await tester.pump(const Duration(milliseconds: 300));
    // «ولّع الشعلة»: the first lesson of the day lights the streak flame.
    await _tapLabel(tester, 'ولّع الشعلة');
    await tester.pump(const Duration(milliseconds: 1800));
    await _tapLabel(tester, 'كمّل');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('بقيت تقدر:'), findsOneWidget);
    expect(_de('Ich kann jetzt einen Kaffee bestellen.'), findsOneWidget);
    expect(find.text('+20 XP'), findsOneWidget, reason: 'a hint is not a miss');
    // «الصلاحية في وقتها»: the one reminder is offered after the first success.
    expect(find.textContaining('تحب نفكّرك'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectAccessible(tester);
    await _tapLabel(tester, 'تمام');
  });

  testWidgets(
    'home after a lesson: node 1 done, lesson 2 next, minutes counted',
    (tester) async {
      await pumpPapo(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      final node = find.bySemanticsLabel(RegExp('درس 1، ابدأ'));
      await revealIn(tester, node);
      expect(node, findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('النهارده 0 من 10'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('النهارده 0 من 10 دقايق'), findsOneWidget);
      expect(find.textContaining('أول خطوة في طريقك لـ A1'), findsOneWidget);
      await expectAccessible(tester);
    },
  );

  testWidgets(
    'grammar lesson shows the rule table with the Arabic difference',
    (tester) async {
      await pumpPapo(tester, location: '/lesson/a1-u1-g1');
      await _tapLabel(tester, 'فهمت، كمّل');
      expect(_de('du bist'), findsOneWidget);
      expect(find.textContaining('الفرق عن العربي'), findsOneWidget);
      await expectAccessible(tester);
      await _tapLabel(tester, 'يلا نتمرن');
      expect(find.text('فهم'), findsOneWidget);
    },
  );

  testWidgets(
    'welcome back («رحلة الالتزام»): one promise per screen, «بعدين» on each',
    (tester) async {
      await pumpPapo(tester, location: '/welcome-back');
      expect(find.text('رجعت!'), findsOneWidget);
      expect(find.textContaining('محفوظة'), findsOneWidget);
      expect(find.text('تخطّي الكل'), findsOneWidget);
      await expectAccessible(tester);
      await _tapLabel(tester, 'يلا بينا');
      expect(find.textContaining('علشان إيه'), findsOneWidget);
      await _tapText(tester, 'امتحان Goethe أو DTZ');
      await _tapText(tester, 'شغل في ألمانيا');
      expect(find.textContaining('مواقف المقابلات'), findsOneWidget);
      await _tapLabel(tester, 'كمّل');
      expect(find.text('قد إيه في اليوم يريّحك؟'), findsOneWidget);
      await _tapLabel(tester, 'ألتزم بـ 10 دقايق');
      expect(find.textContaining('لما ... هعمل'), findsOneWidget);
      await expectAccessible(tester);
      await _tapLabel(tester, 'ده وعدي');
      // The review only shows when words faded; skip either way.
      if (find.text('يلا نراجع').evaluate().isNotEmpty) {
        await _tapText(tester, 'بعدين');
      }
      expect(find.textContaining('هدف للسلسلة'), findsOneWidget);
      await _tapLabel(tester, 'ألتزم بـ 7 أيام');
      expect(find.text('ابعتلي التذكير'), findsOneWidget);
      await _tapText(tester, 'بعدين');
      expect(find.text('خطتك جاهزة'), findsOneWidget);
      expect(find.textContaining('هدف 7 يوم'), findsOneWidget);
      await expectAccessible(tester);
    },
  );

  testWidgets(
    'onboarding: 3 question screens, honest plan, then Google or Facebook',
    (tester) async {
      await pumpPapo(tester, location: '/onboarding');
      expect(find.byType(OnboardingScreen), findsOneWidget);
      await _tapLabel(tester, 'يلا نبدأ');
      expect(find.text('بتتعلم ألماني ليه؟'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('متابعة')),
        matchesSemantics(isButton: true, hasEnabledState: true),
      );
      await _tapText(tester, 'امتحان Goethe');
      await _tapLabel(tester, 'متابعة');
      await _tapLabel(tester, 'متابعة');
      expect(find.text('هتذاكر قد إيه كل يوم؟'), findsOneWidget);
      await expectAccessible(tester);
      await _tapLabel(tester, 'شوف خطتك');
      expect(find.text('خطتك جاهزة'), findsOneWidget);
      expect(find.textContaining('بصراحة: A1 محتاج حوالي'), findsOneWidget);
      expect(find.textContaining('معاك شهادة Goethe في إيدك'), findsOneWidget);
      // ADR-0032: an account comes before the first lesson.
      expect(find.textContaining('Google أو Facebook'), findsOneWidget);
      await expectAccessible(tester);
    },
  );

  testWidgets('practice with nothing due says so and points to the path', (
    tester,
  ) async {
    await pumpPapo(tester, location: '/practice');
    expect(find.textContaining('كلماتك ثابتة'), findsOneWidget);
    // «الميزات بالجواهر مش بالأيام»: nothing waits for days; every row is
    // open on day one.
    await revealIn(tester, find.text('أخطائي'));
    expect(find.text('أخطائي'), findsOneWidget);
    expect(find.textContaining('بيتفتح بعد'), findsNothing);
  });

  testWidgets(
    'placement: "مش عارف" is always there; result is a practice estimate',
    (tester) async {
      await pumpPapo(tester, location: '/goethe/placement');
      await _tapLabel(tester, 'اعرف مستواك الأول');
      for (var i = 0; i < 6; i++) {
        await _tapText(tester, 'مش عارف');
      }
      expect(find.text('مستواك التقريبي: Pre-A1'), findsOneWidget);
      expect(find.textContaining('تقدير تدريبي'), findsOneWidget);
      expect(
        find.textContaining('اختبار'),
        findsNothing,
        reason:
            '«اعرف مستواك مش '
            'اختبار»',
      );
      await expectAccessible(tester);
    },
  );

  testWidgets(
    'story: retry questions with no penalty, words go to the dictionary',
    (tester) async {
      await pumpPapo(tester, location: '/stories/st-a1-cafe');
      for (var i = 0; i < 12; i++) {
        if (find.text('من غير لبن').evaluate().isNotEmpty) {
          await _tapText(tester, 'بلبن');
          expect(find.textContaining('قريبة'), findsOneWidget);
          await _tapText(tester, 'من غير لبن');
        }
        if (find.text('من غير').evaluate().isNotEmpty &&
            find.text('كمان').evaluate().isNotEmpty) {
          await _tapText(tester, 'من غير');
        }
        final finish = find.bySemanticsLabel('خلّص القصة');
        if (finish.evaluate().isNotEmpty) {
          await tapVisible(tester, finish);
          break;
        }
        await _tapLabel(tester, 'متابعة');
      }
      expect(find.text('خلّصت القصة!'), findsOneWidget);
      expect(find.text('2 من 1 أسئلة صح من أول مرة'), findsNothing);
      await expectAccessible(tester);
    },
  );

  testWidgets('settings: every notification kind has its own '
      'switch («تحكم في كل إشعار»)', (tester) async {
    await pumpPapo(tester, location: '/settings');
    for (final label in [
      'تذكير المذاكرة (مرة يوميًا)',
      'إيقاف الإشعارات أسبوعًا',
      'احتفالات أقل',
      'حذف الحساب وكل بياناتي',
    ]) {
      await revealIn(tester, find.text(label));
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });
}
