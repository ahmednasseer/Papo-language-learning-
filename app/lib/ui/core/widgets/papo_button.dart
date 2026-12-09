import 'package:flutter/material.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';

/// Visual role of a [PapoButton].
enum PapoButtonTone { primary, correct, wrong, quiet }

/// The main action button («إجراء رئيسي واحد», «حجم اللمس 48», «شكل الرد على
/// الإجابة»).
///
/// Resting state has a bottom edge; pressing sinks it by the edge height.
/// `onPressed == null` means disabled: grey and announced as disabled.
class PapoButton extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.tone = PapoButtonTone.primary,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final PapoButtonTone tone;

  @override
  State<PapoButton> createState() => _PapoButtonState();
}

class _PapoButtonState extends State<PapoButton> {
  bool _down = false;

  void _setDown(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final enabled = widget.onPressed != null;
    final (Color face, Color edge, Color ink) = !enabled
        ? (c.locked, c.lockedEdge, c.lockedInk)
        : switch (widget.tone) {
            PapoButtonTone.primary => (c.brand, c.brandDeep, c.onBrand),
            PapoButtonTone.correct => (
              c.correctAccent,
              c.correctInk,
              c.onBrand,
            ),
            PapoButtonTone.wrong => (c.wrongAccent, c.wrongInk, c.onBrand),
            PapoButtonTone.quiet => (c.card, c.cardEdge, c.brandText),
          };
    final sink = _down ? m.buttonEdge : 0.0;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      // The GestureDetector's own semantics are excluded, so the tap action
      // must be declared here or TalkBack/VoiceOver cannot press it (ACC).
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _setDown(true) : null,
        onTapUp: enabled ? (_) => _setDown(false) : null,
        onTapCancel: () => _setDown(false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: context.motion.tap,
          constraints: BoxConstraints(
            minHeight: m.primaryButton + m.buttonEdge,
          ),
          padding: EdgeInsetsDirectional.only(top: sink),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: face,
              borderRadius: BorderRadius.circular(m.radiusCard),
              border: widget.tone == PapoButtonTone.quiet && enabled
                  ? Border.all(color: c.border, width: 2)
                  : null,
              boxShadow: [
                if (!_down)
                  BoxShadow(color: edge, offset: Offset(0, m.buttonEdge)),
              ],
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: m.primaryButton,
                minWidth: double.infinity,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: m.space4,
                  vertical: m.space3,
                ),
                child: Center(
                  child: Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
