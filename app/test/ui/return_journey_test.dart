import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/lesson/lesson_screen.dart';
import 'package:papo/ui/return_journey/return_journey_screen.dart';

import '../../testing/fakes.dart';
import '../../testing/pump_app.dart';

Future<void> _tap(WidgetTester t, Finder f) => tapVisible(t, f);
Future<void> _label(WidgetTester t, String s) =>
    _tap(t, find.bySemanticsLabel(s));
Future<void> _text(WidgetTester t, String s) => _tap(t, find.text(s));

/// From the first promise screens to the review («رحلة الالتزام»).
Future<void> _toReview(WidgetTester t) async {
  await _label(t, 'يلا بينا');
  await _text(t, 'امتحان Goethe أو DTZ');
  await _label(t, 'كمّل');
  await _label(t, 'ألتزم بـ 10 دقايق');
  await _label(t, 'ده وعدي');
}

/// Two words faded long ago, so the review step shows.
Future<void> _fadedWords(AppDatabase db) async {
  final old = DateTime.now().subtract(const Duration(days: 40));
  for (final id in ['w-hallo', 'w-danke']) {
    await db
        .into(db.knowledgeStates)
        .insert(
          KnowledgeStatesCompanion.insert(
            kcId: id,
            kind: 'word',
            difficulty: 5,
            stability: 1,
            lastReview: old,
            reps: 1,
            lapses: 0,
            firstLearned: old,
          ),
        );
  }
}

Future<void> _finishReview(AppDatabase db) => db
    .into(db.lessonCompletions)
    .insert(
      LessonCompletionsCompanion.insert(
        lessonId: 'review-${DateTime.now().millisecondsSinceEpoch}',
        completedAt: DateTime.now(),
        xpPending: 10,
        perfect: true,
        newWords: 0,
      ),
    );

/// Opens the journey after the test seeded the database.
Future<void> _openJourney(WidgetTester t) async {
  GoRouter.of(t.element(find.byType(Navigator).last)).go('/welcome-back');
  await t.pumpAndSettle();
}

/// Leaves the review screen the way the lesson end does.
Future<void> _backFromReview(WidgetTester t) async {
  GoRouter.of(t.element(find.byType(LessonScreen))).pop();
  await t.pumpAndSettle();
}

void main() {
  testWidgets('greeting says the signed-in first name («رحلة الالتزام»)', (
    t,
  ) async {
    await pumpPapo(
      t,
      location: '/welcome-back',
      overrides: [
        authServiceProvider.overrideWithValue(
          const FakeAuthService(displayName: 'أحمد نصير'),
        ),
      ],
    );
    expect(find.text('رجعت يا أحمد!'), findsOneWidget);
    expect(find.textContaining('محفوظة'), findsOneWidget);
    await expectAccessible(t);
  });

  testWidgets('greeting without a name falls back to «رجعت!»', (t) async {
    await pumpPapo(
      t,
      location: '/welcome-back',
      overrides: [
        authServiceProvider.overrideWithValue(const FakeAuthService()),
      ],
    );
    expect(find.text('رجعت!'), findsOneWidget);
  });

  testWidgets('the hug plays to its end before the words and «يلا بينا»', (
    t,
  ) async {
    await pumpPapo(
      t,
      location: '/welcome-back',
      overrides: [
        papoScenesPlayProvider.overrideWithValue(true),
        authServiceProvider.overrideWithValue(
          const FakeAuthService(displayName: 'Mona'),
        ),
      ],
    );
    // No Rive runtime in widget tests: Papo is the still picture, but the
    // journey is told the hug plays and must wait its full length.
    final go = find.ancestor(
      of: find.text('يلا بينا'),
      matching: find.byType(AnimatedOpacity),
    );
    expect(t.widget<AnimatedOpacity>(go).opacity, 0);
    // «تخطّي الكل» is there from the first frame.
    expect(find.text('تخطّي الكل'), findsOneWidget);
    await t.pump(PapoScene.hugLength);
    await t.pump(const Duration(milliseconds: 400));
    expect(t.widget<AnimatedOpacity>(go).opacity, 1);
    expect(find.text('رجعت يا Mona!'), findsOneWidget);
  });

  testWidgets(
    'finished review earns gems on a short honest screen, once a week',
    (t) async {
      final app = await pumpPapo(t);
      await _fadedWords(app.db);
      await _openJourney(t);
      await _toReview(t);
      expect(find.text('يلا نراجع'), findsOneWidget);
      await _label(t, 'يلا نراجع');
      expect(find.byType(LessonScreen), findsOneWidget);
      await _finishReview(app.db);
      await _backFromReview(t);
      expect(find.text('برافو، المراجعة خلصت!'), findsOneWidget);
      expect(find.textContaining('+5 جوهرة على المراجعة'), findsOneWidget);
      expect(find.textContaining('مش هدية رجوع'), findsOneWidget);
      // The reward screen ends the review; it has no «بعدين» to skip it.
      expect(find.text('بعدين'), findsNothing);
      await expectAccessible(t);
      final events = await app.db.select(app.db.outboxEvents).get();
      expect(
        events.where((e) => e.type == 'return_review_rewarded'),
        hasLength(1),
      );
      await _label(t, 'كمّل');
      expect(find.textContaining('هدف للسلسلة'), findsOneWidget);
    },
  );

  testWidgets('leaving the review unfinished earns nothing', (t) async {
    final app = await pumpPapo(t);
    await _fadedWords(app.db);
    await _openJourney(t);
    await _toReview(t);
    await _label(t, 'يلا نراجع');
    await _backFromReview(t);
    expect(find.text('برافو، المراجعة خلصت!'), findsNothing);
    expect(find.textContaining('هدف للسلسلة'), findsOneWidget);
  });

  testWidgets(
    'widget step: explains, adds the streak widget, and has «بعدين»',
    (t) async {
      final widget = FakeHomeWidgetService();
      await pumpPapo(
        t,
        location: '/welcome-back',
        overrides: [homeWidgetServiceProvider.overrideWithValue(widget)],
      );
      await _toReview(t);
      await _label(t, 'ألتزم بـ 7 أيام');
      await _text(t, 'بعدين');
      expect(find.text('أحطلك سلسلتك على الشاشة الرئيسية؟'), findsOneWidget);
      expect(find.textContaining('مش بيبعت إشعارات'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('شكل الويدجت')), findsOneWidget);
      expect(find.text('بعدين'), findsOneWidget);
      await expectAccessible(t);
      await _label(t, 'ضيف الويدجت');
      expect(widget.pins, 1);
      expect(widget.shown?.$2, 'ابدأ النهارده');
      expect(find.text('خطتك جاهزة'), findsOneWidget);
    },
  );

  testWidgets('widget step: «بعدين» moves on without adding anything', (
    t,
  ) async {
    final widget = FakeHomeWidgetService();
    await pumpPapo(
      t,
      location: '/welcome-back',
      overrides: [homeWidgetServiceProvider.overrideWithValue(widget)],
    );
    await _toReview(t);
    await _label(t, 'ألتزم بـ 7 أيام');
    await _text(t, 'بعدين');
    await _text(t, 'بعدين');
    expect(widget.pins, 0);
    expect(find.text('خطتك جاهزة'), findsOneWidget);
  });

  testWidgets('launcher that cannot pin: steps to add it by hand', (t) async {
    await pumpPapo(
      t,
      location: '/welcome-back',
      overrides: [
        homeWidgetServiceProvider.overrideWithValue(
          FakeHomeWidgetService(pinSupported: false),
        ),
      ],
    );
    await _toReview(t);
    await _label(t, 'ألتزم بـ 7 أيام');
    await _text(t, 'بعدين');
    expect(find.textContaining('دوس مطوّل'), findsOneWidget);
    await _label(t, 'كمّل');
    expect(find.text('خطتك جاهزة'), findsOneWidget);
  });

  testWidgets('no widget on this device: the step is not shown', (t) async {
    await pumpPapo(t, location: '/welcome-back');
    expect(find.byType(ReturnJourneyScreen), findsOneWidget);
    await _toReview(t);
    await _label(t, 'ألتزم بـ 7 أيام');
    await _text(t, 'بعدين');
    expect(find.text('خطتك جاهزة'), findsOneWidget);
  });
}
