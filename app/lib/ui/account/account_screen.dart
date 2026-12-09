import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/data/repositories/assessment_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/account/account_view_model.dart';
import 'package:papo/ui/account/share_card.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/onboarding/sign_in_sheet.dart';

/// Tab 5 "حسابي" (P4): honest skill ranges («تقدير CEFR بمدى»), what Papo keeps
/// for the
/// learner and how to take it with them («Papo بيحفظ كلماتك وصوتك»), the
/// monthly summary built
/// on abilities («ملخص الشهر والسنة»), sharing («كروت المشاركة»).
class AccountScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(accountViewModelProvider);
    return SafeArea(
      child: switch (state) {
        AsyncValue(:final Object error) => StateMessage(
          message: failureMessage(
            l,
            error is AccountLoadError
                ? error.failure
                : const UnexpectedFailure(),
          ),
          actionLabel: l.retry,
          onAction: () => ref.invalidate(accountViewModelProvider),
        ),
        AsyncValue(:final value?) => _Body(s: value),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _Body extends ConsumerWidget {
  const new({required this.s});

  final AccountUiState s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final since = s.profile.firstOpen;
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(l.tabMe, style: text.headlineSmall),
              ),
            ),
            IconButton(
              onPressed: () => context.push('/notifications'),
              tooltip: l.notificationsTitle,
              icon: const PapoIcon(PapoIcons.bell),
            ),
            IconButton(
              onPressed: () => context.push('/settings'),
              tooltip: l.settingsTitle,
              icon: const PapoIcon(PapoIcons.settings),
            ),
          ],
        ),
        _ProfileHeader(s: s, since: since),
        SizedBox(height: m.space4),
        SectionTitle(l.accountSkills),
        Text(
          l.accountSkillsNote,
          style: text.bodySmall?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space2),
        if (s.assessment case final a?)
          PapoCard(
            child: Column(
              children: [
                for (final sk in a.skills)
                  ListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    title: GermanText(
                      _skillName(sk.skill),
                      style: text.bodyLarge,
                    ),
                    trailing: Text(
                      sk.low == sk.high ? sk.low : '${sk.low} – ${sk.high}',
                      style: text.titleMedium?.copyWith(color: c.brandText),
                    ),
                  ),
              ],
            ),
          )
        else
          PapoCard(
            onTap: () => context.push('/goethe/placement'),
            semanticsLabel: l.accountMeasureLevel,
            child: Text(l.accountMeasureLevel, style: text.bodyMedium),
          ),
        if (s.canDoAlone.isNotEmpty) ...[
          SizedBox(height: m.space3),
          Text(l.accountCanAlone, style: text.titleMedium),
          for (final line in s.canDoAlone)
            Text('· $line', style: text.bodyMedium),
        ],
        SizedBox(height: m.space4),
        _StatPair(
          first: _Stat(
            icon: PapoIcons.flame,
            value: s.progress.streakDays,
            label: l.accountStatStreak,
          ),
          second: _Stat(
            icon: PapoIcons.bolt,
            value: s.progress.xp,
            label: l.accountStatXp,
          ),
        ),
        _StatPair(
          first: _Stat(
            icon: PapoIcons.mic,
            tint: PapoTint.correct,
            value: s.recordings.length,
            label: l.accountStatRecordings,
          ),
          second: _Stat(
            icon: PapoIcons.book,
            tint: PapoTint.gem,
            value: s.knownWords.length,
            label: l.accountStatWords,
          ),
        ),
        SizedBox(height: m.space4),
        // «باب واحد لكل صفحة»: حسابي is the one door to these pages.
        NavRow(
          icon: PapoIcons.flame,
          tint: PapoTint.reward,
          title: l.streakTitle,
          detail: l.streakDays(s.progress.streakDays),
          onTap: () => context.push('/streak'),
        ),
        NavRow(
          icon: PapoIcons.gem,
          tint: PapoTint.gem,
          title: l.shopTitle,
          detail: l.gemsCount(s.progress.gems),
          onTap: () => context.push('/shop'),
        ),
        NavRow(
          icon: PapoIcons.group,
          title: l.accountSocial,
          detail: l.accountSocialSub,
          onTap: () => context.push('/social'),
        ),
        SizedBox(height: m.space4),
        SectionTitle(l.accountKept),
        NavRow(
          icon: PapoIcons.mic,
          title: l.accountRecordings,
          detail: l.accountRecordingsCount(s.recordings.length),
          onTap: () => context.push('/recordings'),
        ),
        NavRow(
          icon: PapoIcons.export,
          title: l.accountExport,
          onTap: () => ref.read(accountViewModelProvider.notifier).exportAll(),
        ),
        NavRow(
          icon: PapoIcons.calendar,
          title: l.accountMonthly,
          detail: l.accountMonthlySub,
          onTap: () => showShareCard(
            context,
            title: l.accountMonthly,
            lines: [
              l.doneWords(s.knownWords.length),
              l.accountMonthLessons(s.monthLessons),
              ...s.canDoAlone.take(3),
            ],
          ),
        ),
        NavRow(
          icon: PapoIcons.share,
          title: l.accountShare,
          detail: l.accountShareSub,
          onTap: () => showShareCard(
            context,
            title: l.streakDays(s.progress.streakDays),
            lines: [
              l.accountLevelLine(s.profile.goalLevel, s.unit),
              ...s.canDoAlone.take(2),
            ],
          ),
        ),
        SizedBox(height: m.space4),
        PapoCard(
          color: c.inverse,
          borderColor: c.inverse,
          onTap: () => context.push('/plus'),
          semanticsLabel: '${l.plusTitle}. ${l.plusLine}',
          child: ExcludeSemantics(
            child: Row(
              children: [
                PapoIcon(PapoIcons.plusBadge, color: c.onInverse),
                SizedBox(width: m.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.plusTitle,
                        style: text.titleMedium?.copyWith(color: c.onInverse),
                      ),
                      Text(
                        l.plusLine,
                        style: text.bodySmall?.copyWith(color: c.onInverse),
                      ),
                    ],
                  ),
                ),
                PapoIcon(PapoIcons.chevron, color: c.onInverse),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _skillName(Skill s) => switch (s) {
    Skill.hoeren => 'Hören',
    Skill.lesen => 'Lesen',
    Skill.schreiben => 'Schreiben',
    Skill.sprechen => 'Sprechen',
  };
}

class _StatPair extends StatelessWidget {
  const new({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: first),
      SizedBox(width: context.metrics.space2),
      Expanded(child: second),
    ],
  );
}

class _Stat extends StatelessWidget {
  const new({
    required this.icon,
    required this.value,
    required this.label,
    this.tint,
  });

  final PapoIconData icon;
  final PapoTint? tint;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: PapoCard(
        padding: EdgeInsetsDirectional.all(m.space3),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PapoNumbers.format(value),
                    style: text.titleLarge?.copyWith(
                      fontWeight: PapoTypeScale.number.weight,
                    ),
                  ),
                  Text(
                    label,
                    style: text.bodySmall?.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
            if (tint case final t?)
              IconTile(icon, tint: t, size: m.space6 + m.space1)
            else
              PapoIcon(icon, size: m.iconLarge - 4),
          ],
        ),
      ),
    );
  }
}

/// Avatar, name, since when and the level chip (P4-Account).
class _ProfileHeader extends StatelessWidget {
  const new({required this.s, required this.since});

  final AccountUiState s;
  final DateTime? since;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final name = s.user?.email ?? l.accountGuest;
    final initial = name.isEmpty ? '' : name.characters.first.toUpperCase();
    final guest = s.user == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: m.nodeSize,
                height: m.nodeSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.brandSoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.brandRing, width: 3),
                ),
                child: Text(
                  initial,
                  style: text.headlineSmall?.copyWith(color: c.brandText),
                ),
              ),
            ),
            SizedBox(width: m.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: text.titleLarge),
                  if (since case final d?)
                    Text(
                      l.accountSince(
                        '${DateFormat.MMMM('ar').format(d)} ${d.year}',
                      ),
                      style: text.bodySmall,
                    ),
                  SizedBox(height: m.space1),
                  PapoTag(
                    label: l.accountLevelLine(s.profile.goalLevel, s.unit),
                    background: c.brandSoft,
                    foreground: c.brandText,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (guest) ...[
          SizedBox(height: m.space2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => showSignInSheet(context),
              child: Text(l.signInSaveTitle),
            ),
          ),
        ],
      ],
    );
  }
}
