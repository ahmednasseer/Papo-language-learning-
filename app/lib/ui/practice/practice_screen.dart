import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/practice/practice_view_model.dart';

/// Tab 2 "تدريب" (P3): smart review first, then every other way to practise.
/// Features open step by step in the first two weeks, calmly («المميزات
/// بالتدريج»).
class PracticeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final m = context.metrics;
    final state = ref.watch(practiceViewModelProvider);
    return SafeArea(
      child: switch (state) {
        AsyncValue(:final Object error) => StateMessage(
          message: failureMessage(
            l10n,
            error is PracticeLoadError
                ? error.failure
                : const UnexpectedFailure(),
          ),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(practiceViewModelProvider),
        ),
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: () => ref.refresh(practiceViewModelProvider.future),
          child: ListView(
            padding: EdgeInsetsDirectional.all(m.space4),
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.tabPractice,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              SizedBox(height: m.space3),
              _SmartReview(state: value),
              SizedBox(height: m.space4),
              ..._rows(context, value, l10n),
            ],
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }

  List<Widget> _rows(
    BuildContext context,
    PracticeUiState s,
    AppLocalizations l,
  ) {
    final m = context.metrics;
    final rows = <Widget>[
      NavRow(
        icon: PapoIcons.replay,
        tint: PapoTint.wrong,
        title: l.practiceMistakes,
        detail: l.practiceMistakesCount(s.mistakes),
        onTap: () => context.push('/mistakes'),
      ),
      NavRow(
        icon: PapoIcons.book,
        tint: PapoTint.gem,
        title: l.practiceDictionary,
        detail: l.practiceDictionaryCount(s.knownWords),
        onTap: () => context.push('/dictionary'),
      ),
      NavRow(
        icon: PapoIcons.grammar,
        title: l.grammarMine,
        detail: l.practiceGrammarCount(s.grammarCards, s.grammarDue),
        onTap: () => context.push('/grammar'),
      ),
      NavRow(
        icon: PapoIcons.headphones,
        tint: PapoTint.correct,
        title: l.practiceListening,
        detail: l.practiceListeningSub,
        onTap: () => context.push('/lesson/listen'),
      ),
      NavRow(
        icon: PapoIcons.stories,
        title: l.practiceStories,
        detail: l.practiceStoriesSub,
        onTap: () => context.push('/stories'),
      ),
      NavRow(
        icon: PapoIcons.goethe,
        tint: PapoTint.reward,
        title: l.practiceGoethe,
        detail: l.practiceGoetheSub,
        onTap: () => context.push('/goethe'),
      ),
      NavRow(
        icon: PapoIcons.trophy,
        tint: PapoTint.reward,
        title: l.practiceChallenges,
        detail: l.practiceChallengesSub(
          s.challenges.where((c) => !c.done).length,
        ),
        onTap: () => context.push('/challenges'),
      ),
    ];
    return [
      for (final r in rows) ...[r, SizedBox(height: m.space3)],
    ];
  }
}

class _SmartReview extends StatelessWidget {
  const new({required this.state});

  final PracticeUiState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final due = state.dueWords;
    return PapoCard(
      color: c.brand,
      borderColor: c.brandDeep,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.practiceSmartTitle((due / 2).ceil().clamp(2, 10)),
            style: text.titleLarge?.copyWith(color: c.onBrand),
          ),
          SizedBox(height: m.space1),
          Text(
            due == 0 ? l.practiceNothingDue : l.practiceSmartBody(due),
            style: text.bodyMedium?.copyWith(color: c.onBrand),
          ),
          SizedBox(height: m.space3),
          PapoButton(
            label: due == 0 ? l.practiceNextLesson : l.practiceStart,
            tone: PapoButtonTone.quiet,
            onPressed: () => due == 0
                ? context.go('/learn')
                : context.push('/lesson/review'),
          ),
        ],
      ),
    );
  }
}
