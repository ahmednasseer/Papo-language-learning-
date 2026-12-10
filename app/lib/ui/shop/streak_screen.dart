import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/economy_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/shop/streak_calendar.dart';
import 'package:papo/ui/shop/streak_week.dart';

/// The server's streak state; the chest sheet refreshes it after a claim.
final FutureProvider<Result<StreakState>> streakStateProvider =
    FutureProvider.autoDispose<Result<StreakState>>(
      (ref) => ref.watch(economyRepositoryProvider).streak(),
    );

/// «سلسلتي» (P6): the lit flame and the count, this week, the next goal, the
/// month and free protection («سلسلة بتسامح», «حماية السلسلة»). One door:
/// حسابي ← سلسلتي («باب واحد لكل صفحة»). Goals are milestones to look
/// forward to, never a loss to fear («ممنوع العداد وبيع حماية السلسلة»).
class StreakScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: PapoTopBar(
      title: AppLocalizations.of(context).streakTitle,
      onBack: () => context.pop(),
    ),
    body: const _StreakBody(),
  );
}

class _StreakBody extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final streak = ref.watch(streakStateProvider);
    final home = ref.watch(homeViewModelProvider).value;
    final settings = ref.watch(settingsControllerProvider).value;
    final ctrl = ref.read(settingsControllerProvider.notifier);
    return switch (streak) {
      AsyncValue(value: Err(:final failure)) => Center(
        child: Text(failureMessage(l, failure)),
      ),
      AsyncValue(value: Ok(value: final s)) => ListView(
        padding: EdgeInsetsDirectional.all(m.space4),
        children: [
          _StreakHero(days: home?.progress.streakDays ?? 0, best: s.best),
          SizedBox(height: m.space4),
          SectionTitle(l.streakWeekTitle),
          SizedBox(height: m.space2),
          StreakWeek(studied: s.studiedDays, today: DateTime.now()),
          SizedBox(height: m.space4),
          _StreakGoal(days: home?.progress.streakDays ?? 0),
          if ((home?.progress.streakDays ?? 0) == 0 &&
              s.studiedDays.isNotEmpty) ...[
            SizedBox(height: m.space2),
            // «سلسلة بتسامح»: a fresh start, never a loss message.
            PapoCard(
              color: c.brandSoft,
              borderColor: c.brandSoft,
              child: Text(l.streakFreshStart, style: text.bodyMedium),
            ),
          ],
          SizedBox(height: m.space4),
          StreakCalendar(studied: s.studiedDays, month: DateTime.now()),
          SizedBox(height: m.space4),
          SectionTitle(l.streakProtectFree),
          SizedBox(height: m.space2),
          PapoCard(
            child: Row(
              children: [
                const IconTile(PapoIcons.freeze, tint: PapoTint.gem),
                SizedBox(width: m.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.streakFreezes(s.freezes), style: text.titleMedium),
                      Text(
                        l.streakFreezesBody,
                        style: text.bodySmall?.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ToggleRow(
            title: l.streakWeekend,
            subtitle: l.streakWeekendBody,
            value: settings?.weekendProtection ?? true,
            onChanged: (v) =>
                ctrl.change((x) => x.copyWith(weekendProtection: v)),
          ),
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(l.streakRepair, style: text.bodyLarge),
            subtitle: Text(l.streakRepairBody),
            trailing: PapoTag(
              label: s.repairUsedThisMonth
                  ? l.streakRepairUsed
                  : l.streakRepairAvailable,
              background: s.repairUsedThisMonth ? c.locked : c.correctSurface,
              foreground: s.repairUsedThisMonth ? c.lockedInk : c.correctInk,
            ),
          ),
          ToggleRow(
            title: l.streakVacation,
            subtitle: l.streakVacationBody(s.vacationDaysLeft),
            value: settings?.vacationMode ?? false,
            onChanged: s.vacationDaysLeft <= 0
                ? null
                : (v) => ctrl.change((x) => x.copyWith(vacationMode: v)),
          ),
          SizedBox(height: m.space3),
          // «حماية السلسلة»: a real off switch for the streak and its
          // reminders.
          ToggleRow(
            title: l.streakPause,
            subtitle: l.streakPauseBody,
            value: settings?.streakPaused ?? false,
            onChanged: (v) => ctrl.change((x) => x.copyWith(streakPaused: v)),
          ),
        ],
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

/// The hero: Papo hugging the lit flame, the day count, the best streak.
class _StreakHero extends StatelessWidget {
  const new({required this.days, required this.best});

  final int days;
  final int best;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsetsDirectional.all(m.space4),
      decoration: BoxDecoration(
        color: c.rewardSoft,
        borderRadius: BorderRadius.circular(m.radiusLarge),
        boxShadow: [
          BoxShadow(color: c.rewardSoftEdge, offset: Offset(0, m.cardEdge)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$days',
                    style: text.displayMedium?.copyWith(color: c.rewardDeep),
                  ),
                  Text(
                    l.streakDays(days),
                    style: text.titleMedium?.copyWith(color: c.rewardDeep),
                  ),
                  SizedBox(height: m.space1),
                  Text(
                    l.streakHeroBest(best),
                    style: text.bodyMedium?.copyWith(color: c.rewardDeep),
                  ),
                ],
              ),
            ),
          ),
          PapoMascot(
            size: m.nodeSizeCurrent * 1.6,
            scene: PapoScene.flame,
            play: days > 0,
          ),
        ],
      ),
    );
  }
}

/// The next streak goal (7, 14, 30, 50, 100, 180, 365 days) as a bar.
class _StreakGoal extends StatelessWidget {
  const new({required this.days});

  final int days;

  static const goals = [7, 14, 30, 50, 100, 180, 365];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final goal = goals.firstWhere((g) => g > days, orElse: () => days + 1);
    return PapoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.streakGoalTitle, style: text.titleMedium)),
              Text(
                l.streakGoalProgress(days, goal),
                style: text.labelLarge?.copyWith(color: c.rewardDeep),
              ),
            ],
          ),
          SizedBox(height: m.space2),
          // The line above says it in words; the bar is decoration.
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(m.radiusPill),
              child: LinearProgressIndicator(
                value: days / goal,
                minHeight: m.space3,
                color: c.reward,
                backgroundColor: c.locked,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
