import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/home/home_view_model.dart';

/// The card that opens under a lesson on the map (design A-Map): its title,
/// "الدرس 3 من 6 · 4 دقايق تقريبًا", and one button that says the XP before
/// you start («محطات قريبة باينة», «إجراء رئيسي واحد»). A finished lesson
/// offers a redo without an XP promise («XP عادل ضد التكرار السهل»).
class LessonCard extends StatelessWidget {
  const new({
    required this.node,
    required this.total,
    required this.xp,
    required this.face,
    required this.edge,
    required this.onStart,
    super.key,
  });

  final HomeNode node;
  final int total;
  final int xp;
  final Color face;
  final Color edge;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final done = node.status == NodeStatus.done;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: context.motion.reduced ? 1 : 0.9, end: 1),
      duration: context.motion.select,
      curve: Curves.easeOutBack,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: Container(
        width: double.infinity,
        padding: EdgeInsetsDirectional.all(m.space4),
        decoration: BoxDecoration(
          color: face,
          borderRadius: BorderRadius.circular(m.radiusLarge),
          boxShadow: [BoxShadow(color: edge, offset: Offset(0, m.cardEdge))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                node.titleAr,
                style: text.titleLarge?.copyWith(color: c.onBrand),
              ),
            ),
            SizedBox(height: m.space1),
            Text(
              done
                  ? l10n.homeLessonCardRedoNote
                  : l10n.homeLessonCardMeta(node.number, total, node.minutes),
              style: text.bodyMedium?.copyWith(color: c.onBrand),
            ),
            SizedBox(height: m.space3),
            _CardButton(
              label: done
                  ? l10n.homeLessonCardRedo
                  : l10n.homeLessonCardStart(xp),
              ink: edge,
              onTap: onStart,
            ),
          ],
        ),
      ),
    );
  }
}

/// White button on the unit colour, with the unit's edge (design A-Map).
class _CardButton extends StatefulWidget {
  const new({required this.label, required this.ink, required this.onTap});

  final String label;
  final Color ink;
  final VoidCallback onTap;

  @override
  State<_CardButton> createState() => _CardButtonState();
}

class _CardButtonState extends State<_CardButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final edge = _down ? 0.0 : m.buttonEdge;
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: () {
          PapoHaptics.select();
          widget.onTap();
        },
        child: Padding(
          padding: EdgeInsetsDirectional.only(top: m.buttonEdge - edge),
          child: AnimatedContainer(
            duration: context.motion.tap,
            constraints: BoxConstraints(minHeight: m.primaryButton),
            alignment: Alignment.center,
            padding: EdgeInsetsDirectional.symmetric(horizontal: m.space4),
            margin: EdgeInsetsDirectional.only(bottom: edge),
            decoration: BoxDecoration(
              // White in both themes, so the unit's deep edge colour reads on
              // it («ألوان الوضعين»).
              color: c.onBrand,
              borderRadius: BorderRadius.circular(m.radiusMd),
              boxShadow: [
                if (edge > 0)
                  BoxShadow(color: c.cardEdge, offset: Offset(0, edge)),
              ],
            ),
            child: Text(
              widget.label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: widget.ink),
            ),
          ),
        ),
      ),
    );
  }
}
