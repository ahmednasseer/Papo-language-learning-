import 'package:flutter/material.dart';

/// German text inside the Arabic UI.
///
/// Laid out left-to-right in its own box («الألماني LTR لوحده», «اتجاه
/// الواجهة») and tagged with the
/// `de` locale so TalkBack/VoiceOver read it with a German voice («الألماني بلغة de»).
class GermanText extends StatelessWidget {
  const new(this.text, {this.style, this.textAlign, super.key});

  static const Locale german = Locale('de');

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text.rich(
        TextSpan(text: text, locale: german),
        style: style,
        textAlign: textAlign,
        locale: german,
      ),
    );
  }
}

/// Wraps German inside an Arabic sentence with Unicode isolates («الألماني LTR
/// لوحده»).
String isolateLtr(String german) => '\u2066$german\u2069';
