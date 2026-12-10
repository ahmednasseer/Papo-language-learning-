import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/content/content_download.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/home_widget_sync.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/home/widgets/chest_sheet.dart';
import 'package:papo/ui/home/widgets/path_node.dart';
import 'package:papo/ui/home/widgets/stats_bar.dart';
import 'package:papo/ui/home/widgets/welcome_back_shown.dart';

/// Tab 1, home (P2): counters, unit card, lesson path, grammar card, next
/// unit. One main action: the current lesson («إجراء رئيسي واحد»).
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final l10n = AppLocalizations.of(context);
    ref.listen(homeViewModelProvider, (_, next) {
      final days = next.value?.progress.streakDays;
      // The home-screen widget shows the same streak (AUDIT journey 16).
      if (days != null) unawaited(syncHomeWidget(ref, l10n, days));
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

class _HomeBody extends ConsumerWidget {
  const new({required this.state});

  final HomeUiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final pack = state.pack;
    final grammarId = pack.grammarLessonId;
    final claimed = ref.watch(chestClaimedProvider(pack.packId)).value ?? false;
    final chest = !state.chestOpen
        ? ChestState.locked
        : claimed
        ? ChestState.claimed
        : ChestState.ready;
    return Column(
      children: [
        StatsBar(progress: state.progress),
        Expanded(
          child: ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
              m.space4,
              m.space4,
              m.space4,
              m.space6,
            ),
            children: [
              _UnitCard(state: state),
              SizedBox(height: m.space4),
              LessonPath(
                nodes: state.nodes,
                onStart: (node) {
                  if (node.lessonId case final id?) {
                    unawaited(context.push('/lesson/$id'));
                  }
                },
                onLocked: (node) => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        node.status == NodeStatus.soon
                            ? l10n.homeNodeSoonHint
                            : l10n.homeNodeLockedHint,
                      ),
                    ),
                  ),
                mascot: PapoMascot(
                  size: m.nodeSizeCurrent * 1.15,
                  mood: state.todayMinutes > 0 ? PapoMood.happy : PapoMood.wave,
                ),
                chest: ChestNode(
                  state: chest,
                  gems: pack.chest.gems,
                  freezes: pack.chest.freezes,
                  done: state.lessonsDone,
                  total: state.nodes.length,
                  onOpen: () => chest == ChestState.locked
                      ? ScaffoldMessenger.of(context)
                            .showSnackBar(
                              SnackBar(content: Text(l10n.homeChestLockedHint)),
                            )
                            .closed
                            .ignore()
                      : unawaited(showChestSheet(context)),
                ),
              ),
              SizedBox(height: m.space4),
              if (grammarId != null && pack.lessons[grammarId] != null)
                _GrammarCard(
                  title: pack.lessons[grammarId]!.titleDe,
                  minutes: pack.lessons[grammarId]!.minutes,
                  done: state.grammarDone,
                  onTap: () => context.push('/lesson/$grammarId'),
                ),
              if (pack.next case final next?) ...[
                SizedBox(height: m.space4),
                _NextUnitCard(
                  label: l10n.homeUnitLabel(next.unit, pack.level),
                  titleAr: next.titleAr,
                  titleDe: next.titleDe,
                  open: state.chestOpen,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _UnitCard extends StatelessWidget {
  const new({required this.state});

  final HomeUiState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final pack = state.pack;
    final done = state.lessonsDone;
    final percent = state.levelPercent;
    final levelLine = percent < 1
        ? l10n.homeLevelUnderOne(pack.level)
        : l10n.homeLevelPercent(percent.floor(), pack.level);
    final todayLine = l10n.homeTodayMinutes(
      state.todayMinutes,
      state.goalMinutes,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.brand,
        // Design: 18 corners, compact lines, the guide button centred.
        borderRadius: BorderRadius.circular(m.radiusCard),
        boxShadow: [
          BoxShadow(color: c.brandDeep, offset: Offset(0, m.cardEdge)),
        ],
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.all(m.space4),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                container: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.homeUnitLabel(pack.unit, pack.level)} · '
                      '${l10n.homeLessonsDone(done, state.nodes.length)}',
                      style: text.labelMedium?.copyWith(color: c.onBrand),
                    ),
                    Text(
                      pack.titleAr,
                      style: text.titleLarge?.copyWith(
                        color: c.onBrand,
                        height: 1.3,
                      ),
                    ),
                    GermanText(
                      pack.titleDe,
                      style: text.bodyMedium?.copyWith(
                        color: c.onBrand,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: m.space1),
                    Text(
                      '$levelLine · $todayLine',
                      style: text.labelMedium?.copyWith(
                        color: c.onBrand,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: m.space2),
            IconButton(
              onPressed: () => context.push('/guide/${pack.packId}'),
              tooltip: l10n.homeGuide(pack.unit),
              style: IconButton.styleFrom(
                // Design: a 52 rounded square, not a circle.
                fixedSize: Size.square(m.minTouch + m.space1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(m.radiusSmall),
                ),
                side: BorderSide(color: c.brandRing, width: 2),
                foregroundColor: c.onBrand,
              ),
              icon: const PapoIcon(PapoIcons.book),
            ),
          ],
        ),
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
                  Row(
                    children: [
                      Text(l10n.homeGrammarLabel, style: text.titleMedium),
                      SizedBox(width: m.space1),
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

class _NextUnitCard extends StatelessWidget {
  const new({
    required this.label,
    required this.titleAr,
    required this.titleDe,
    required this.open,
  });

  final String label;
  final String titleAr;
  final String titleDe;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return PapoCard(
      color: c.locked,
      borderColor: c.lockedEdge,
      child: Semantics(
        container: true,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: text.labelMedium?.copyWith(color: c.lockedInk),
                  ),
                  Text(titleAr, style: text.titleMedium),
                  GermanText(
                    titleDe,
                    style: text.bodySmall?.copyWith(color: c.lockedInk),
                  ),
                ],
              ),
            ),
            PapoTag(
              label: open ? l10n.homeNextOpen : l10n.homeNextLocked,
              background: open ? c.correctSurface : c.card,
              foreground: open ? c.correctInk : c.lockedInk,
              icon: open ? PapoIcons.lockOpen : PapoIcons.lock,
            ),
          ],
        ),
      ),
    );
  }
}
