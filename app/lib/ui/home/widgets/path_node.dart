import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/home/home_view_model.dart';

/// One lesson on the path: a raised round button that presses down under the
/// finger in 80ms («مدد الحركة»: touch 50–100ms), with a selection tick
/// («3 أنماط اهتزاز»).
class PathNode extends StatefulWidget {
  const new({
    required this.node,
    required this.onStart,
    this.onLocked,
    this.face,
    this.edge,
    this.showBubble = true,
    super.key,
  });

  final HomeNode node;

  /// The unit's colour for done and current lessons («الخريطة»: a colour
  /// per unit); the brand purple when `null`.
  final Color? face;
  final Color? edge;

  /// The «ابدأ» bubble above the current lesson; hidden while its lesson card
  /// is open.
  final bool showBubble;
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

    final unitFace = widget.face ?? c.brand;
    final unitEdge = widget.edge ?? c.brandDeep;
    final (
      Color face,
      Color edge,
      Color ink,
      PapoIconData icon,
    ) = switch (node.status) {
      NodeStatus.done => (unitFace, unitEdge, c.onBrand, PapoIcons.check),
      NodeStatus.current => (unitFace, unitEdge, c.onBrand, PapoIcons.star),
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
                color: unitFace.withValues(alpha: .3),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: unitFace.withValues(alpha: .3),
                    offset: Offset(0, m.nodeEdge),
                  ),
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
            if (current && widget.showBubble) ...[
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
