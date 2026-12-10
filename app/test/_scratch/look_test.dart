import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/home/widgets/path_rewards.dart';
import 'package:papo/ui/home/widgets/unit_path.dart';

import '../../testing/pump_app.dart';

Future<void> _fonts() async {
  final l = FontLoader('Rubik');
  for (final f in ['Regular', 'Bold', 'ExtraBold']) {
    l.addFont(rootBundle.load('assets/fonts/Rubik-$f.ttf'));
  }
  await l.load();
  final ar = FontLoader('Roboto');
  final seg = File(r'C:\Windows\Fonts\segoeui.ttf');
  if (seg.existsSync()) {
    ar.addFont(Future.value(ByteData.sublistView(seg.readAsBytesSync())));
    await ar.load();
  }
}

void main() {
  testWidgets('look: home', (tester) async {
    await _fonts();
    await pumpPapo(tester, textScale: 1);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/home.png'),
    );
  });

  testWidgets('look: chest + nodes', (tester) async {
    await _fonts();
    tester.view
      ..physicalSize = const Size(390 * 3, 900 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    HomeNode n(int i, NodeStatus s) =>
        HomeNode(number: i, status: s, lessonId: 'x', titleAr: 'x');
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPapoTheme(),
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                UnitPath(
                  unit: HomeUnit(
                    number: 1,
                    level: 'A1',
                    titleAr: 'x',
                    titleDe: 'x',
                    status: UnitStatus.current,
                    packId: 'p',
                    chest: const ChestReward(gems: 20, freezes: 1),
                    nodes: [
                      n(1, NodeStatus.done),
                      n(2, NodeStatus.done),
                      n(3, NodeStatus.current),
                      n(4, NodeStatus.locked),
                    ],
                  ),
                  chest: ChestState.ready,
                  xp: 15,
                  actions: UnitPathActions(
                    onNode: (_) {},
                    onStart: (_) {},
                    onChest: () {},
                    onTrophy: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(Scaffold), matchesGoldenFile('out/path.png'));
  });
}
