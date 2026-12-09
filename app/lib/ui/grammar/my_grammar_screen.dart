import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/grammar/my_grammar_view_model.dart';

/// «قواعدي» (P12): every grammar point is a card with its own review date
/// and mastery per part («كارت لكل قاعدة», «نموذج الذاكرة FSRS», «إمتى المهارة
/// تبقى متقنة»).
class MyGrammarScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final m = context.metrics;
    final state = ref.watch(myGrammarViewModelProvider);
    return Scaffold(
      appBar: PapoTopBar(title: l10n.grammarMine, onBack: () => context.pop()),
      body: switch (state) {
        AsyncValue(:final Object error) => StateMessage(
          message: failureMessage(
            l10n,
            error is MyGrammarError ? error.failure : const UnexpectedFailure(),
          ),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(myGrammarViewModelProvider),
        ),
        AsyncValue(:final value?) => ListView(
          padding: EdgeInsetsDirectional.all(m.space4),
          children: [
            Text(
              l10n.grammarMineIntro,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.colors.inkMuted),
            ),
            SizedBox(height: m.space3),
            for (final card in value) ...[
              _GrammarCardTile(view: card),
              SizedBox(height: m.space3),
            ],
          ],
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _GrammarCardTile extends StatelessWidget {
  const new({required this.view});

  final GrammarCardView view;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final p = view.progress;
    final locked = p.status == CardStatus.locked;
    final (String tag, Color bg, Color fg) = switch (p.status) {
      CardStatus.learnedToday => (
        l10n.grammarLearnedToday,
        c.brandSoft,
        c.brandDeep,
      ),
      CardStatus.learning => (l10n.grammarLearning, c.brandSoft, c.brandDeep),
      CardStatus.due => (l10n.grammarDue, c.rewardSoft, c.rewardDeep),
      CardStatus.mastered => (
        l10n.grammarMastered,
        c.correctSurface,
        c.correctInk,
      ),
      CardStatus.locked => (
        view.card.lessonId == null
            ? l10n.grammarInUnit(view.card.unit)
            : l10n.grammarNotYet,
        c.locked,
        c.lockedInk,
      ),
    };
    final days = p.dueAt?.difference(DateTime.now()).inDays;
    final when = switch (p.status) {
      CardStatus.locked => l10n.grammarNotOpen,
      CardStatus.due => l10n.grammarReviewToday,
      _ => l10n.grammarReviewIn((days ?? 0) < 1 ? 1 : days!),
    };
    final parts = [
      (GrammarPart.form, l10n.grammarPartForm),
      (GrammarPart.meaning, l10n.grammarPartMeaning),
      (GrammarPart.use, l10n.grammarPartUse),
    ];
    return PapoCard(
      color: locked ? c.locked : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: m.space2,
            runSpacing: m.space1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GermanText(view.card.de, style: text.titleLarge),
              PapoTag(label: tag, background: bg, foreground: fg),
            ],
          ),
          Text(view.card.ar, style: text.bodyLarge),
          SizedBox(height: m.space2),
          Wrap(
            spacing: m.space2,
            runSpacing: m.space1,
            children: [
              for (final (part, label) in parts)
                PapoTag(
                  label: label,
                  icon: view.partsDone.contains(part) ? PapoIcons.check : null,
                  background: view.partsDone.contains(part)
                      ? c.correctSurface
                      : c.card,
                  foreground: view.partsDone.contains(part)
                      ? c.correctInk
                      : c.inkMuted,
                ),
            ],
          ),
          SizedBox(height: m.space2),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: m.space2,
            children: [
              Text(when, style: text.bodySmall?.copyWith(color: c.inkMuted)),
              if (view.card.lessonId case final id?
                  when p.status == CardStatus.due ||
                      locked && view.card.unit == 1)
                TextButton(
                  onPressed: () => context.push('/lesson/$id'),
                  child: Text(
                    p.status == CardStatus.due
                        ? l10n.grammarReviewNow
                        : l10n.grammarStart,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
