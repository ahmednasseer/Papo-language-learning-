import 'package:flutter/material.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/lesson/widgets/papo_says.dart';

/// "ترجم الجملة دي" — build the German sentence from word chips.
/// The answer line runs left-to-right because it is German («اتجاه الواجهة»,
/// «الألماني LTR لوحده»).
class WordBankView extends StatelessWidget {
  const new({
    required this.exercise,
    required this.placed,
    required this.onPlace,
    required this.onRemove,
    super.key,
  });

  final WordBankExercise exercise;
  final List<int> placed;
  final ValueChanged<int>? onPlace;
  final ValueChanged<int>? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.exWordBankTitle, style: text.titleLarge),
        SizedBox(height: m.space3),
        PapoSays(line: exercise.promptAr, german: false),
        SizedBox(height: m.space4),
        Container(
          constraints: BoxConstraints(minHeight: m.minTouch * 2),
          padding: EdgeInsetsDirectional.symmetric(vertical: m.space2),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.border, width: 2)),
          ),
          child: placed.isEmpty
              ? Center(
                  child: Text(
                    l10n.exWordBankEmpty,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: c.inkMuted),
                  ),
                )
              : Directionality(
                  textDirection: TextDirection.ltr,
                  child: Wrap(
                    spacing: m.space2,
                    runSpacing: m.space2,
                    children: [
                      for (final (pos, bankIndex) in placed.indexed)
                        WordChip(
                          word: exercise.bank[bankIndex],
                          semanticsLabel: l10n.exWordBankRemove(
                            exercise.bank[bankIndex],
                          ),
                          onTap: onRemove == null
                              ? null
                              : () {
                                  PapoHaptics.select();
                                  onRemove!(pos);
                                },
                        ),
                    ],
                  ),
                ),
        ),
        SizedBox(height: m.space5),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: m.space2,
            runSpacing: m.space2,
            children: [
              for (final (i, word) in exercise.bank.indexed)
                WordChip(
                  word: word,
                  used: placed.contains(i),
                  onTap: onPlace == null || placed.contains(i)
                      ? null
                      : () {
                          PapoHaptics.select();
                          onPlace!(i);
                        },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One German word chip. A used chip keeps its place as an empty slot so the
/// bank does not jump around.
class WordChip extends StatelessWidget {
  const new({
    required this.word,
    required this.onTap,
    this.used = false,
    this.semanticsLabel,
    super.key,
  });

  final String word;
  final bool used;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final chip = AnimatedContainer(
      duration: context.motion.select,
      constraints: BoxConstraints(minHeight: m.minTouch, minWidth: m.minTouch),
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: m.space3,
        vertical: m.space2,
      ),
      decoration: BoxDecoration(
        color: used ? c.locked : c.card,
        borderRadius: BorderRadius.circular(m.radiusSmall),
        border: Border.all(color: c.border, width: 2),
        boxShadow: [
          if (!used) BoxShadow(color: c.border, offset: Offset(0, m.space1)),
        ],
      ),
      child: Opacity(
        opacity: used ? 0 : 1,
        child: Center(
          widthFactor: 1,
          child: GermanText(word, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ),
    );
    if (used) return ExcludeSemantics(child: chip);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticsLabel,
      child: GestureDetector(onTap: onTap, child: chip),
    );
  }
}
