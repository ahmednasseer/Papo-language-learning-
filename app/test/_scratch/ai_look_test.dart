import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';

import '../../testing/fakes.dart';
import '../ui/live_browse_test.dart' as lb;
import '../../testing/pump_app.dart';

void main() {
  testWidgets('look ai', (tester) async {
    final l = FontLoader('Rubik')
      ..addFont(rootBundle.load('assets/fonts/Rubik-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Rubik-Bold.ttf'));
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
    final ai = FakeAiService();
    await pumpPapo(
      tester,
      location: '/ai',
      textScale: 1,
      overrides: [aiServiceProvider.overrideWithValue(ai)],
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/ai_call0.png'),
    );
    await tester.tap(find.bySemanticsLabel('اكتب بدل ما تتكلم'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Ich habe in Montag gearbeitet',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ترجم'));
    await tester.tap(find.text('ترجم'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/ai_call1.png'),
    );
  });

  testWidgets('look live', (tester) async {
    final l = FontLoader('Rubik')
      ..addFont(rootBundle.load('assets/fonts/Rubik-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Rubik-Bold.ttf'));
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
    final live = FakeLiveService(list: lb.classesForLook());
    await pumpPapo(
      tester,
      location: '/live',
      textScale: 1,
      overrides: [liveServiceProvider.overrideWithValue(live)],
    );
    tester.view.physicalSize = const Size(390 * 3, 1500 * 3);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/live.png'),
    );
  });
}
