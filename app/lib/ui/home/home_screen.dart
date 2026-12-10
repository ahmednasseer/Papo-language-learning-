import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/content/content_download.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/home/chest_screen.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/home/widgets/path_rewards.dart';
import 'package:papo/ui/home/widgets/stats_bar.dart';
import 'package:papo/ui/home/widgets/unit_map.dart';
import 'package:papo/ui/home/widgets/unit_path.dart';
import 'package:papo/ui/home/widgets/welcome_back_shown.dart';

/// Tab 1, home (P2, design A-Map): counters, then the map of units, each in
/// its own colour with a sticky header, the chest in the middle and the
/// trophy at the end. One main action: the current lesson («إجراء رئيسي
/// واحد»).
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final l10n = AppLocalizations.of(context);
    ref.listen(homeViewModelProvider, (_, next) {
      if (next.value?.welcomeBack != true) return;
      if (ref.read(welcomeBackShownProvider)) return;
      ref.read(welcomeBackShownProvider.notifier).markShown();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) unawaited(context.push('/welcome-back'));
      });
    });
    return SafeArea(
      child: switch (state) {
        // ADR-0012: nothing downloaded yet → the calm download panel.
        AsyncValue(error: HomeLoadError(failure: ContentMissingFailure())) =>
          const ContentDownloadPanel(),
        AsyncValue(:final Object error) => StateMessage(
          message: failureMessage(
            l10n,
            error is HomeLoadError ? error.failure : const UnexpectedFailure(),
          ),
          actionLabel: l10n.retry,
          onAction: () => ref.read(homeViewModelProvider.notifier).reload(),
        ),
        AsyncValue(:final value?) => _HomeBody(state: value),
        // Local data is ready within a frame; no spinner flash («شريط تنزيل
        // حقيقي»).
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _HomeBody extends ConsumerStatefulWidget {
  const new({required this.state});

  final HomeUiState state;

  @override
  ConsumerState<_HomeBody> createState() => _HomeBodyState();
}

/// The map: one section per unit (design A-Map), the current unit with its
/// progress line and grammar card.
class _HomeBodyState extends ConsumerState<_HomeBody> {
  final GlobalKey _currentKey = GlobalKey();

  /// The lesson whose card is open, as (unit, lesson number).
  (int, int)? _open;

  void _hint(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _onNode(HomeUnit unit, HomeNode node) {
    final l10n = AppLocalizations.of(context);
    switch (node.status) {
      case NodeStatus.current || NodeStatus.done:
        final key = (unit.number, node.number);
        setState(() => _open = _open == key ? null : key);
      case NodeStatus.soon:
        _hint(
          unit.packId == null ? l10n.homeUnitSoonHint : l10n.homeNodeSoonHint,
        );
      case NodeStatus.locked:
        _hint(l10n.homeNodeLockedHint);
    }
  }

  void _onChest(HomeUnit unit, ChestState chest) {
    if (chest == ChestState.locked || unit.packId == null) {
      _hint(AppLocalizations.of(context).homeChestLockedHint);
    } else {
      unawaited(context.push('/chest/${unit.packId}'));
    }
  }

  UnitSection _section(HomeUnit unit) {
    final state = widget.state;
    final id = unit.packId;
    final claimed =
        id != null && (ref.watch(chestClaimedProvider(id)).value ?? false);
    final chest = claimed
        ? ChestState.claimed
        : unit.chestReady
        ? ChestState.ready
        : ChestState.locked;
    final l10n = AppLocalizations.of(context);
    final current =
        unit.status == UnitStatus.current || (unit.packId == state.pack.packId);
    return UnitSection(
      unit: unit,
      top: current ? _ProgressLine(state: state) : null,
      body: Column(
        children: [
          UnitPath(
            unit: unit,
            chest: chest,
            xp: state.lessonXp,
            currentKey: current ? _currentKey : null,
            openNode: _open?.$1 == unit.number ? _open?.$2 : null,
            papoMood: state.todayMinutes > 0 ? PapoMood.happy : PapoMood.wave,
            actions: UnitPathActions(
              onNode: (n) => _onNode(unit, n),
              onStart: (n) {
                setState(() => _open = null);
                if (n.lessonId case final id?) {
                  unawaited(context.push('/lesson/$id'));
                }
              },
              onChest: () => _onChest(unit, chest),
              onTrophy: () => _hint(
                unit.done
                    ? l10n.homeTrophyDone(unit.number)
                    : l10n.homeTrophyLocked,
              ),
            ),
          ),
          if (current) ..._grammar(state),
        ],
      ),
    );
  }

  List<Widget> _grammar(HomeUiState state) {
    final pack = state.pack;
    final id = pack.grammarLessonId;
    final lesson = id == null ? null : pack.lessons[id];
    if (id == null || lesson == null) return const [];
    return [
      _GrammarCard(
        title: lesson.titleDe,
        minutes: lesson.minutes,
        done: state.grammarDone,
        onTap: () => context.push('/lesson/$id'),
      ),
      SizedBox(height: context.metrics.space4),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Column(
      children: [
        StatsBar(progress: state.progress),
        Expanded(
          child: UnitMap(
            currentKey: _currentKey,
            sections: [for (final u in state.units) _section(u)],
            onGuide: (u) => context.push('/guide/${u.packId}'),
          ),
        ),
      ],
    );
  }
}

/// The current unit's honest progress: share of A1 and today's minutes
/// against the learner's own goal («محطات قريبة باينة», «بداية ونهاية
/// حلوة»).
class _ProgressLine extends StatelessWidget {
  const new({required this.state});

  final HomeUiState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final percent = state.levelPercent;
    final level = state.pack.level;
    final levelLine = percent < 1
        ? l10n.homeLevelUnderOne(level)
        : l10n.homeLevelPercent(percent.floor(), level);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(m.space4, m.space1, m.space4, 0),
      child: Text(
        '$levelLine · '
        '${l10n.homeTodayMinutes(state.todayMinutes, state.goalMinutes)}',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: c.inkMuted),
      ),
    );
  }
}

class _GrammarCard extends StatelessWidget {
  const new({
    required this.title,
    required this.minutes,
    required this.done,
    required this.onTap,
  });

  final String title;
  final int minutes;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return PapoCard(
      color: c.brandSoft,
      borderColor: c.brandSoft,
      onTap: onTap,
      semanticsLabel: l10n.homeGrammarCard(title, minutes),
      child: ExcludeSemantics(
        child: Row(
          children: [
            Container(
              width: m.minTouch,
              height: m.minTouch,
              decoration: BoxDecoration(
                color: c.brand,
                borderRadius: BorderRadius.circular(m.radiusSmall),
              ),
              alignment: Alignment.center,
              child: GermanText(
                'bin',
                style: text.labelLarge?.copyWith(color: c.onBrand),
              ),
            ),
            SizedBox(width: m.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: m.space1,
                    children: [
                      Text(l10n.homeGrammarLabel, style: text.titleMedium),
                      GermanText(title, style: text.titleMedium),
                    ],
                  ),
                  Text(
                    done ? l10n.homeGrammarDone : l10n.homeGrammarWhy(minutes),
                    style: text.bodySmall?.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
            if (done) PapoIcon(PapoIcons.checkCircle, color: c.correctAccent),
          ],
        ),
      ),
    );
  }
}
