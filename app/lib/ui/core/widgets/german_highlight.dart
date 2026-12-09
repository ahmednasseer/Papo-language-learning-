import 'package:flutter/material.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';

/// German sentence with the part to notice in bold brand colour («شكل درس
/// القواعد»
/// step 1). Colour is backed by weight, never colour alone («أدوار الألوان»).
class GermanHighlight extends StatelessWidget {
  const new(this.text, {this.highlight, this.style, super.key});

  final String text;
  final String? highlight;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final h = highlight;
    final base = style ?? Theme.of(context).textTheme.titleMedium;
    if (h == null || !text.contains(h)) return GermanText(text, style: base);
    final at = text.indexOf(h);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text.rich(
        TextSpan(
          locale: GermanText.german,
          style: base,
          children: [
            TextSpan(text: text.substring(0, at)),
            TextSpan(
              text: h,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: context.colors.brandDeep,
                decoration: TextDecoration.underline,
                decorationColor: context.colors.brandRing,
                decorationThickness: 3,
              ),
            ),
            TextSpan(text: text.substring(at + h.length)),
          ],
        ),
        locale: GermanText.german,
      ),
    );
  }
}
