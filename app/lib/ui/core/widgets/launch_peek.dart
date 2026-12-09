import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

/// The app-open hello: Papo peeks up from the bottom edge over the first
/// screen, once per cold start (the `peek` scene, «مفيش مسار مقطوع»: every
/// Rive scene has a place).
///
/// It never holds the app back («أول شاشة من الكاش»): the first screen is
/// already drawn and usable under it, touches pass through, and it is gone in
/// about 2 s («حركة Papo قصيرة»). Reduced motion or the still renderer (tests)
/// skip it («مدد الحركة»).
class LaunchPeek extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  /// Once per process: hot restarts and route changes don't replay it.
  static bool _played = false;

  @override
  ConsumerState<LaunchPeek> createState() => _LaunchPeekState();
}

class _LaunchPeekState extends ConsumerState<LaunchPeek>
    with SingleTickerProviderStateMixin {
  static const _rise = Duration(milliseconds: 420);
  static const _hold = Duration(milliseconds: 1300);

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _rise,
    reverseDuration: _rise,
  );
  bool _show = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    if (!mounted || LaunchPeek._played) return;
    final still =
        ref.read(mascotRendererProvider) == MascotRenderer.still ||
        context.motion.reduced;
    LaunchPeek._played = true;
    if (still) return;
    setState(() => _show = true);
    _c.forward();
    _timer = Timer(_rise + _hold, () async {
      if (!mounted) return;
      await _c.reverse();
      if (mounted) setState(() => _show = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return widget.child;
    final m = context.metrics;
    final size = m.nodeSizeCurrent * 2;
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, child) => FractionalTranslation(
                translation: Offset(
                  0,
                  1 - Curves.easeOutBack.transform(_c.value),
                ),
                child: child,
              ),
              child: Center(
                child: PapoMascot(size: size, scene: PapoScene.peek),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
