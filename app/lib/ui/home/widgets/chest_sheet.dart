import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/shop/streak_screen.dart';

/// The unit chest, opened from the chest at the end of the path only
/// («باب واحد لكل صفحة»). Its contents are shown before opening
/// («الصندوق محتواه باين») and never random («ممنوع العشوائية»).
Future<void> showChestSheet(BuildContext context) =>
    showPapoSheet<void>(context, builder: (_) => const ChestSheet());

class ChestSheet extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ChestSheet> createState() => _ChestSheetState();
}

class _ChestSheetState extends ConsumerState<ChestSheet> {
  bool _justOpened = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final home = ref.watch(homeViewModelProvider).value;
    if (home == null) return const SizedBox.shrink();
    final pack = home.pack;
    final claimed = ref.watch(chestClaimedProvider(pack.packId)).value ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: PapoMascot(
            size: m.nodeSizeCurrent * 1.4,
            mood: home.chestOpen ? PapoMood.celebrate : PapoMood.idle,
          ),
        ),
        SizedBox(height: m.space4),
        Text(
          home.chestOpen
              ? l.chestUnlocked(pack.unit)
              : l.chestLocked(pack.unit),
          textAlign: TextAlign.center,
          style: text.titleLarge,
        ),
        SizedBox(height: m.space3),
        // «الصندوق محتواه باين»: the contents are always visible, before
        // opening.
        PapoCard(
          color: c.rewardSoft,
          borderColor: c.rewardSoft,
          child: Column(
            children: [
              Text(l.chestInside, style: text.titleMedium),
              Text(l.chestGems(pack.chest.gems), style: text.bodyLarge),
              Text(l.chestFreezes(pack.chest.freezes), style: text.bodyLarge),
            ],
          ),
        ),
        SizedBox(height: m.space4),
        if (claimed || _justOpened)
          Semantics(
            liveRegion: true,
            child: Text(
              l.chestClaimed(pack.unit + 1),
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: c.correctInk),
            ),
          )
        else
          PapoButton(
            label: l.chestClaim,
            onPressed: !home.chestOpen
                ? null
                : () async {
                    final r = await ref
                        .read(economyRepositoryProvider)
                        .claimChest(
                          packId: pack.packId,
                          gems: pack.chest.gems,
                          freezes: pack.chest.freezes,
                        );
                    if (r is Ok<void> && mounted) {
                      PapoHaptics.correct();
                      setState(() => _justOpened = true);
                      ref
                        ..invalidate(streakStateProvider)
                        ..invalidate(chestClaimedProvider(pack.packId));
                    }
                  },
          ),
        SizedBox(height: m.space2),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.guideStart),
        ),
      ],
    );
  }
}

/// Whether this unit's chest was claimed (the path shows it open).
final FutureProviderFamily<bool, String> chestClaimedProvider = FutureProvider
    .autoDispose
    .family<bool, String>((ref, id) async {
      final r = await ref.watch(economyRepositoryProvider).chestClaimed(id);
      return r is Ok<bool> && r.value;
    });
