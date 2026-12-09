import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';

/// The run of right answers, at 5, 10, 15…: one bolt down the screen and the
/// count, big, for under a second («احتفال قصير»: a mid-lesson moment, never
/// a stop). It shows with the answer's feedback, so it interrupts nothing,
/// and touches pass through. Reward colour at 5, gem colour from 10, the same
/// colours the progress bar takes.
class ComboBurst extends StatefulWidget {
  const new({required this.count, super.key});

  final int count;

  /// 🔵 A burst every this many in a row, from the first multiple.
  static const int every = 5;

  static bool showsAt(int inARow) => inARow >= every && inARow % every == 0;

  @override
  State<ComboBurst> createState() => _ComboBurstState();
}

class _ComboBurstState extends State<ComboBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = widget.count >= 10 ? c.gem : c.reward;
    final text = Theme.of(context).textTheme;
    final label = AppLocalizations.of(context).lessonInARow(widget.count);
    return IgnorePointer(
      child: Semantics(
        liveRegion: true,
        label: label,
        excludeSemantics: true,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            // In fast (0–0.25), hold, out (0.75–1).
            final opacity = t < 0.25
                ? t / 0.25
                : t > 0.75
                ? (1 - t) / 0.25
                : 1.0;
            final scale =
                0.7 + 0.3 * Curves.easeOutBack.transform(math.min(1, t / 0.35));
            return Opacity(
              opacity: opacity.clamp(0, 1),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _Bolt(color: color, progress: t),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, -0.35),
                    child: Transform.scale(
                      scale: scale,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: text.displaySmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(
                              color: c.ink.withValues(alpha: 0.35),
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A zig-zag bolt from the top edge, drawn in as [progress] grows.
class _Bolt extends CustomPainter {
  const new({required this.color, required this.progress});

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height * 0.62;
    final pts = [
      Offset(w * 0.62, 0),
      Offset(w * 0.40, h * 0.30),
      Offset(w * 0.58, h * 0.36),
      Offset(w * 0.32, h * 0.70),
      Offset(w * 0.50, h * 0.74),
      Offset(w * 0.30, h),
    ];
    final double draw = math.min(1, progress / 0.3);
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    final segs = pts.length - 1;
    final upTo = draw * segs;
    for (var i = 1; i < pts.length; i++) {
      final f = (upTo - (i - 1)).clamp(0.0, 1.0);
      if (f <= 0) break;
      final p = Offset.lerp(pts[i - 1], pts[i], f)!;
      path.lineTo(p.dx, p.dy);
    }
    final glow = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final core = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(path, glow)
      ..drawPath(path, core);
  }

  @override
  bool shouldRepaint(_Bolt old) =>
      old.progress != progress || old.color != color;
}
