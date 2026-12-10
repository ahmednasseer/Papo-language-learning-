import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/services/admin_service.dart';
import 'package:papo/data/services/live_service.dart';

import '../../testing/fakes.dart';
import '../../testing/pump_app.dart';

/// Teacher journeys end to end in Arabic RTL at 2.0 text scale («اختبار كل
/// حالة شاشة», «اختبار RTL بتكبير 2»): the team approves, the teacher makes
/// a class, the class ends (ADR-0035).
void main() {
  TeacherApplicationView pending() => TeacherApplicationView(
    userId: 'u1',
    name: 'Frau Weber',
    levels: 'A1',
    kinds: 'group',
    certificate: 'Goethe C1',
    status: TeacherStatus.pending,
    appliedAt: DateTime(2026, 12),
  );

  testWidgets('the team approves a pending teacher in one tap', (tester) async {
    final live = FakeLiveService(
      teacher: const TeacherState(
        status: TeacherStatus.pending,
        name: 'Frau Weber',
      ),
    );
    final admin = FakeAdminService(live: live, list: [pending()]);
    await pumpPapo(
      tester,
      location: '/admin',
      overrides: [
        adminServiceProvider.overrideWithValue(admin),
        liveServiceProvider.overrideWithValue(live),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Frau Weber'), findsOneWidget);
    await expectAccessible(tester);
    await tapVisible(tester, find.text('وافق'));
    await tester.pumpAndSettle();
    expect(admin.decisions.single, ('u1', true, ''));
    expect(live.teacher.status, TeacherStatus.approved);
  });

  testWidgets('a non-admin sees a calm refusal, not the list', (tester) async {
    await pumpPapo(
      tester,
      location: '/admin',
      overrides: [
        adminServiceProvider.overrideWithValue(
          FakeAdminService(admin: false, list: [pending()]),
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Frau Weber'), findsNothing);
    expect(find.text('الصفحة دي لفريق Papo بس.'), findsOneWidget);
    await expectAccessible(tester);
  });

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
