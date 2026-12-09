import 'package:flutter/material.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_highlight.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// «شكل درس القواعد» step 1 / «شكل درس الكلمات» "عرض": a few lines with audio, key part marked.
/// Every German line is also written («المسموع يظهر مكتوب»).
class ListenExamplesView extends StatelessWidget {
  const new({required this.step, required this.onPlay, super.key});

  final ListenExamplesStep step;
  final ValueChanged<String> onPlay;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(step.titleAr, style: text.titleLarge),
        SizedBox(height: m.space4),
        for (final line in step.lines) ...[
          _SayLine(line: line, onPlay: onPlay),
          SizedBox(height: m.space3),
        ],
      ],
    );
  }
}

class _SayLine extends StatelessWidget {
  const new({required this.line, required this.onPlay});

  final GermanLine line;
  final ValueChanged<String> onPlay;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.lessonPlayLine(line.ar),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(m.radiusLarge),
        child: InkWell(
          borderRadius: BorderRadius.circular(m.radiusLarge),
          onTap: () => onPlay(line.audioId),
          child: Container(
            constraints: BoxConstraints(minHeight: m.minTouch + m.space4),
            padding: EdgeInsetsDirectional.all(m.space3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(m.radiusLarge),
              border: Border.all(color: c.border, width: 2),
            ),
            child: Row(
              children: [
                PapoIcon(PapoIcons.speaker, color: c.brand),
                SizedBox(width: m.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: GermanHighlight(
                          line.de,
                          highlight: line.highlight,
                        ),
                      ),
                      Text(
                        line.ar,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «شكل درس القواعد» step 2: one table plus the difference from Arabic («شرح
/// القواعد بالعربي»,
/// «فروق العربي والألماني»). Each row plays its audio.
class RuleTableView extends StatelessWidget {
  const new({required this.step, required this.onPlay, super.key});

  final RuleTableStep step;
  final ValueChanged<String> onPlay;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.lessonRuleLabel,
          style: text.labelLarge?.copyWith(color: c.brandDeep),
        ),
        SizedBox(height: m.space1),
        Wrap(
          spacing: m.space2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GermanText(step.titleDe, style: text.headlineSmall),
            Text(step.titleAr, style: text.headlineSmall),
          ],
        ),
        SizedBox(height: m.space4),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(m.radiusLarge),
            border: Border.all(color: c.border, width: 2),
          ),
          child: Column(
            children: [
              for (final (i, row) in step.rows.indexed)
                Semantics(
                  button: true,
                  label: l10n.lessonPlayLine(row.ar),
                  child: InkWell(
                    onTap: () => onPlay(row.audioId),
                    child: Container(
                      constraints: BoxConstraints(minHeight: m.minTouch),
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: m.space4,
                        vertical: m.space2,
                      ),
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : Border(
                                top: BorderSide(color: c.brandSoft, width: 2),
                              ),
                      ),
                      // Wraps at large text so neither side is cut («اختبار RTL
                      // بتكبير 2»).
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: m.space3,
                        runSpacing: m.space1,
                        children: [
                          Text(row.ar, style: text.bodyLarge),
                          GermanHighlight(row.de, highlight: row.highlight),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: m.space4),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.rewardSoft,
            borderRadius: BorderRadius.circular(m.radiusLarge),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.all(m.space4),
            child: Text(
              '\u2068${step.noteAr}\u2069',
              style: text.bodyMedium?.copyWith(color: c.rewardDeep),
            ),
          ),
        ),
      ],
    );
  }
}
