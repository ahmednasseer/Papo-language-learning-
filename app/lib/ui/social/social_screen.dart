import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/social_service.dart';
import 'package:papo/domain/engine/badges.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/social/social_view_model.dart';
import 'package:qr_flutter/qr_flutter.dart';

final FutureProvider<Result<List<Friend>>> _friendsProvider =
    FutureProvider.autoDispose<Result<List<Friend>>>(
      (ref) => ref.watch(socialServiceProvider).friends(),
    );

/// Friends, badges and notifications (P7). Cooperation first («التعاون أساس»),
/// invite by link or QR only («إضافة الأصحاب بلينك»), stats visible to friends
/// only
/// («السلسلة للأصحاب بس»).
class SocialScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Friends and badges only; notifications live behind the bell in حسابي
    // («باب واحد لكل صفحة»).
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: PapoTopBar(title: l.accountSocial, onBack: () => context.pop()),
        body: Column(
          children: [
            TabBar(
              tabs: [
                Tab(text: l.socialTabFriends),
                Tab(text: l.socialTabBadges),
              ],
            ),
            const Expanded(
              child: TabBarView(children: [_FriendsTab(), _BadgesTab()]),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendsTab extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final friends = ref.watch(_friendsProvider);
    final social = ref.read(socialServiceProvider);
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        Text(l.socialHeadline, style: text.titleLarge),
        Text(
          l.socialInviteHint,
          style: text.bodyMedium?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space3),
        Row(
          children: [
            Expanded(
              child: PapoButton(
                label: l.socialCopyLink,
                onPressed: () => copyInviteLink(context, ref),
              ),
            ),
            SizedBox(width: m.space2),
            Expanded(
              child: PapoButton(
                label: l.socialShowQr,
                tone: PapoButtonTone.quiet,
                onPressed: () async {
                  final r = await social.inviteLink();
                  if (!context.mounted) return;
                  switch (r) {
                    case Ok(:final value):
                      await showPapoSheet<void>(
                        context,
                        builder: (_) => Center(
                          child: Semantics(
                            label: l.socialQrLabel,
                            child: QrImageView(
                              data: '$value',
                              size: m.nodeSizeCurrent * 3,
                              backgroundColor: c.card,
                            ),
                          ),
                        ),
                      );
                    case Err(:final failure):
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(failureMessage(l, failure))),
                      );
                  }
                },
              ),
            ),
          ],
        ),
        SizedBox(height: m.space4),
        switch (friends) {
          AsyncValue(value: Ok(value: final list)) when list.isEmpty => Text(
            l.socialNoFriends,
            style: text.bodyLarge,
          ),
          AsyncValue(value: Ok(value: final list)) => Column(
            children: [
              for (final f in list)
                ListTile(
                  contentPadding: EdgeInsetsDirectional.zero,
                  title: Text(f.alias),
                  subtitle: Text(l.socialFriendLine(f.streak, f.weekXp)),
                  trailing: Wrap(
                    children: [
                      IconButton(
                        tooltip: l.socialCheer,
                        onPressed: () => social.cheer(f.id),
                        icon: const PapoIcon(PapoIcons.party),
                      ),
                      IconButton(
                        tooltip: l.socialChat,
                        onPressed: () => context.push('/chat/${f.id}'),
                        icon: const PapoIcon(PapoIcons.chat),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          AsyncValue(value: Err(:final failure)) => PapoCard(
            color: c.brandSoft,
            borderColor: c.brandSoft,
            child: Text(failureMessage(l, failure), style: text.bodyMedium),
          ),
          _ => const SizedBox.shrink(),
        },
      ],
    );
  }
}

class _BadgesTab extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(socialViewModelProvider).value;
    if (state == null) return const SizedBox.shrink();
    String name(BadgeKind k) => switch (k) {
      BadgeKind.firstLesson => l.badgeFirstLesson,
      BadgeKind.firstWords => l.badgeFirstWords,
      BadgeKind.firstSpeaking => l.badgeFirstSpeaking,
      BadgeKind.streak7 => l.badgeStreak7,
      BadgeKind.streak30 => l.badgeStreak30,
      BadgeKind.words50 => l.badgeWords50,
      BadgeKind.unitDone => l.badgeUnitDone,
      BadgeKind.grammarMastered => l.badgeGrammar,
    };
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        Text(
          l.socialBadgesHint,
          style: text.bodyMedium?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space3),
        for (final b in state.badges)
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            leading: PapoIcon(
              b.earned ? PapoIcons.medal : PapoIcons.lock,
              color: b.earned ? c.reward : c.inkMuted,
            ),
            title: Text(name(b.kind), style: text.bodyLarge),
            subtitle: Text(
              b.earned
                  ? l.badgeEarned
                  : l.challengeProgress(
                      b.progress.clamp(0, b.target),
                      b.target,
                    ),
            ),
          ),
      ],
    );
  }
}

/// The notification centre (C-Notification): only useful things, and an
/// honest empty state.
class NoticesList extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(socialViewModelProvider).value;
    final notices = state?.notices ?? const <InAppNotice>[];
    if (notices.isEmpty) {
      return Padding(
        padding: EdgeInsetsDirectional.all(m.space5),
        child: Column(
          children: [
            Text(l.noticesEmpty, style: text.titleMedium),
            Text(l.noticesEmptyBody, style: text.bodyMedium),
            SizedBox(height: m.space3),
            PapoButton(
              label: l.practiceNextLesson,
              onPressed: () => context.go('/learn'),
            ),
          ],
        ),
      );
    }
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        for (final n in notices)
          switch (n.kind) {
            NoticeKind.chestReady => NavRow(
              icon: PapoIcons.chest,
              title: l.noticeChest,
              // «باب واحد لكل صفحة»: the notice leads to the chest's one
              // door, the path.
              onTap: () => context.go('/learn'),
            ),
            NoticeKind.wordsFading => NavRow(
              icon: PapoIcons.replay,
              title: l.ntfDueWords(n.count),
              onTap: () => context.push('/lesson/review'),
            ),
            NoticeKind.grammarDue => NavRow(
              icon: PapoIcons.grammar,
              title: l.noticeGrammarDue,
              onTap: () => context.go('/practice'),
            ),
            NoticeKind.wordOfDay => ListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              leading: PapoIcon(PapoIcons.sun, color: context.colors.reward),
              title: Text(l.noticeWordOfDay),
              subtitle: Row(children: [GermanText(n.de), Text(' = ${n.ar}')]),
            ),
          },
      ],
    );
  }
}

/// Copies the invite link («إضافة الأصحاب بلينك»). Used here and by the
/// friend challenge, as an action in place («باب واحد لكل صفحة»).
Future<void> copyInviteLink(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final r = await ref.read(socialServiceProvider).inviteLink();
  if (!context.mounted) return;
  switch (r) {
    case Ok(:final value):
      await Clipboard.setData(ClipboardData(text: '$value'));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.socialCopied)));
      }
    case Err(:final failure):
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failureMessage(l, failure))));
  }
}
