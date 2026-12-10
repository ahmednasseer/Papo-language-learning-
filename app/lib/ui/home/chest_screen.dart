import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/shop/streak_screen.dart';

/// Whether this unit's chest was claimed (the map shows it open).
final FutureProviderFamily<bool, String> chestClaimedProvider = FutureProvider
    .autoDispose
    .family<bool, String>((ref, id) async {
      final r = await ref.watch(economyRepositoryProvider).chestClaimed(id);
      return r is Ok<bool> && r.value;
    });

/// How far the chest moment is.
enum ChestPhase { closed, opening, opened }

/// The unit chest (design ChestPlay), opened from the chest on the map only
/// («باب واحد لكل صفحة»). What is inside is written before it opens
/// («الصندوق محتواه باين») and never random («ممنوع العشوائية»); only the
/// light and the motion surprise. It opens by learning, never by buying.
class ChestScreen extends ConsumerStatefulWidget {
  const new({required this.packId, super.key});

  final String packId;

  @override
  ConsumerState<ChestScreen> createState() => _ChestScreenState();
}

class _ChestScreenState extends ConsumerState<ChestScreen> {
  ChestPhase _phase = ChestPhase.closed;
  Timer? _reveal;

  @override
  void dispose() {
    _reveal?.cancel();
    super.dispose();
  }

  Future<void> _open(HomeUnit unit) async {
    if (_phase != ChestPhase.closed) return;
    final chest = unit.chest!;
    final r = await ref
        .read(economyRepositoryProvider)
        .claimChest(
          packId: widget.packId,
          gems: chest.gems,
          freezes: chest.freezes,
        );
    if (r is! Ok<void> || !mounted) return;
    PapoHaptics.correct();
    final reduced = context.motion.reduced;
    setState(() => _phase = reduced ? ChestPhase.opened : ChestPhase.opening);
    ref
      ..invalidate(streakStateProvider)
      ..invalidate(chestClaimedProvider(widget.packId));
    // The lid pops at 0.7 s and the gems fly until 1.4 s; then the list.
    _reveal = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _phase = ChestPhase.opened);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final home = ref.watch(homeViewModelProvider).value;
    final unit = home?.units
        .where((u) => u.packId == widget.packId)
        .firstOrNull;
    final claimed =
        ref.watch(chestClaimedProvider(widget.packId)).value ?? false;
    return Scaffold(
      backgroundColor: c.chestSky,
      body: SafeArea(
        child: unit?.chest == null
            ? const SizedBox.shrink()
            : _ChestBody(
                unit: unit!,
                phase: _phase,
                claimedBefore: claimed && _phase == ChestPhase.closed,
                onOpen: () => _open(unit),
                onClose: () => context.pop(),
              ),
      ),
    );
  }
}

class _ChestBody extends StatelessWidget {
  const new({
    required this.unit,
    required this.phase,
    required this.claimedBefore,
    required this.onOpen,
    required this.onClose,
  });

  final HomeUnit unit;
  final ChestPhase phase;
  final bool claimedBefore;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final chest = unit.chest!;
    final canOpen = unit.chestReady && !claimedBefore;
    final opened = phase == ChestPhase.opened;
    final title = opened ? l10n.chestWon : l10n.chestTitle(unit.number);
    final String line;
    if (claimedBefore) {
      line = l10n.chestAlreadyOpened;
    } else if (!unit.chestReady) {
      line = l10n.chestNotReady(unit.chestAt);
    } else {
      line = opened ? l10n.chestKnownNote : l10n.chestYouWillGet;
    }
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: text.headlineMedium?.copyWith(color: c.onBrand),
          ),
        ),
        SizedBox(height: m.space2),
        Semantics(
          button: canOpen && phase == ChestPhase.closed,
          label: canOpen && phase == ChestPhase.closed
              ? l10n.chestArtLabel
              : null,
          child: GestureDetector(
            onTap: canOpen ? onOpen : null,
            child: Center(
              child: PapoMascot(
                size: m.nodeSizeCurrent * 3.2,
                scene: PapoScene.chest,
                play: phase != ChestPhase.closed || claimedBefore,
              ),
            ),
          ),
        ),
        Text(
          line,
          textAlign: TextAlign.center,
          style: text.titleMedium?.copyWith(color: c.onBrand),
        ),
        SizedBox(height: m.space3),
        Row(
          children: [
            Expanded(
              child: _Prize(
                value: chest.gems,
                unit: l10n.chestGemsUnit,
                count: opened,
              ),
            ),
            SizedBox(width: m.space3),
            Expanded(
              child: _Prize(value: chest.freezes, unit: l10n.chestFreezeUnit),
            ),
          ],
        ),
        SizedBox(height: m.space5),
        if (canOpen && phase == ChestPhase.closed) ...[
          Text(
            l10n.chestTapToOpen,
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(color: c.onBrand),
          ),
          SizedBox(height: m.space3),
          PapoButton(label: l10n.chestOpen, onPressed: onOpen),
        ] else if (phase != ChestPhase.opening)
          PapoButton(
            label: opened ? l10n.chestCollect : l10n.chestBack,
            onPressed: onClose,
          ),
      ],
    );
  }
}

/// One prize card: a big number and what it is. After opening, the gems
/// count up once (0.7 s); with reduced motion the number just shows.
class _Prize extends StatelessWidget {
  const new({required this.value, required this.unit, this.count = false});

  final int value;
  final String unit;
  final bool count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final animate = count && !context.motion.reduced;
    return Semantics(
      container: true,
      label: '$value $unit',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsetsDirectional.all(m.space3),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(m.radiusLarge),
          boxShadow: [
            BoxShadow(color: c.gemSoft, offset: Offset(0, m.cardEdge)),
          ],
        ),
        child: Column(
          children: [
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: animate ? 0 : value, end: value),
              duration: context.motion.screen,
              builder: (context, v, _) => Text(
                '$v',
                style: text.headlineMedium?.copyWith(color: c.gemDeep),
              ),
            ),
            Text(unit, style: text.bodyMedium?.copyWith(color: c.inkMuted)),
          ],
        ),
      ),
    );
  }
}
