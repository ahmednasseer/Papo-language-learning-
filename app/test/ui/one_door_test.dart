import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// «باب واحد لكل صفحة» (ADR-0019): every page has one door in lib/. Tabs,
/// activities (a lesson, a review, placement, a mock exam, a story, a class,
/// a chat) and the routes they lead to are not doors.
void main() {
  const tabs = {'/learn', '/practice', '/ai', '/live', '/me'};
  const activities = [
    '/lesson/',
    '/goethe/placement',
    '/goethe/mock',
    '/stories/',
    '/live/room/',
    '/chat/',
    '/onboarding',
  ];

  Map<String, List<String>> doors() {
    final push = RegExp(r"context\.(push|pushReplacement)\('([^'$?]+)");
    final found = <String, List<String>>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final lines = f.readAsLinesSync();
      for (final (i, line) in lines.indexed) {
        for (final m in push.allMatches(line)) {
          final route = m.group(2)!;
          if (tabs.contains(route)) continue;
          if (activities.any(route.startsWith)) continue;
          (found[route] ??= []).add('${f.path}:${i + 1}');
        }
      }
    }
    return found;
  }

  test('every page has exactly one door («باب واحد لكل صفحة»)', () {
    final all = doors();
    final extra = {
      for (final e in all.entries)
        if (e.value.length > 1) e.key: e.value,
    };
    expect(extra, isEmpty, reason: 'pages with more than one door: $extra');
    // The economy pages live in حسابي only.
    for (final page in ['/shop', '/streak', '/plus', '/social']) {
      expect(all[page], hasLength(1), reason: page);
      expect(all[page]!.single, contains('account_screen.dart'), reason: page);
    }
  });

  test('home counters show numbers only and open nothing', () {
    final bar = File('lib/ui/home/widgets/stats_bar.dart').readAsStringSync();
    expect(bar.contains('context.push'), isFalse);
    expect(bar.contains('onTap'), isFalse);
  });
}
