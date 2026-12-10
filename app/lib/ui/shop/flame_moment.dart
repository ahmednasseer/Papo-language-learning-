import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/economy_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/shop/streak_screen.dart';
import 'package:papo/ui/shop/streak_week.dart';

/// «ولّع الشعلة»: after the first lesson of the day the learner swipes up and
/// lights the streak flame with their own hand, Papo comes up and hugs it,
/// then the day count and this week («السلسلة بدرس واحد»). Never a threat,
/// never a countdown («ممنوع العداد وبيع حماية السلسلة», «سلسلة بتسامح»).
/// A button does the same for anyone who cannot swipe.
class FlameMoment extends ConsumerStatefulWidget {
  const new({required this.days, required this.onDone, super.key});

  /// The streak after today's lesson.
  final int days;
  final VoidCallback onDone;

  @override
  ConsumerState<FlameMoment> createState() => _FlameMomentState();
}

class _FlameMomentState extends ConsumerState<FlameMoment> {
  bool _lit = false;
  bool _shown = false;
  double? _startY;
  Timer? _reveal;

  @override
  void dispose() {
    _reveal?.cancel();
    super.dispose();
  }

  void _light() {
    if (_lit) return;
    PapoHaptics.correct();
    final reduced = context.motion.reduced;
    setState(() {
      _lit = true;
      _shown = reduced;
    });
    // The flame bursts at 0.4 s and Papo hugs it by 2 s; the count follows.
    _reveal = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final streak = ref.watch(streakStateProvider).value;
    final studied = streak is Ok<StreakState>
        ? streak.value.studiedDays
        : <DateTime>{};
    final today = ref.watch(clockProvider).now();
    return ColoredBox(
      color: c.nightSky,
      // A raw pointer listener, so the swipe works over the scrolling list
      // without fighting it for the gesture.
      child: Listener(
        onPointerDown: (e) => _startY = e.position.dy,
        onPointerUp: (e) {
          final start = _startY;
          _startY = null;
          if (start != null && start - e.position.dy > m.space7 * 1.5) {
            _light();
          }
        },
        child: SafeArea(
          child: ListView(
            padding: EdgeInsetsDirectional.all(m.space4),
            children: [
              SizedBox(height: m.space6),
              Center(
                child: PapoMascot(
                  size: m.nodeSizeCurrent * 3,
                  scene: PapoScene.flame,
                  play: _lit,
                ),
              ),
              SizedBox(height: m.space4),
              if (!_lit) ...[
                Text(
                  l10n.flameSwipe,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall?.copyWith(color: c.onBrand),
                ),
                SizedBox(height: m.space5),
                PapoButton(label: l10n.flameLight, onPressed: _light),
              ] else if (_shown) ...[
                Semantics(
                  liveRegion: true,
                  child: Column(
                    children: [
                      _Count(days: widget.days),
                      Text(
                        l10n.flameDays(widget.days),
                        textAlign: TextAlign.center,
                        style: text.headlineSmall?.copyWith(color: c.onBrand),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: m.space2),
                Text(
                  l10n.flameBody,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(color: c.onBrand),
                ),
                SizedBox(height: m.space4),
                StreakWeek(studied: studied, today: today, onDark: true),
                SizedBox(height: m.space5),
                PapoButton(label: l10n.flameContinue, onPressed: widget.onDone),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The big number, counting up from yesterday's once («احتفال قصير»).
class _Count extends StatelessWidget {
  const new({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final from = context.motion.reduced || days < 1 ? days : days - 1;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<int>(
        tween: IntTween(begin: from, end: days),
        duration: context.motion.screen,
        builder: (context, v, _) => Text(
          '$v',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displayLarge
              ?.copyWith(color: c.reward),
        ),
      ),
    );
  }
}
