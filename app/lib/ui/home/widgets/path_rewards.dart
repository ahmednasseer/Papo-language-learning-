import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/svga/svga_view.dart';
import 'package:papo/ui/home/widgets/path_node.dart';

/// Where the unit chest stands.
enum ChestState { locked, ready, claimed }

/// The unit chest in the middle of the unit: one more round step on the path.
/// Its reward is fixed and always written above it, never random
/// («ممنوع العشوائية», «الصندوق محتواه باين»). It opens after the lessons
/// before it, by learning only («الجواهر من التعلم أو المتجر»). Ready: the
/// lid wiggles and sparkles (SVGA, «Rive للشخصية وSVGA للأيقونات»).
class ChestNode extends StatelessWidget {
  const new({
    required this.state,
    required this.gems,
    required this.freezes,
    required this.at,
    required this.onOpen,
    super.key,
  });

  final ChestState state;
  final int gems;
  final int freezes;

  /// The lesson after which the chest opens.
  final int at;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final ready = state == ChestState.ready;
    final size = ready ? m.nodeSizeCurrent : m.nodeSize;
    final chestSize = size * 0.6;
    final art = switch (state) {
      ChestState.ready => SvgaIcon(
        'chest_ready',
        fallback: PapoIcons.chest,
        size: chestSize,
      ),
      ChestState.claimed => PapoIcon(PapoIcons.chestOpen, size: chestSize),
      ChestState.locked => PapoIcon(PapoIcons.chest, size: chestSize),
    };
    final label = switch (state) {
      ChestState.ready => l10n.homeChestReady(gems, freezes),
      ChestState.claimed => l10n.homeChestClaimed,
      ChestState.locked => l10n.homeChest(gems, freezes, at),
    };
    return _RewardStep(
      label: label,
      bubble: switch (state) {
        ChestState.ready => l10n.homeChestOpenNow,
        ChestState.claimed => l10n.homeChestClaimed,
        ChestState.locked => l10n.homeChestReward(gems, freezes),
      },
      rewardBubble: ready,
      faded: state == ChestState.claimed,
      size: size,
      face: ready ? c.reward : c.rewardSoft,
      edge: ready ? c.rewardEdge : c.rewardSoftEdge,
      onTap: onOpen,
      child: art,
    );
  }
}

/// The trophy at the end of a unit: won when every lesson is done; the
/// mastery crown follows a review three days later («تاج الإتقان»).
class TrophyNode extends StatelessWidget {
  const new({
    required this.unit,
    required this.won,
    required this.onTap,
    super.key,
  });

  final int unit;
  final bool won;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    return _RewardStep(
      label: l10n.homeTrophy(unit),
      size: m.nodeSize,
      face: won ? c.reward : c.locked,
      edge: won ? c.rewardEdge : c.lockedEdge,
      onTap: onTap,
      child: PapoIcon(
        PapoIcons.trophy,
        color: won ? c.onBrand : c.lockedInk,
        size: m.nodeSize * .42,
      ),
    );
  }
}

/// A round raised step with an optional bubble above it.
class _RewardStep extends StatelessWidget {
  const new({
    required this.label,
    required this.size,
    required this.face,
    required this.edge,
    required this.onTap,
    required this.child,
    this.bubble,
    this.rewardBubble = false,
    this.faded = false,
  });

  final String label;
  final double size;
  final Color face;
  final Color edge;
  final VoidCallback onTap;
  final Widget child;
  final String? bubble;
  final bool rewardBubble;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final node = Opacity(
      opacity: faded ? 0.6 : 1,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: face,
          shape: BoxShape.circle,
          boxShadow: [
            if (!faded) BoxShadow(color: edge, offset: Offset(0, m.nodeEdge)),
          ],
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          PapoHaptics.select();
          onTap();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bubble case final text?) ...[
              PathBubble(text: text, reward: rewardBubble),
              SizedBox(height: m.space1),
            ],
            node,
            SizedBox(height: m.nodeEdge),
          ],
        ),
      ),
    );
  }
}
