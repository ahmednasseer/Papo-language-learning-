import 'package:flutter_test/flutter_test.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/l10n/gen/app_localizations_ar.dart';
import 'package:papo/ui/core/failure_message.dart';

import '../../testing/fakes.dart';

void main() {
  group('AppLogger («لوج من غير بيانات شخصية»)', () {
    test('drops emails, long numbers and unknown fields', () {
      final sink = RecordingLogSink();
      AppLogger(sink: sink).info('user a.b@mail.com phone 01012345678', {
        'lessonId': 'a1-u1-l1',
        'answer': 'Ich heiße Karim',
      });
      final (_, message, fields) = sink.lines.single;
      expect(message, 'user <email> phone <number>');
      expect(fields, {'lessonId': 'a1-u1-l1', 'answer': '<redacted>'});
    });
  });

  test('digits are pinned to Western digits («شكل الأرقام متثبّت»)', () {
    expect(PapoNumbers.format(1240), '1,240');
    expect(PapoNumbers.format(0), '0');
  });

  group('Arabic plurals on 0, 1, 2, 3, 11, 100 («اختبار '
      'الجمع العربي», «ستة أشكال للعدد»)', () {
    final l = AppLocalizationsAr();
    final cases = <String, String Function(int)>{
      'streakDays': l.streakDays,
      'gemsCount': l.gemsCount,
      'doneWords': l.doneWords,
      'quitBody': l.quitBody,
    };
    for (final MapEntry(key: name, value: f) in cases.entries) {
      test(name, () {
        final out = {
          for (final n in const [0, 1, 2, 3, 11, 100]) n: f(n),
        };
        expect(out.values.every((s) => s.isNotEmpty), isTrue);
        // zero, one and two are words, not digits.
        for (final n in const [0, 1, 2]) {
          expect(out[n], isNot(contains('$n')), reason: '$name($n)');
        }
        for (final n in const [3, 11, 100]) {
          expect(out[n], contains('$n'), reason: '$name($n)');
        }
        // few (3) and many (11) use different noun forms.
        expect(
          out[3]!.replaceAll('3', ''),
          isNot(out[11]!.replaceAll('11', '')),
        );
      });
    }
  });
}
