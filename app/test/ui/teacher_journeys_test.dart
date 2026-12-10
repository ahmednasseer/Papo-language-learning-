import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/services/live_service.dart';

import '../../testing/fakes.dart';
import '../../testing/pump_app.dart';

/// Teacher journeys end to end in Arabic RTL at 2.0 text scale («اختبار كل
/// حالة شاشة», «اختبار RTL بتكبير 2»): the teacher makes a class, the class
/// ends. Approving teachers is in the admin dashboard, outside the app
/// (ADR-0038).
void main() {
  testWidgets('an approved teacher makes a class from the form', (
    tester,
  ) async {
    final live = FakeLiveService(
      teacher: const TeacherState(
        status: TeacherStatus.approved,
        name: 'Frau Weber',
      ),
    );
    await pumpPapo(
      tester,
      location: '/teacher/new',
      overrides: [liveServiceProvider.overrideWithValue(live)],
    );
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    await tester.enterText(find.byType(TextField).first, 'اطلب أكلك في مطعم');
    await tapVisible(tester, find.text('اعمل الحصة'));
    await tester.pumpAndSettle();
    expect(live.teacher.classes, hasLength(1));
    expect(live.teacher.classes.single.seatsMax, 6);
  });

  testWidgets('the end screen thanks the teacher and leads back', (
    tester,
  ) async {
    await pumpPapo(tester, location: '/live/ended/c1?role=teacher');
    await tester.pumpAndSettle();
    expect(find.text('خلّصت الحصة'), findsOneWidget);
    expect(find.text('ارجع للوحتي'), findsOneWidget);
    await expectAccessible(tester);
  });
}
