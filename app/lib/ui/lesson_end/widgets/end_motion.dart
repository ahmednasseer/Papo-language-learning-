import 'package:flutter/material.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';

/// How a piece of a lesson-end screen comes in (the End and EndPlay boards).
enum EnterKind {
  /// Grows past full size and settles: titles.
  pop,

  /// Slides up a little and fades in: body lines and cards.
  up,

  /// Falls in from above and bounces once: the stat cards.
  drop,

  /// Flies in from the lower end corner, turning: Papo on the first screen.
  fly,

  /// Turns in like a card: the earned-title tile.
  flip,
}

/// One entrance, played once. Every lesson-end screen finishes its motion
/// within 1.5 s, delay included («احتفال قصير»). The series is never shown
/// with reduced motion («مدد الحركة»), but [Enter] still draws its child
/// still when motion is reduced, so it is safe anywhere.
class Enter extends StatefulWidget {
  const new({
    required this.child,
    this.kind = EnterKind.up,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 450),
    super.key,
  });

  final Widget child;
  final EnterKind kind;
  final Duration delay;
  final Duration duration;

  @override
  State<Enter> createState() => _EnterState();
}

class _EnterState extends State<Enter> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.delay + widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(
      widget.delay.inMilliseconds / _c.duration!.inMilliseconds,
      1,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.reduced) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) {
      final t = _t.value;
      return switch (widget.kind) {
        EnterKind.pop => Opacity(
          opacity: (t * 2).clamp(0, 1),
          child: Transform.scale(
            scale: 0.4 + 0.6 * Curves.easeOutBack.transform(t),
            child: child,
          ),
        ),
        EnterKind.up => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - Curves.easeOut.transform(t))),
            child: child,
          ),
        ),
        EnterKind.drop => Opacity(
          opacity: (t * 3).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, -60 * (1 - Curves.elasticOut.transform(t))),
            child: child,
          ),
        ),
        EnterKind.fly => Transform.translate(
          offset: Offset(
            160 * (1 - Curves.easeOutCubic.transform(t)),
            120 * (1 - Curves.easeOutBack.transform(t)),
          ),
          child: Transform.rotate(
            angle: 0.45 * (1 - t),
            child: Transform.scale(
              scale: 0.3 + 0.7 * Curves.easeOutBack.transform(t),
              child: child,
            ),
          ),
        ),
        EnterKind.flip => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0016)
            ..rotateY(1.57 * (1 - Curves.easeOutBack.transform(t)))
            ..scaleByDouble(0.6 + 0.4 * t, 0.6 + 0.4 * t, 1, 1),
          child: child,
        ),
      };
    },
  );
}

/// A number that counts up from 0 to [value] once (the numbers screen).
/// Still at its value when motion is reduced. Numbers read left to right,
/// so «+20» and «92%» keep their sign in an RTL layout.
class CountUp extends StatelessWidget {
  const new({
    required this.value,
    required this.format,
    this.style,
    this.animate = true,
    this.delay = Duration.zero,
    super.key,
  });

  final int value;
  final String Function(int) format;
  final TextStyle? style;
  final bool animate;
  final Duration delay;

  /// 🔵 Count time; with the card drop it stays under 1.5 s.
  static const Duration duration = Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) {
    if (!animate || context.motion.reduced) {
      return Text(
        format(value),
        style: style,
        textDirection: TextDirection.ltr,
      );
    }
    final total = delay + duration;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (context, t, _) {
        final p = t <= start
            ? 0.0
            : Curves.easeOutCubic.transform((t - start) / (1 - start));
        return Text(
          format((value * p).round()),
          style: style,
          textDirection: TextDirection.ltr,
        );
      },
    );
  }
}
