import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/papo_app.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/app/router.dart';
import 'package:papo/data/content/content_store.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/data/repositories/lesson_repository.dart';
import 'package:papo/data/services/billing_service.dart';
import 'package:papo/ui/core/reminders.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

import 'fakes.dart';

/// Handles to the fakes a test may want to inspect.
final class TestApp {
  const new({
    required this.db,
    required this.audio,
    required this.recorder,
    required this.notifications,
  });
  final AppDatabase db;
  final FakeAudioService audio;
  final FakeRecorderService recorder;
  final FakeNotificationService notifications;
}

/// Pumps the real app in Arabic RTL on a 390×844 phone at text scale 2.0
/// («اختبار RTL بتكبير 2»), with an in-memory database and the fakes from `testing/`.
Future<TestApp> pumpPapo(
  WidgetTester tester, {
  String location = '/learn',
  double textScale = 2,
  List<Override> overrides = const [],
  FakeRecorderService? recorder,
  ContentFiles? content,
  BillingService? billing,
  bool signedIn = true,
  LessonRepository? lessons,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tester.view
    ..physicalSize = const Size(390 * 3, 844 * 3)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final audio = FakeAudioService(available: false);
  final rec = recorder ?? FakeRecorderService();
  final notifications = FakeNotificationService();

  await tester.pumpWidget(
    ProviderScope(
      retry: noAutomaticRetry,
      overrides: [
        databaseProvider.overrideWithValue(db),
        audioServiceProvider.overrideWithValue(audio),
        recorderServiceProvider.overrideWithValue(rec),
        notificationServiceProvider.overrideWithValue(notifications),
        mascotRendererProvider.overrideWithValue(MascotRenderer.still),
        contentFilesProvider.overrideWithValue(
          content ?? const FolderContentFiles(),
        ),
        billingServiceProvider.overrideWithValue(
          billing ?? FakeBillingService(),
        ),
        if (lessons != null)
          lessonRepositoryProvider.overrideWithValue(lessons)
        else
          lessonRepositoryProvider.overrideWith(
            (ref) => PackLessonRepository(
              source: content == null
                  ? const FilePackSource()
                  : DownloadedPackSource(content),
              showDrafts: true,
              logger: ref.watch(loggerProvider),
              decodeOffMainIsolate: false,
            ),
          ),
        ...overrides,
      ],
      child: PapoApp(
        router: buildRouter(
          initialLocation: location,
          signedIn: () => signedIn,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return TestApp(
    db: db,
    audio: audio,
    recorder: rec,
    notifications: notifications,
  );
}

/// The four accessibility checks every screen test runs («فحوصات الإتاحة
/// الأربعة»).
Future<void> expectAccessible(WidgetTester tester) async {
  final handle = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  handle.dispose();
}

/// Finds [finder] even when a lazy list has not built it yet: scrolls the
/// main vertical list until it appears.
Future<void> revealIn(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  final lists = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  for (final list in lists.evaluate().toList().reversed) {
    try {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byElementPredicate((e) => e == list),
        maxScrolls: 40,
      );
      return;
    } on Object {
      // Not in this list; try the next one.
    }
  }
}

/// Scrolls a widget into view, then taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await revealIn(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
