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
import 'package:papo/ui/core/widgets/svga/svga_view.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/shop/streak_calendar.dart';

/// The server's streak state; the chest sheet refreshes it after a claim.
final FutureProvider<Result<StreakState>> streakStateProvider =
    FutureProvider.autoDispose<Result<StreakState>>(
      (ref) => ref.watch(economyRepositoryProvider).streak(),
    );

/// «سلسلتي» (P6): calendar and free protection («سلسلة بتسامح», «حماية
/// السلسلة»). One door: حسابي ← سلسلتي («باب واحد لكل صفحة»).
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
          PapoCard(
            color: c.rewardSoft,
            borderColor: c.rewardSoft,
            edgeColor: c.border,
            child: Row(
              children: [
                SvgaIcon(
                  'flame',
                  fallback: PapoIcons.flame,
                  size: m.space6 * 1.5,
                ),
                SizedBox(width: m.space2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.streakDays(home?.progress.streakDays ?? 0),
                        style: text.headlineSmall?.copyWith(
                          color: c.rewardDeep,
                        ),
                      ),
                      Text(
                        l.streakBest(s.best),
                        style: text.bodyMedium?.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
                PapoMascot(size: m.nodeSize, mood: PapoMood.happy),
              ],
            ),
          ),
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
