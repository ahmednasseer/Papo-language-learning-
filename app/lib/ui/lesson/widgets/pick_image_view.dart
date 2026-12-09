import 'package:flutter/material.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/content_image.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// "اختار الصورة الصح" — 2×2 picture cards (P2 design).
class PickImageView extends StatelessWidget {
  const new({
    required this.exercise,
    required this.selectedId,
    required this.onSelect,
    required this.onPlay,
    super.key,
  });

  final PickImageExercise exercise;
  final VoidCallback onPlay;
  final String? selectedId;

  /// `null` while feedback is showing: choices are frozen.
  final ValueChanged<String>? onSelect;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final options = exercise.options;
    final rows = <List<ImageOption>>[
      for (var i = 0; i < options.length; i += 2)
        options.sublist(i, i + 2 > options.length ? options.length : i + 2),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).exPickImageTitle,
          style: text.titleLarge,
        ),
        SizedBox(height: m.space3),
        Row(
          children: [
            IconButton(
              onPressed: onPlay,
              tooltip: AppLocalizations.of(context).exListenPlay,
              icon: PapoIcon(PapoIcons.speaker, color: context.colors.brand),
            ),
            Flexible(
              child: GermanText(exercise.promptDe, style: text.headlineSmall),
            ),
          ],
        ),
        SizedBox(height: m.space4),
        for (final row in rows)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: m.space3),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, option) in row.indexed) ...[
                    if (i > 0) SizedBox(width: m.space3),
                    Expanded(
                      child: _ImageCard(
                        option: option,
                        selected: option.id == selectedId,
                        onTap: onSelect == null
                            ? null
                            : () {
                                PapoHaptics.select();
                                onSelect!(option.id);
                              },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ImageCard extends StatelessWidget {
  const new({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final ImageOption option;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: option.labelAr,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: context.motion.select,
          padding: EdgeInsetsDirectional.all(m.space3),
          decoration: BoxDecoration(
            color: selected ? c.brandSoft : c.card,
            borderRadius: BorderRadius.circular(m.radiusLarge),
            border: Border.all(color: selected ? c.brand : c.border, width: 2),
            boxShadow: [
              BoxShadow(
                color: selected ? c.brand : c.border,
                offset: Offset(0, m.buttonEdge),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ContentImage(path: option.asset, size: m.nodeSize),
              SizedBox(height: m.space2),
              Text(
                option.labelAr,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
