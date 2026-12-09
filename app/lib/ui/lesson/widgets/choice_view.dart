import 'package:flutter/material.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';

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
        if (exercise.questionDe case final de?) ...[
          SizedBox(height: m.space2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GermanText(de, style: text.headlineSmall),
          ),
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
