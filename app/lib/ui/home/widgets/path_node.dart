import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/svga/svga_view.dart';
import 'package:papo/ui/home/home_view_model.dart';

/// The lesson path (P2-Learn): round 3D nodes close together on a calm
/// S-curve (no trail between them, as in the design), Papo beside the first
/// bend, and the unit chest at the end. One main action, the current lesson
/// («إجراء رئيسي واحد»). Status is colour, icon and the screen-reader label
/// together, never colour alone («أدوار الألوان»). Every node is 72dp or
/// more («حجم اللمس 48»).
class LessonPath extends StatelessWidget {
  const new({
    required this.nodes,
    required this.chest,
    required this.onStart,
    required this.onLocked,
    this.mascot,
    super.key,
  });

  final List<HomeNode> nodes;

  /// The unit chest, last on the path.
  final Widget chest;
  final ValueChanged<HomeNode> onStart;
  final ValueChanged<HomeNode> onLocked;

  /// Papo, standing beside the first bend (Rive, «Rive للشخصية وSVGA
  /// للأيقونات»).
  final Widget? mascot;

  /// Where item [i] sits, as a fraction of the free half width toward the
  /// end side. From the design (0, 56, 84, 56, 0 px on a 360 screen), then
  /// the curve swings to the other side for longer units.
  static double bend(int i) => 0.66 * math.sin(math.pi * i / 4);

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final count = nodes.length + 1; // + chest
    final rows = <Widget>[];
    for (var i = 0; i < count; i++) {
      // Design: 14px between items; each node already reserves its 6dp edge
      // below it, so 8 more makes the 14.
      if (i > 0) rows.add(SizedBox(height: m.space2));
      final item = i < nodes.length
          ? PathNode(
              node: nodes[i],
              onStart: () => onStart(nodes[i]),
              onLocked: () => onLocked(nodes[i]),
            )
          : chest;
      final aligned = Align(
        alignment: AlignmentDirectional(bend(i), 0),
        child: item,
      );
      rows.add(
        i == 2 && mascot != null
            ? Stack(
                alignment: Alignment.center,
                children: [
                  aligned,
                  Align(
                    alignment: const AlignmentDirectional(-0.92, 0),
                    child: ExcludeSemantics(child: mascot),
                  ),
                ],
              )
            : aligned,
      );
    }
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: m.space2),
      child: Column(children: rows),
    );
  }
}

/// One lesson on the path: a raised round button that presses down under the
/// finger in 80ms («مدد الحركة»: touch 50–100ms), with a selection tick
/// («3 أنماط اهتزاز»).
class PathNode extends StatefulWidget {
  const new({
    required this.node,
    required this.onStart,
    this.onLocked,
    super.key,
  });

  final HomeNode node;
  final VoidCallback? onStart;

  /// A locked lesson says what to do first instead of doing nothing.
  final VoidCallback? onLocked;

  @override
  State<PathNode> createState() => _PathNodeState();
}

class _PathNodeState extends State<PathNode> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final motion = context.motion;
    final l10n = AppLocalizations.of(context);
    final node = widget.node;
    final current = node.status == NodeStatus.current;
    final size = current ? m.nodeSizeCurrent : m.nodeSize;
    final tappable =
        node.status == NodeStatus.current || node.status == NodeStatus.done;

    final (
      Color face,
      Color edge,
      Color ink,
      PapoIconData icon,
    ) = switch (node.status) {
      NodeStatus.done => (c.brand, c.brandDeep, c.onBrand, PapoIcons.check),
      NodeStatus.current => (c.brand, c.brandDeep, c.onBrand, PapoIcons.star),
      NodeStatus.locked => (
        c.locked,
        c.lockedEdge,
        c.lockedInk,
        PapoIcons.lock,
      ),
      NodeStatus.soon => (c.locked, c.lockedEdge, c.lockedInk, PapoIcons.clock),
    };
    final label = switch (node.status) {
      NodeStatus.done => l10n.homeNodeDone(node.number),
      NodeStatus.current => l10n.homeNodeCurrent(node.number),
      NodeStatus.locked => l10n.homeNodeLocked(node.number),
      NodeStatus.soon => l10n.homeNodeSoon(node.number),
    };
    final pressed = _down && tappable;
    // «درجات الارتفاع»: pressed, the edge disappears and the face sinks onto
    // it. The current lesson's face is flat (its ring carries the edge, as
    // in the design), so it only sinks a little.
    final restEdge = current ? 0.0 : m.nodeEdge;
    final drop = !pressed
        ? 0.0
        : current
        ? m.pressedSink
        : m.nodeEdge;
    final faceEdge = pressed ? 0.0 : restEdge;

    final button = SizedBox(
      width: size + (current ? 20 : 0),
      height: size + (current ? 20 : 0) + m.nodeEdge,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // The design's ring around the current lesson: a gap in the page
          // colour, then a soft brand ring with its own edge.
          if (current)
            Container(
              width: size + 20,
              height: size + 20,
              decoration: BoxDecoration(
                color: c.brandRing,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: c.brandRing, offset: Offset(0, m.nodeEdge)),
                ],
              ),
            ),
          if (current)
            Positioned(
              top: 4,
              child: Container(
                width: size + 12,
                height: size + 12,
                decoration: BoxDecoration(
                  color: c.background,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          Positioned(
            top: (current ? 10 : 0) + drop,
            child: AnimatedContainer(
              duration: motion.tap,
              curve: motion.enter,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: face,
                shape: BoxShape.circle,
                boxShadow: [
                  if (faceEdge > 0)
                    BoxShadow(color: edge, offset: Offset(0, faceEdge)),
                ],
              ),
              alignment: Alignment.center,
              child: PapoIcon(
                icon,
                color: ink,
                // Design: check 32 and star 36 read bold; the lock quieter.
                size: size * (tappable ? 0.42 : 0.34),
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: tappable,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: () {
          PapoHaptics.select();
          if (tappable) {
            widget.onStart?.call();
          } else {
            widget.onLocked?.call();
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (current) ...[
              PathBubble(text: l10n.homeNodeStart),
              SizedBox(height: m.space1),
            ],
            button,
          ],
        ),
      ),
    );
  }
}

/// The speech-bubble label above the current lesson and the chest, with a
/// tail pointing down. Pops in once (150ms, «مدد الحركة»); with "reduce
/// motion" it fades.
class PathBubble extends StatelessWidget {
  const new({required this.text, this.reward = false, super.key});

  final String text;

  /// The chest's bubble uses the reward family.
  final bool reward;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final motion = context.motion;
    final fill = reward ? c.rewardSoft : c.card;
    final line = reward ? c.rewardEdge : c.border;
    final ink = reward ? c.rewardDeep : c.brandDeep;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: motion.reduced ? 1 : 0.85, end: 1),
      duration: motion.select,
      curve: Curves.easeOutBack,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: m.nodeSizeCurrent * 2.6),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(m.radiusSmall),
                border: Border.all(color: line, width: 2),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: m.space3,
                  vertical: m.space1,
                ),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: ink),
                ),
              ),
            ),
          ),
          CustomPaint(
            size: Size(m.space4, m.space2),
            painter: _TailPainter(fill: fill, line: line),
          ),
        ],
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  const new({required this.fill, required this.line});

  final Color fill;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, -2)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, -2);
    canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.fill != fill || old.line != line;
}

/// Where the unit chest stands.
enum ChestState { locked, ready, claimed }

/// The unit chest at the end of the path: one more round step, like the
/// design (the unit's progress lives in the unit card, «محطات قريبة باينة»).
/// Its reward is fixed and always written above it, never random
/// («ممنوع العشوائية», «الصندوق محتواه باين»). Ready: the lid wiggles once
/// and sparkles (SVGA, «Rive للشخصية وSVGA للأيقونات»).
class ChestNode extends StatelessWidget {
  const new({
    required this.state,
    required this.gems,
    required this.freezes,
    required this.done,
    required this.total,
    required this.onOpen,
    super.key,
  });

  final ChestState state;
  final int gems;
  final int freezes;

  /// Lessons done out of [total] in this unit.
  final int done;
  final int total;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final ready = state == ChestState.ready;
    // Design: the chest is one more step on the path, the same round 3D
    // node as a lesson (84 when it is the next thing to do, else 72).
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

    // Locked: soft orange with a soft edge; ready: full orange; claimed:
    // faded and flat, like the design.
    final node = Opacity(
      opacity: state == ChestState.claimed ? 0.6 : 1,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: ready ? c.reward : c.rewardSoft,
          shape: BoxShape.circle,
          boxShadow: [
            if (state != ChestState.claimed)
              BoxShadow(
                color: ready ? c.rewardEdge : c.rewardSoftEdge,
                offset: Offset(0, m.nodeEdge),
              ),
          ],
        ),
        alignment: Alignment.center,
        child: art,
      ),
    );

    final label = switch (state) {
      ChestState.ready => l10n.homeChestReady(gems, freezes),
      ChestState.claimed => l10n.homeChestClaimed,
      ChestState.locked => l10n.homeChest(gems, freezes),
    };
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          PapoHaptics.select();
          onOpen();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PathBubble(
              text: switch (state) {
                ChestState.ready => l10n.homeChestOpenNow,
                ChestState.claimed => l10n.homeChestClaimed,
                ChestState.locked => l10n.homeChestReward(gems, freezes),
              },
              reward: ready,
            ),
            SizedBox(height: m.space1),
            node,
            SizedBox(height: m.nodeEdge),
          ],
        ),
      ),
    );
  }
}
