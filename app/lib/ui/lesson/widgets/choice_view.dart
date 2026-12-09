import 'package:flutter/material.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/lesson/widgets/papo_says.dart';

const _blank = '___';

/// Multiple choice («شكل درس القواعد» comprehension and guided production).
class ChoiceView extends StatelessWidget {
  const new({
    required this.exercise,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final ChoiceExercise exercise;
  final int? selected;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (exercise.labelAr case final label?)
          Text(label, style: text.labelLarge?.copyWith(color: c.brandDeep)),
        SizedBox(height: m.space1),
        Text(exercise.questionAr, style: text.titleLarge),
        if (exercise.questionDe case final de? when de.contains(_blank)) ...[
          SizedBox(height: m.space3),
          _FillBlank(
            sentence: de,
            filled: selected == null ? null : exercise.options[selected!],
          ),
        ] else if (exercise.questionDe case final de?) ...[
          SizedBox(height: m.space2),
          PapoSays(line: de),
        ],
        SizedBox(height: m.space4),
        for (final (i, option) in exercise.options.indexed) ...[
          _Option(
            label: option,
            german: exercise.optionsAreGerman,
            selected: selected == i,
            onTap: onSelect == null ? null : () => onSelect!(i),
          ),
          SizedBox(height: m.space2),
        ],
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const new({
    required this.label,
    required this.german,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool german;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final style = Theme.of(context).textTheme.bodyLarge;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      enabled: onTap != null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(m.radiusSmall),
          child: AnimatedContainer(
            duration: context.motion.select,
            constraints: BoxConstraints(minHeight: m.minTouch + m.space2),
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: m.space4,
              vertical: m.space3,
            ),
            decoration: BoxDecoration(
              color: selected ? c.brandSoft : c.card,
              borderRadius: BorderRadius.circular(m.radiusSmall),
              border: Border.all(
                color: selected ? c.brand : c.border,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: selected ? c.brand : c.border,
                  offset: Offset(0, m.space1),
                ),
              ],
            ),
            alignment: AlignmentDirectional.centerStart,
            child: german
                ? GermanText(label, style: style)
                : Text(label, style: style),
          ),
        ),
      ),
    );
  }
}

/// «املأ الفراغ»: Papo says the sentence; the picked word drops into the
/// blank, so the learner reads the whole sentence before checking.
class _FillBlank extends StatelessWidget {
  const new({required this.sentence, required this.filled});

  final String sentence;
  final String? filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final style = Theme.of(context).textTheme.titleLarge;
    final i = sentence.indexOf(_blank);
    final before = sentence.substring(0, i);
    final after = sentence.substring(i + _blank.length);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PapoMascot(size: m.nodeSizeCurrent * 1.1),
        SizedBox(width: m.space2),
        Expanded(
          child: Container(
            padding: EdgeInsetsDirectional.all(m.space3),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(m.radiusLarge),
              border: Border.all(color: c.border, width: 2),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text.rich(
                TextSpan(
                  locale: GermanText.german,
                  children: [
                    TextSpan(text: before),
                    TextSpan(
                      text: filled ?? ' ' * 8,
                      style: TextStyle(
                        color: c.brandDeep,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: c.brand,
                        decorationThickness: 2,
                      ),
                    ),
                    TextSpan(text: after),
                  ],
                ),
                style: style,
                locale: GermanText.german,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
