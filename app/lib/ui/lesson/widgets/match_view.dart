import 'package:flutter/material.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/lesson/lesson_draft.dart';

/// "وصّل كل كلمة بمعناها": Arabic column on the start side, German on the
/// end side. A wrong pair only shakes softly («الكلام من غير X أحمر»); a right
/// pair plays
/// the German word and stays green with a check.
class MatchView extends StatelessWidget {
  const new({
    required this.exercise,
    required this.draft,
    required this.onTapAr,
    required this.onTapDe,
    super.key,
  });

  final MatchPairsExercise exercise;
  final Draft draft;
  final ValueChanged<int> onTapAr;
  final ValueChanged<int> onTapDe;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final pairs = exercise.pairs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.exMatchTitle, style: Theme.of(context).textTheme.titleLarge),
        SizedBox(height: m.space4),
        for (var row = 0; row < pairs.length; row++)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: m.space2),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _Tile(
                      label: pairs[row].ar,
                      german: false,
                      matched: draft.matched.contains(row),
                      selected: draft.selectedAr == row,
                      wrong: draft.wrongPair?.$1 == row,
                      onTap: () => onTapAr(row),
                    ),
                  ),
                  SizedBox(width: m.space3),
                  Expanded(
                    child: _Tile(
                      label: pairs[exercise.germanOrder[row]].de,
                      german: true,
                      matched: draft.matched.contains(
                        exercise.germanOrder[row],
                      ),
                      selected: draft.selectedDe == exercise.germanOrder[row],
                      wrong: draft.wrongPair?.$2 == exercise.germanOrder[row],
                      onTap: () => onTapDe(exercise.germanOrder[row]),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const new({
    required this.label,
    required this.german,
    required this.matched,
    required this.selected,
    required this.wrong,
    required this.onTap,
  });

  final String label;
  final bool german;
  final bool matched;
  final bool selected;
  final bool wrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final style = Theme.of(context).textTheme.bodyLarge;
    final (Color bg, Color border) = matched
        ? (c.correctSurface, c.correctAccent)
        : selected
        ? (c.brandSoft, c.brand)
        : wrong
        ? (c.rewardSoft, c.reward)
        : (c.card, c.border);
    final shift = wrong && !context.motion.reduced ? m.space1 : 0.0;
    return Semantics(
      button: true,
      selected: selected,
      enabled: !matched,
      child: AnimatedSlide(
        duration: context.motion.tap,
        offset: Offset(shift / 100, 0),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: matched ? null : onTap,
            borderRadius: BorderRadius.circular(m.radiusSmall),
            child: AnimatedContainer(
              duration: context.motion.select,
              constraints: BoxConstraints(minHeight: m.minTouch + m.space2),
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: m.space3,
                vertical: m.space2,
              ),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(m.radiusSmall),
                border: Border.all(color: border, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: german
                        ? GermanText(label, style: style)
                        : Text(label, style: style),
                  ),
                  if (matched)
                    PapoIcon(
                      PapoIcons.check,
                      color: c.correctInk,
                      size: m.space5,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
