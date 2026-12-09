import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/economy_repository.dart';
import 'package:papo/domain/engine/feature_schedule.dart';
import 'package:papo/domain/models/story.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/home/home_view_model.dart';

/// Stories, finished ids, and the packs the learner has fully finished (plus
/// stories opened early with gems, as `early:<id>`).
final FutureProvider<(StorySeries, Set<String>, Set<String>)?> storiesProvider =
    FutureProvider.autoDispose<(StorySeries, Set<String>, Set<String>)?>((
      ref,
    ) async {
      final owned = switch (await ref
          .watch(economyRepositoryProvider)
          .ownedItems()) {
        Ok(:final value) => value,
        Err() => const <String>{},
      };
      final repo = ref.watch(storiesRepositoryProvider);
      final series = await repo.series();
      final done = await repo.finished();
      final packs = await ref.watch(lessonRepositoryProvider).packs();
      final progress = await ref.watch(progressRepositoryProvider).snapshot();
      final finishedPacks = switch ((packs, progress)) {
        (Ok(value: final p), Ok(value: final snap)) => {
          for (final pack in p)
            if (pack.path.every(snap.completedLessonIds.contains)) pack.packId,
        },
        _ => <String>{},
      };
      return switch ((series, done)) {
        (Ok(value: final s), Ok(value: final d)) => (
          s,
          d,
          {
            ...finishedPacks,
            for (final id in owned)
              if (id.startsWith(earlyStoryPrefix))
                'early:${id.substring(earlyStoryPrefix.length)}',
          },
        ),
        _ => null,
      };
    });

/// Server item id prefix for a story opened before its unit (ADR-0020).
const String earlyStoryPrefix = 'story-early:';

/// Stories (P5): chapters of "رحلة Papo لفيينا", each opening free with its
/// unit («المواسم والأحداث»), or earlier for gems if the learner wants
/// («الميزات بالجواهر مش بالأيام»). Leaving a story never loses anything.
class StoriesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final data = ref.watch(storiesProvider);
    return Scaffold(
      appBar: PapoTopBar(title: l.practiceStories, onBack: () => context.pop()),
      body: switch (data) {
        AsyncValue(value: (final s, final done, final finishedPacks)) =>
          ListView(
            padding: EdgeInsetsDirectional.all(m.space4),
            children: [
              Row(
                children: [
                  PapoMascot(size: m.nodeSize, mood: PapoMood.wave),
                  SizedBox(width: m.space3),
                  Expanded(child: Text(s.titleAr, style: text.titleLarge)),
                ],
              ),
              Text(
                s.introAr,
                style: text.bodyMedium?.copyWith(color: c.inkMuted),
              ),
              SizedBox(height: m.space4),
              Text(
                l.storiesChapter1,
                style: text.labelLarge?.copyWith(color: c.brandDeep),
              ),
              SizedBox(height: m.space2),
              for (final st in s.stories) ...[
                _StoryCard(
                  story: st,
                  done: done.contains(st.id),
                  written: st.written,
                  access: FeatureAccess.story(
                    reached:
                        st.unlockAfterPack == null ||
                        finishedPacks.contains(st.unlockAfterPack),
                    ownedEarly: finishedPacks.contains('early:${st.id}'),
                    gems:
                        ref.watch(homeViewModelProvider).value?.progress.gems ??
                        0,
                  ),
                ),
                SizedBox(height: m.space2),
              ],
              SizedBox(height: m.space3),
              PapoCard(
                color: c.rewardSoft,
                borderColor: c.rewardSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.storiesSeasonSoon(s.seasonTitleAr),
                      style: text.titleMedium,
                    ),
                    Text(s.seasonBodyAr, style: text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        AsyncValue(hasValue: true) ||
        AsyncValue(hasError: true) => StateMessage(
          message: failureMessage(l, const ContentCorruptFailure()),
          actionLabel: l.backHome,
          onAction: () => context.pop(),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _StoryCard extends ConsumerWidget {
  const new({
    required this.story,
    required this.done,
    required this.written,
    required this.access,
  });

  final Story story;
  final bool done;
  final bool written;
  final FeatureAccess access;

  int get _unit => int.parse(story.unlockAfterPack!.split('-u').last);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final open = written && access.open;
    final early = written && !access.open;
    final tag = !written
        ? l.storiesSoon
        : early
        ? l.storiesEarlyTag(_unit, access.price)
        : done
        ? l.storiesDoneAgain
        : l.storiesNew;
    return PapoCard(
      color: open ? null : c.locked,
      onTap: open
          ? () => context.push('/stories/${story.id}')
          : early
          ? () => _openEarly(context, ref)
          : null,
      semanticsLabel: '${story.titleDe}، ${story.titleAr}، $tag',
      child: Row(
        children: [
          IconTile(
            open ? PapoIcons.stories : PapoIcons.lock,
            tint: open
                ? (done ? PapoTint.correct : PapoTint.reward)
                : PapoTint.neutral,
          ),
          SizedBox(width: context.metrics.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GermanText(story.titleDe, style: text.titleMedium),
                Text(
                  l.storiesMinutes(story.titleAr, story.minutes),
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Flexible(
            child: PapoTag(
              label: tag,
              background: open
                  ? (done ? c.correctSurface : c.brandSoft)
                  : c.card,
              foreground: open
                  ? (done ? c.correctInk : c.brandText)
                  : c.lockedInk,
            ),
          ),
        ],
      ),
    );
  }

  /// «الطريقة الصح هي الافتراضية»: says why it waits for its unit, then the
  /// fixed price; never random, confirmed before any gem is taken.
  Future<void> _openEarly(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final canPay = access.reason == AccessReason.canPay;
    final next = canPay
        ? l.shopConfirmBody(access.price, access.gems - access.price)
        : l.gateMissing(access.missing, access.lessonsToEarn);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.storiesEarlyTitle(_unit)),
        content: Text('${l.storiesEarlyBody(_unit)}\n$next'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.shopNotNow),
          ),
          if (canPay)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l.storiesEarlyOpen(access.price)),
            ),
        ],
      ),
    );
    if (!(ok ?? false) || !context.mounted) return;
    final r = await ref
        .read(economyRepositoryProvider)
        .buy(
          ShopItem(
            id: '$earlyStoryPrefix${story.id}',
            nameAr: story.titleAr,
            detailAr: '',
            price: access.price,
            kind: ShopItemKind.story,
          ),
        );
    if (!context.mounted) return;
    switch (r) {
      case Ok():
        ref.invalidate(storiesProvider);
      case Err(:final failure):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(l, failure))));
    }
  }
}
