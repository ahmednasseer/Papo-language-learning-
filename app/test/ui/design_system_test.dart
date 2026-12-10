import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/data/repositories/settings_repository.dart';
import 'package:papo/domain/engine/feature_schedule.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/core/widgets/svga/svga_movie.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/home/widgets/path_rewards.dart';
import 'package:papo/ui/home/widgets/unit_path.dart';

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color a, Color b) {
  final la = _lum(a);
  final lb = _lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('«ألوان الوضعين»', () {
    for (final (name, c) in [
      ('light', PapoColors.light),
      ('dark', PapoColors.dark),
    ]) {
      test('$name: text pairs reach 4.5:1', () {
        final pairs = [
          (c.ink, c.background),
          (c.ink, c.card),
          (c.inkMuted, c.background),
          (c.inkMuted, c.card),
          (c.onBrand, c.brand),
          (c.brandText, c.background),
          (c.brandText, c.brandSoft),
          (c.onInverse, c.inverse),
          (c.correctInk, c.correctSurface),
          (c.wrongInk, c.wrongSurface),
          (c.rewardDeep, c.rewardSoft),
          (c.lockedInk, c.locked),
        ];
        for (final (fg, bg) in pairs) {
          expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5));
        }
      });
    }

    test('both themes build with Rubik and the Papo extensions', () {
      for (final b in Brightness.values) {
        final t = buildPapoTheme(brightness: b);
        expect(t.brightness, b);
        expect(t.textTheme.bodyMedium?.fontFamily, PapoTokens.fontFamily);
        expect(t.extension<PapoColors>(), isNotNull);
        expect(t.extension<PapoMetrics>(), isNotNull);
      }
    });
  });

  test('«مقاسات الخط»: body ≥ 16, exercise 18, label ≥ 14', () {
    expect(PapoTypeScale.body.size, greaterThanOrEqualTo(16));
    expect(PapoTypeScale.exercise.size, 18);
    expect(PapoTypeScale.labelSmall.size, greaterThanOrEqualTo(14));
    expect(PapoTypeScale.caption.size, greaterThanOrEqualTo(12));
  });

  test('«حجم اللمس 48»: touch and primary button sizes', () {
    const m = PapoMetrics();
    expect(m.minTouch, greaterThanOrEqualTo(48));
    expect(m.primaryButton, greaterThanOrEqualTo(56));
  });

  test('«أيقونات Papo»: every icon has its SVG on the 24 grid', () {
    for (final icon in PapoIcons.all) {
      final f = File(icon.asset);
      expect(f.existsSync(), isTrue, reason: icon.asset);
      expect(f.readAsStringSync(), contains('viewBox="0 0 24 24"'));
    }
  });

  group('«Rive للشخصية وSVGA للأيقونات»', () {
    for (final name in ['flame', 'live_dot', 'gem', 'mic_rec']) {
      test('$name.svga decodes: vector only, short loop', () {
        final movie = SvgaMovie.decode(
          File('assets/svga/$name.svga').readAsBytesSync(),
        );
        expect(movie.width, 24);
        expect(movie.sprites, isNotEmpty);
        expect(movie.duration.inMilliseconds, inInclusiveRange(800, 2000));
        for (final s in movie.sprites) {
          expect(s.frames.length, movie.frames);
        }
      });
    }

    test('refuses bytes that are not SVGA', () {
      expect(
        () =>
            SvgaMovie.decode(File('assets/icons/check.svg').readAsBytesSync()),
        throwsA(anything),
      );
    });
  });

  test('«الوضع الفاتح والإتاحة»: light by default, dark is saved', () {
    expect(const AppSettings().darkMode, isFalse);
    final back = AppSettings.fromJson(
      const AppSettings().copyWith(darkMode: true).toJson(),
    );
    expect(back.darkMode, isTrue);
  });

  test('bundled UI sounds exist («شكل الرد على الإجابة»)', () {
    for (final n in ['fx_correct', 'fx_wrong_soft', 'fx_celebrate']) {
      final f = File('assets/audio/$n.m4a');
      expect(f.existsSync(), isTrue, reason: n);
      expect(f.lengthSync(), lessThan(20000));
    }
  });

  Future<void> pumpGate(
    WidgetTester tester,
    FeatureAccess access,
    void Function(String) tapped,
  ) => tester.pumpWidget(
    MaterialApp(
      theme: buildPapoTheme(),
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: GemGate(
          title: 'Papo AI',
          body: 'يوم كلام',
          mascot: const SizedBox(),
          access: access,
          payLabel: 'ادفع',
          onPay: () => tapped('pay'),
          onEarn: () => tapped('earn'),
          onBuyGems: () => tapped('packs'),
        ),
      ),
    ),
  );

  testWidgets(
    '«الميزات بالجواهر مش بالأيام»: the price and balance show before paying',
    (tester) async {
      final taps = <String>[];
      await pumpGate(
        tester,
        FeatureAccess.priced(price: 15, gems: 40),
        taps.add,
      );
      expect(find.text('15 جوهرة · معاك 40'), findsOneWidget);
      expect(find.textContaining('بيتفتح بعد'), findsNothing);
      await tester.tap(find.text('ادفع'));
      expect(taps, ['pay']);
    },
  );

  testWidgets('not enough gems: learning first, gem packs second', (
    tester,
  ) async {
    final taps = <String>[];
    await pumpGate(tester, FeatureAccess.priced(price: 15, gems: 5), taps.add);
    expect(find.text('ادفع'), findsNothing);
    expect(
      find.textContaining('ناقصك 10 جوهرة، يعني درسين جداد'),
      findsOneWidget,
    );
    await tester.tap(find.text('اكسبها من درس'));
    await tester.tap(find.text('باقات الجواهر'));
    expect(taps, ['earn', 'packs']);
  });

  testWidgets('path: a locked lesson says what to do first; the chest shows '
      'its reward before it opens («الصندوق محتواه باين»)', (tester) async {
    final tapped = <int>[];
    final started = <int>[];
    var opened = 0;
    var trophy = 0;
    HomeNode n(int i, NodeStatus s) =>
        HomeNode(number: i, status: s, lessonId: 'l$i', titleAr: 'x');
    final unit = HomeUnit(
      number: 1,
      level: 'A1',
      titleAr: 'x',
      titleDe: 'x',
      status: UnitStatus.current,
      packId: 'p',
      chest: const ChestReward(gems: 20, freezes: 1),
      nodes: [
        n(1, NodeStatus.done),
        n(2, NodeStatus.current),
        n(3, NodeStatus.locked),
        n(4, NodeStatus.locked),
      ],
    );
    Widget path({int? open}) => ProviderScope(
      overrides: [
        mascotRendererProvider.overrideWithValue(MascotRenderer.still),
      ],
      child: MaterialApp(
        theme: buildPapoTheme(),
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: UnitPath(
              unit: unit,
              chest: ChestState.locked,
              xp: 15,
              openNode: open,
              actions: UnitPathActions(
                onNode: (x) => tapped.add(x.number),
                onStart: (x) => started.add(x.number),
                onChest: () => opened++,
                onTrophy: () => trophy++,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(path());
    await tester.pumpAndSettle();
    expect(find.text('ابدأ'), findsOneWidget);
    expect(unit.chestAt, 2, reason: 'the chest stands mid-unit');
    expect(find.textContaining('20 جوهرة'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('^درس 3')));
    await tester.tap(find.bySemanticsLabel(RegExp('^درس 2')));
    await tester.tap(find.textContaining('20 جوهرة'));
    final cup = find.bySemanticsLabel(RegExp('كأس الوحدة 1'));
    await tester.ensureVisible(cup);
    await tester.pumpAndSettle();
    await tester.tap(cup);
    expect(tapped, [3, 2]);
    expect(opened, 1);
    expect(trophy, 1);
    // The current lesson's card: lesson n of total, minutes, and the XP.
    await tester.pumpWidget(path(open: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('الدرس 2 من 4'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('ابدأ · +15 XP'));
    expect(started, [2]);
  });

  test(
    '«صورة Papo الثابتة شفافة»: the still Papo has no background box',
    () async {
      // Every scene's still, before and after its moment (`PapoScene`).
      final stills = {
        for (final s in PapoScene.values) ...[s.still, s.endStill],
      };
      for (final path in stills) {
        final bytes = File(path).readAsBytesSync();
        final codec = await ui.instantiateImageCodec(bytes);
        final image = (await codec.getNextFrame()).image;
        final data = (await image.toByteData())!;
        int alpha(int x, int y) => data.getUint8((y * image.width + x) * 4 + 3);
        for (final (x, y) in [
          (0, 0),
          (image.width - 1, 0),
          (0, image.height - 1),
          (image.width - 1, image.height - 1),
        ]) {
          expect(alpha(x, y), 0, reason: '$path ($x, $y) must be transparent');
        }
      }
    },
  );
}
