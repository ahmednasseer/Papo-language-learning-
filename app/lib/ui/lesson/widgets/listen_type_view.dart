import 'package:flutter/material.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/lesson/lesson_draft.dart';
import 'package:papo/ui/lesson/widgets/german_answer_field.dart';

/// "اكتب اللي سمعته" — listen, then type the German («الكتابة أقوى من
/// الاختيار»).
/// Without audio the sentence is shown written, so the lesson never blocks.
class ListenTypeView extends StatelessWidget {
  const new({
    required this.exercise,
    required this.draft,
    required this.enabled,
    required this.onPlay,
    required this.onPlaySlow,
    required this.onCantHear,
    required this.onChanged,
    super.key,
  });

  final ListenTypeExercise exercise;
  final Draft draft;
  final bool enabled;
  final VoidCallback onPlay;
  final VoidCallback onPlaySlow;
  final VoidCallback onCantHear;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.exListenTitle, style: text.titleLarge),
        SizedBox(height: m.space4),
        Row(
          children: [
            Expanded(
              child: PapoButton(label: l10n.exListenPlay, onPressed: onPlay),
            ),
            SizedBox(width: m.space3),
            Expanded(
              child: PapoButton(
                label: l10n.exListenSlow,
                onPressed: onPlaySlow,
                tone: PapoButtonTone.quiet,
              ),
            ),
          ],
        ),
        if (draft.showWritten) ...[
          SizedBox(height: m.space4),
          if (draft.audioMissing)
            Text(
              l10n.exListenAudioMissing,
              style: text.bodyMedium?.copyWith(color: c.inkMuted),
            ),
          Text(l10n.exListenWritten, style: text.bodyMedium),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GermanText(exercise.expected, style: text.headlineSmall),
          ),
        ],
        SizedBox(height: m.space4),
        GermanAnswerField(
          value: draft.typed,
          enabled: enabled,
          onChanged: onChanged,
        ),
        if (!draft.showWritten) ...[
          SizedBox(height: m.space3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: enabled ? onCantHear : null,
              child: Text(l10n.exListenCantHear),
            ),
          ),
        ],
      ],
    );
  }
}

/// Free typing: fill the gap or translate («شكل درس القواعد» guided/free production).
class TypeAnswerView extends StatelessWidget {
  const new({
    required this.exercise,
    required this.typed,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final TypeAnswerExercise exercise;
  final String typed;
  final bool enabled;
  final ValueChanged<String> onChanged;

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
        GermanAnswerField(value: typed, enabled: enabled, onChanged: onChanged),
      ],
    );
  }
}
