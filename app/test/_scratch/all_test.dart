import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/pump_app.dart';

Future<void> _fonts() async {
  final l = FontLoader('Rubik');
  for (final f in ['Regular', 'Bold', 'ExtraBold']) {
    l.addFont(rootBundle.load('assets/fonts/Rubik-$f.ttf'));
  }
  await l.load();
  final ar = FontLoader('Roboto')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File(r'C:\Windows\Fonts\segoeui.ttf').readAsBytesSync(),
        ),
      ),
    );
  await ar.load();
}

const routes = {
  'onboarding': '/onboarding',
  'practice': '/practice',
  'ai': '/ai',
  'live': '/live',
  'me': '/me',
  'lesson': '/lesson/a1-u1-l1',
  'grammar_lesson': '/lesson/a1-u1-g1',
  'guide': '/guide/a1-u1',
  'grammar': '/grammar',
  'mistakes': '/mistakes',
  'dictionary': '/dictionary',
  'challenges': '/challenges',
  'streak': '/streak',
  'shop': '/shop',
  'plus': '/plus',
  'settings': '/settings',
  'recordings': '/recordings',
  'social': '/social',
  'notifications': '/notifications',
  'goethe': '/goethe',
  'placement': '/goethe/placement',
  'mock': '/goethe/mock',
  'stories': '/stories',
  'story': '/stories/st-a1-cafe',
  'teacher': '/teacher',
  'room': '/live/room/x',
  'review': '/lesson/review',
};

void main() {
  for (final e in routes.entries) {
    testWidgets('shot ${e.key}', (tester) async {
      await _fonts();
      await pumpPapo(tester, location: e.value, textScale: 1);
      tester.view.devicePixelRatio = 1.5;
      tester.view.physicalSize = const Size(390 * 1.5, 844 * 1.5);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('out/${e.key}.png'),
      );
    });
  }
}
