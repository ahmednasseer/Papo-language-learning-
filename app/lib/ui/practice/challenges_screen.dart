import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/league_service.dart';
import 'package:papo/domain/engine/challenges.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/practice/practice_view_model.dart';
import 'package:papo/ui/social/social_screen.dart';

final FutureProvider<Result<LeagueStanding>> _standingProvider =
    FutureProvider.autoDispose<Result<LeagueStanding>>(
      (ref) => ref.watch(leagueServiceProvider).standing(),
    );

/// Challenges and the optional league (P3). Daily challenges are real
/// learning («تحديات بتعلّم»). The league is opt-in, promotion only, and
/// switches off
/// in one tap with nothing lost («الدوري اختياري», «دوري آمن»).
class ChallengesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final practice = ref.watch(practiceViewModelProvider).value;
    final settings = ref.watch(settingsControllerProvider).value;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: PapoTopBar(
          title: l.practiceChallenges,
          onBack: () => context.pop(),
        ),
        body: Column(
          children: [
            TabBar(
              tabs: [
                Tab(text: l.challengesTab),
                Tab(text: l.leagueTab),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ListView(
                    padding: EdgeInsetsDirectional.all(m.space4),
                    children: [
                      SectionTitle(l.challengesToday),
                      SizedBox(height: m.space2),
                      for (final ch
                          in practice?.challenges ?? const <Challenge>[]) ...[
                        _ChallengeTile(challenge: ch),
                        SizedBox(height: m.space2),
                      ],
                      SizedBox(height: m.space3),
                      PapoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l.challengesFriendTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              l.challengesFriendBody,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            SizedBox(height: m.space2),
                            PapoButton(
                              label: l.challengesInvite,
                              tone: PapoButtonTone.quiet,
                              // An action in place, not a second door to
                              // الأصحاب («باب واحد لكل صفحة»).
                              onPressed: () => copyInviteLink(context, ref),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // «الدوري اختياري»: open from day one, off until the
                  // learner joins («الميزات بالجواهر مش بالأيام»).
                  _LeagueTab(on: settings?.leagueOn ?? false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeTile extends StatelessWidget {
  const new({required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final title = switch (challenge.kind) {
      ChallengeKind.finishLesson => l.challengeLesson,
      ChallengeKind.reviewDue => l.challengeReview(challenge.target),
      ChallengeKind.speakSentences => l.challengeSpeak(challenge.target),
    };
    final shown = challenge.progress.clamp(0, challenge.target);
    return PapoCard(
      color: challenge.done ? c.correctSurface : null,
      child: Semantics(
        label: '$title، ${l.challengeProgress(shown, challenge.target)}',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: text.titleMedium)),
                if (challenge.done)
                  PapoTag(
                    label: l.challengeDone(challenge.xp),
                    background: c.card,
                    foreground: c.correctInk,
                    icon: PapoIcons.check,
                  )
                else
                  Text(
                    '+${challenge.xp} XP',
                    style: text.labelLarge?.copyWith(color: c.brandDeep),
                  ),
              ],
            ),
            SizedBox(height: m.space2),
            ClipRRect(
              borderRadius: BorderRadius.circular(m.radiusPill),
              child: LinearProgressIndicator(
                value: shown / challenge.target,
                minHeight: m.space2,
                color: c.correctAccent,
                backgroundColor: c.border,
              ),
            ),
            Text(
              l.challengeProgress(shown, challenge.target),
              style: text.bodySmall?.copyWith(color: c.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeagueTab extends ConsumerWidget {
  const new({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final settings = ref.read(settingsControllerProvider.notifier);
    if (!on) {
      return ListView(
        padding: EdgeInsetsDirectional.all(m.space4),
        children: [
          Text(l.leagueOptional, style: text.titleLarge),
          SizedBox(height: m.space2),
          Text(l.leagueExplain, style: text.bodyLarge),
          SizedBox(height: m.space4),
          PapoButton(
            label: l.leagueJoin,
            onPressed: () async {
              await ref.read(leagueServiceProvider).join();
              await settings.change((s) => s.copyWith(leagueOn: true));
            },
          ),
        ],
      );
    }
    final standing = ref.watch(_standingProvider);
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        switch (standing) {
          AsyncValue(value: Ok(value: final s)) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.tierAr, style: text.titleLarge),
              Text(
                l.leagueGroupLine(s.daysLeft),
                style: text.bodyMedium?.copyWith(color: c.inkMuted),
              ),
              SizedBox(height: m.space3),
              for (final (i, e) in s.entries.indexed)
                ListTile(
                  contentPadding: EdgeInsetsDirectional.zero,
                  tileColor: e.isMe ? c.brandSoft : null,
                  leading: Text('${i + 1}', style: text.titleMedium),
                  title: Text(e.alias),
                  trailing: Text('${e.xp} XP'),
                  subtitle: i < s.promotionSpots
                      ? Text(l.leaguePromotion)
                      : null,
                ),
            ],
          ),
          AsyncValue(value: Err(:final failure)) => Text(
            failureMessage(l, failure),
            style: text.bodyLarge,
          ),
          _ => const SizedBox.shrink(),
        },
        SizedBox(height: m.space4),
        TextButton(
          onPressed: () async {
            await ref.read(leagueServiceProvider).leave();
            await settings.change((s) => s.copyWith(leagueOn: false));
          },
          child: Text(l.leagueLeave),
        ),
      ],
    );
  }
}
