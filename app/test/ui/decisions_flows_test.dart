import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/content/content_store.dart';
import 'package:papo/data/repositories/gem_shop_repository.dart';
import 'package:papo/data/services/live_service.dart';

import '../../testing/fakes.dart';
import '../../testing/pump_app.dart';

class _QuietRoom implements LiveRoomConnection {
  @override
  Stream<List<RoomSeat>> get seats => Stream.value(const [
    RoomSeat(
      alias: 'Frau Weber',
      isTeacher: true,
      micOn: true,
      handUp: false,
      isMe: false,
    ),
    RoomSeat(
      alias: 'learner-1',
      isTeacher: false,
      micOn: false,
      handUp: false,
      isMe: true,
    ),
  ]);
  @override
  Future<Result<void>> setMic({required bool on}) async => const Ok(null);
  @override
  Future<Result<void>> raiseHand({required bool up}) async => const Ok(null);
  @override
  RoomInfo get info => const RoomInfo(
    classId: 'c1',
    titleAr: 'اطلب أكلك في مطعم',
    level: 'A1',
    seatsMax: 6,
    isTeacher: false,
  );
  @override
  Stream<RoomMessage> get messages => const Stream.empty();
  @override
  Future<void> get ended => Completer<void>().future;
  @override
  Future<Result<void>> say(String phraseId) async => const Ok(null);
  @override
  Future<Result<void>> react(String reactionId) async => const Ok(null);
  @override
  Future<Result<void>> announceEnd() async => const Ok(null);
  @override
  Future<void> leave() async {}
}

/// The 2026-11-27 owner decisions, end to end in Arabic RTL at 2.0 text
/// scale («اختبار كل حالة شاشة», «اختبار RTL بتكبير 2», «فحوصات الإتاحة
/// الأربعة»).
void main() {
  testWidgets(
    'no curriculum yet: calm panel, asks on mobile data, real progress',
    (tester) async {
      final downloader = FakeContentDownloader(network: NetworkKind.mobile);
      await pumpPapo(
        tester,
        content: const NoContent(),
        overrides: [contentDownloaderProvider.overrideWithValue(downloader)],
      );
      expect(find.text('لم تُنزَّل الدروس بعد'), findsOneWidget);
      // «التعلم أوفلاين»: mobile data → the size first, nothing downloaded yet.
      expect(find.textContaining('3.0 ميجابايت'), findsOneWidget);
      expect(downloader.downloads, 0);
      await expectAccessible(tester);
      await tapVisible(tester, find.text('نزّل الآن'));
      expect(downloader.downloads, 1);
      expect(downloader.progress, [0, 1500000, 3000000]);
    },
  );

  testWidgets('on Wi‑Fi the first download starts by itself', (tester) async {
    final downloader = FakeContentDownloader();
    await pumpPapo(
      tester,
      content: const NoContent(),
      overrides: [contentDownloaderProvider.overrideWithValue(downloader)],
    );
    expect(downloader.downloads, 1);
  });

  testWidgets('gem packs: price shown, a minor needs a '
      'parent first («الفلوس والصغيرين»)', (tester) async {
    final billing = FakeBillingService();
    final api = FakeGemApi();
    await pumpPapo(
      tester,
      location: '/shop?tab=shop',
      billing: billing,
      overrides: [
        gemShopRepositoryProvider.overrideWithValue(
          GemShopRepository(
            billing: billing,
            api: api,
            logger: AppLogger(sink: RecordingLogSink()),
          ),
        ),
      ],
    );
    expect(find.text('باقات الجواهر'), findsOneWidget);
    expect(find.text('EGP 49.99'), findsOneWidget);
    await expectAccessible(tester);
    await tapVisible(tester, find.text('EGP 49.99'));
    expect(find.text('موافقة وليّ الأمر'), findsOneWidget);
    await tester.tap(find.text('أنا وليّ الأمر وأوافق'));
    await tester.pumpAndSettle();
    expect(api.parentConsent, isTrue);
    // «السعر ظاهر وثابت»: the real price and the fixed amount before the store
    // sheet.
    expect(find.textContaining('ستدفع EGP 49.99'), findsOneWidget);
    await tester.tap(find.text('ادفع EGP 49.99'));
    await tester.pumpAndSettle();
    expect(billing.bought, ['papo_gems_100']);
  });

  testWidgets(
    'live room: gifts have fixed prices and a confirmation («هدايا اللايف»)',
    (tester) async {
      final live = FakeLiveService(room: _QuietRoom());
      await pumpPapo(
        tester,
        location: '/live/room/c1',
        overrides: [liveServiceProvider.overrideWithValue(live)],
      );
      await expectAccessible(tester);
      await tapVisible(tester, find.bySemanticsLabel('هدية للمدرّس'));
      expect(find.text('كوباية شاي'), findsOneWidget);
      expect(find.text('10 جوهرة'), findsOneWidget);
      expect(
        find.text('الهدية اختيارية ولا تغيّر شيئًا في الحصة.'),
        findsOneWidget,
      );
      await tester.tap(find.text('كوباية شاي'));
      await tester.pumpAndSettle();
      expect(find.textContaining('مقابل 10 جوهرة'), findsOneWidget);
      await tester.tap(find.text('أرسل'));
      await tester.pumpAndSettle();
      expect(live.giftsSent, ['gift-tea']);
      expect(find.text('وصلت هديتك للمدرّس. شكرًا!'), findsOneWidget);
    },
  );

  testWidgets('a too-expensive gift is refused calmly, nothing spent', (
    tester,
  ) async {
    final live = FakeLiveService(room: _QuietRoom());
    await pumpPapo(
      tester,
      location: '/live/room/c1',
      overrides: [liveServiceProvider.overrideWithValue(live)],
    );
    await tapVisible(tester, find.bySemanticsLabel('هدية للمدرّس'));
    await tester.tap(find.text('كتاب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أرسل'));
    await tester.pumpAndSettle();
    expect(live.giftsSent, isEmpty);
    expect(find.textContaining('رصيد الجواهر لا يكفي'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
