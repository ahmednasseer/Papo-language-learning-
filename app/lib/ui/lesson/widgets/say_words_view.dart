import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// «قول الكلمات بالألماني»: one card at a time shows the Arabic; the learner
/// says the German, taps «قلتها», and the card turns to show it in green. «مش
/// دلوقتي» moves the card to the end of the stack. At the end all the words
/// show together, then the exercise is done. Practice, never a mark («الكلام
/// من غير صوت غلط»، «تمارين الكلام من غير X أحمر ولا جرس»).
class SayWordsView extends StatefulWidget {
  const new({
    required this.exercise,
    required this.enabled,
    required this.onPlay,
    required this.onDone,
    super.key,
  });

  final SayWordsExercise exercise;
  final bool enabled;
  final ValueChanged<String> onPlay;
  final VoidCallback onDone;

  @override
  State<SayWordsView> createState() => _SayWordsViewState();
}

class _SayWordsViewState extends State<SayWordsView>
    with SingleTickerProviderStateMixin {
  late final List<SayWord> _queue = [...widget.exercise.words];
  final List<SayWord> _said = [];
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  bool _turning = false;

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  Future<void> _saidIt() async {
    if (_turning || _queue.isEmpty) return;
    _turning = true;
    PapoHaptics.select();
    final word = _queue.first;
    widget.onPlay(word.audioId);
    await _flip.forward();
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() {
      _said.add(_queue.removeAt(0));
      _flip.value = 0;
      _turning = false;
    });
    if (_queue.isEmpty) widget.onDone();
  }

  void _later() {
    if (_turning || _queue.length < 2) return;
    setState(() => _queue.add(_queue.removeAt(0)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    if (_queue.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.exSayWordsTitle, style: text.titleLarge),
          SizedBox(height: m.space4),
          for (final w in _said) ...[
            Container(
              padding: EdgeInsetsDirectional.all(m.space3),
              decoration: BoxDecoration(
                color: c.correctSurface,
                borderRadius: BorderRadius.circular(m.radiusSmall),
                border: Border.all(color: c.correctAccent, width: 2),
              ),
              child: Center(
                child: GermanText(
                  w.de,
                  style: text.titleMedium?.copyWith(color: c.correctInk),
                ),
              ),
            ),
            SizedBox(height: m.space2),
          ],
        ],
      );
    }

    final word = _queue.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.exSayWordsTitle, style: text.titleLarge),
        SizedBox(height: m.space1),
        Text(
          l10n.exSayWordsLeft(_queue.length),
          style: text.bodySmall?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space4),
        Center(
          child: AnimatedBuilder(
            animation: _flip,
            builder: (context, _) {
              final t = _flip.value;
              final back = t >= 0.5;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(math.pi * t),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(back ? math.pi : 0),
                  child: _Card(
                    front: !back,
                    ar: word.ar,
                    de: word.de,
                    stackDepth: _queue.length,
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: m.space5),
        Row(
          children: [
            Semantics(
              button: true,
              label: l10n.exSayWordsLater,
              child: IconButton.outlined(
                onPressed: widget.enabled && _queue.length > 1 ? _later : null,
                tooltip: l10n.exSayWordsLater,
                icon: const PapoIcon(PapoIcons.replay),
              ),
            ),
            SizedBox(width: m.space3),
            Expanded(
              child: PapoButton(
                label: l10n.exSpeakSaidIt,
                onPressed: widget.enabled ? _saidIt : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const new({
    required this.front,
    required this.ar,
    required this.de,
    required this.stackDepth,
  });

  final bool front;
  final String ar;
  final String de;
  final int stackDepth;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final size = m.nodeSizeCurrent * 2.6;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The cards still waiting peek out behind this one.
          for (var i = math.min(stackDepth - 1, 2); i > 0; i--)
            Positioned.fill(
              top: -6.0 * i,
              left: 4.0 * i,
              right: 4.0 * i,
              bottom: 6.0 * i,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(m.radiusLarge),
                  border: Border.all(color: c.border, width: 2),
                ),
              ),
            ),
          Positioned.fill(
            child: Container(
              alignment: Alignment.center,
              padding: EdgeInsetsDirectional.all(m.space3),
              decoration: BoxDecoration(
                color: front ? c.card : c.correctSurface,
                borderRadius: BorderRadius.circular(m.radiusLarge),
                border: Border.all(
                  color: front ? c.border : c.correctAccent,
                  width: 2,
                ),
              ),
              child: front
                  ? Text(
                      ar,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                    )
                  : GermanText(
                      de,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall?.copyWith(
                        color: c.correctInk,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
