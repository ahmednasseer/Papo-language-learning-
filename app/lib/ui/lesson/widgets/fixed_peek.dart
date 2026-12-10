import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

/// A missed question answered right on its second pass: Papo rises from the
/// bottom start corner over the answers, sitting on the feedback panel with
/// «صلّحتها!», holds, and is gone in about 1.5 s («احتفال قصير»: a
/// mid-lesson moment, never a stop). Touches pass through. Praise goes to
/// the work, not the person («التعليق على الشغل مش الشخص»). The caller
/// leaves it out with «احتفالات قليلة» or reduced motion («مدد الحركة»).
class FixedPeek extends StatefulWidget {
  const new({super.key});

  @override
  State<FixedPeek> createState() => _FixedPeekState();
}

class _FixedPeekState extends State<FixedPeek>
    with SingleTickerProviderStateMixin {
  // Rise 0–0.25, hold, sink 0.8–1.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final size = m.nodeSizeCurrent * 1.6;
    final line = AppLocalizations.of(context).lessonFixedPeek;
    return IgnorePointer(
      child: Semantics(
        liveRegion: true,
        label: line,
        excludeSemantics: true,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: m.space4),
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, child) {
                  final t = _c.value;
                  final out = t < 0.25
                      ? 1 - Curves.easeOutBack.transform(t / 0.25)
                      : t > 0.8
                      ? Curves.easeIn.transform((t - 0.8) / 0.2)
                      : 0.0;
                  return FractionalTranslation(
                    translation: Offset(0, out),
                    child: child,
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PapoMascot(
                      size: size,
                      mood: PapoMood.proud,
                      scene: PapoScene.peek,
                    ),
                    Flexible(
                      child: Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: m.space3,
                          vertical: m.space2,
                        ),
                        decoration: BoxDecoration(
                          color: c.card,
                          border: Border.all(color: c.correctAccent, width: 2),
                          borderRadius: BorderRadius.circular(m.radiusSmall),
                        ),
                        child: Text(
                          line,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: c.correctInk),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
