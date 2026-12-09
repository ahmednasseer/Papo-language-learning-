import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/domain/engine/feature_schedule.dart';

import '../../testing/fakes.dart';
import '../../testing/pump_app.dart';

/// Papo AI as a call with a friend (P9-AiVoice, ADR-0023), open to every age
/// («أمان Papo AI لكل الأعمار», ADR-0024).
void main() {
  testWidgets('no age gate: the call opens with Papo greeting the learner', (
    tester,
  ) async {
    final ai = FakeAiService();
    await pumpPapo(
      tester,
      location: '/ai',
      overrides: [aiServiceProvider.overrideWithValue(ai)],
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('18'), findsNothing);
    expect(find.textContaining('Wie war dein Tag?'), findsOneWidget);
    expect(find.text('دوس واتكلم'), findsOneWidget);
    for (final control in ['أبطأ', 'تاني', 'ترجم', 'ساعدني']) {
      expect(find.text(control), findsOneWidget, reason: control);
    }
    await expectAccessible(tester);
  });

  testWidgets('typed line → Papo answers with a face; the mistake waits for '
      'the review, hint first («Papo AI ما بيقاطعش»)', (tester) async {
    final ai = FakeAiService();
    await pumpPapo(
      tester,
      location: '/ai',
      textScale: 1,
      overrides: [aiServiceProvider.overrideWithValue(ai)],
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('اكتب بدل ما تتكلم'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('اكتب بدل ما تتكلم'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Ich habe in Montag gearbeitet',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(ai.sent.single, startsWith('free:'));
    expect(find.textContaining('du bist müde'), findsOneWidget);
    await tester.ensureVisible(find.text('ترجم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ترجم'));
    await tester.pumpAndSettle();
    expect(find.textContaining('إنت تعبان'), findsOneWidget);
    await tester.ensureVisible(find.text('غلطة نراجعها'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('غلطة نراجعها'));
    await tester.pumpAndSettle();
    expect(find.text('in Montag'), findsOneWidget);
    expect(find.text('am Montag'), findsNothing);
    await tester.tap(find.text('in Montag'));
    await tester.pumpAndSettle();
    expect(find.text('am Montag'), findsOneWidget);
  });

  testWidgets('an unpaid day shows the price before anything is taken', (
    tester,
  ) async {
    final ai = FakeAiService(access: FeatureAccess.priced(price: 15, gems: 40));
    await pumpPapo(
      tester,
      location: '/ai',
      textScale: 1,
      overrides: [aiServiceProvider.overrideWithValue(ai)],
    );
    await tester.pumpAndSettle();
    expect(find.text('15 جوهرة · معاك 40'), findsOneWidget);
    expect(ai.unlocks, 0);
  });
}
