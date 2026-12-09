import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/pump_app.dart';

/// Every screen opens in Arabic RTL at text scale 2.0 without overflow
/// («اختبار RTL بتكبير 2») and passes the four accessibility checks («فحوصات
/// الإتاحة الأربعة»).
void main() {
  const routes = [
    '/learn',
    '/practice',
    '/ai',
    '/live',
    '/me',
    '/onboarding',
    '/welcome-back',
    '/lesson/a1-u1-l1',
    '/lesson/a1-u1-g1',
    '/guide/a1-u1',
    '/grammar',
    '/mistakes',
    '/dictionary',
    '/challenges',
    '/streak',
    '/shop',
    '/plus',
    '/settings',
    '/recordings',
    '/social',
    '/notifications',
    '/goethe',
    '/goethe/placement',
    '/goethe/mock',
    '/stories',
    '/stories/st-a1-cafe',
    '/teacher',
    '/live/room/x',
    '/lesson/review',
  ];

  for (final route in routes) {
    testWidgets('$route opens at 2.0 text scale, accessible', (tester) async {
      await pumpPapo(tester, location: route);
      expect(tester.takeException(), isNull);
      expect(find.byType(Scaffold), findsWidgets);
      await expectAccessible(tester);
    });
  }
}
