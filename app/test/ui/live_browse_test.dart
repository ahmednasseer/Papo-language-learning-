import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/services/live_service.dart';

import '../../testing/fakes.dart';
import '../../testing/pump_app.dart';

/// P10-Live: live now on top, Papo AI prep, filters, real seats and prices
/// («اللايف 6 بالكتير», «السعر ظاهر وثابت», «الميزات بالجواهر مش بالأيام»).
/// Also used by visual checks.
List<LiveClass> classesForLook() => _classes();

List<LiveClass> _classes() {
  final now = DateTime.now();
  return [
    LiveClass(
      id: 'live1',
      titleAr: 'اطلب أكلك في مطعم',
      titleDe: 'Im Restaurant bestellen',
      level: 'A1',
      teacherName: 'م. سارة علي',
      teacherRating: 4.9,
      startsAt: now.subtract(const Duration(minutes: 12)),
      seatsTaken: 5,
      priceGems: 150,
      booked: true,
    ),
    LiveClass(
      id: 'c2',
      titleAr: 'الـAkkusativ ببساطة',
      titleDe: '',
      level: 'A1',
      teacherName: 'أ. كريم حسن',
      teacherRating: 4.8,
      startsAt: now.add(const Duration(hours: 3)),
      seatsTaken: 4,
      priceGems: 0,
      booked: false,
    ),
    LiveClass(
      id: 'c3',
      titleAr: 'دايرة كلام: عرّف نفسك',
      titleDe: '',
      level: 'A2',
      teacherName: 'Frau Weber',
      teacherRating: 5,
      startsAt: now.add(const Duration(days: 1)),
      seatsTaken: 4,
      priceGems: 150,
      booked: false,
      kind: LiveKind.talk,
      teacherBio: 'ألمانية من ميونخ',
    ),
  ];
}

void main() {
  testWidgets('live now, prep with Papo AI, filters and class cards', (
    tester,
  ) async {
    final live = FakeLiveService(list: _classes());
    await pumpPapo(
      tester,
      location: '/live',
      overrides: [liveServiceProvider.overrideWithValue(live)],
    );
    await tester.pumpAndSettle();
    expect(find.text('LIVE'), findsOneWidget);
    expect(find.text('ادخل الحصة'), findsOneWidget);
    await revealIn(tester, find.text('جهّز نفسك قبل الحصة'));
    expect(find.text('جهّز نفسك قبل الحصة'), findsOneWidget);
    await expectAccessible(tester);
  });

  testWidgets(
    'a free class books in one tap; the talk filter narrows the list',
    (tester) async {
      final live = FakeLiveService(list: _classes());
      await pumpPapo(
        tester,
        location: '/live',
        textScale: 1,
        overrides: [liveServiceProvider.overrideWithValue(live)],
      );
      await tester.pumpAndSettle();
      await revealIn(tester, find.text('احجز · ببلاش'));
      await Scrollable.ensureVisible(
        tester.element(find.text('احجز · ببلاش')),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('احجز · ببلاش'));
      await tester.pumpAndSettle();
      expect(live.booked, ['c2']);
      await revealIn(tester, find.text('دواير كلام'));
      await Scrollable.ensureVisible(
        tester.element(find.text('دواير كلام')),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('دواير كلام'));
      await tester.pumpAndSettle();
      expect(find.text('الـAkkusativ ببساطة'), findsNothing);
      expect(find.text('دايرة كلام: عرّف نفسك'), findsOneWidget);
    },
  );

  testWidgets('a priced class shows the price before booking', (tester) async {
    final live = FakeLiveService(list: _classes());
    await pumpPapo(
      tester,
      location: '/live',
      textScale: 1,
      overrides: [liveServiceProvider.overrideWithValue(live)],
    );
    await tester.pumpAndSettle();
    await revealIn(tester, find.text('احجز · 150 💎'));
    await Scrollable.ensureVisible(
      tester.element(find.text('احجز · 150 💎')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('احجز · 150 💎'));
    await tester.pumpAndSettle();
    expect(find.text('السعر'), findsOneWidget);
    expect(find.text('محتاج 150 جوهرة كمان'), findsOneWidget);
    expect(live.booked, isEmpty);
  });
}
