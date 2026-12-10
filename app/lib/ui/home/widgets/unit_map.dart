import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/home/widgets/unit_path.dart';

/// One unit section of the map: its sticky header and its body.
final class UnitSection {
  const new({required this.unit, required this.body, this.top});

  final HomeUnit unit;

  /// Under the header, before the path (the current unit's progress line).
  final Widget? top;
  final Widget body;
}

/// The map (design A-Map): every unit in its own colour, the unit header
/// sticks to the top and changes as the next unit scrolls in, and a small
/// button brings the current lesson back when it scrolls away
/// («محطات قريبة باينة», «إجراء رئيسي واحد»). Long maps build lazily
/// («القوايم الطويلة lazy»).
class UnitMap extends StatefulWidget {
  const new({
    required this.sections,
    required this.currentKey,
    this.footer,
    this.onGuide,
    super.key,
  });

  final List<UnitSection> sections;

  /// The current lesson's node; the map starts there and jumps back to it.
  final GlobalKey currentKey;
  final Widget? footer;
  final ValueChanged<HomeUnit>? onGuide;

  @override
  State<UnitMap> createState() => _UnitMapState();
}

class _UnitMapState extends State<UnitMap> {
  final ScrollController _scroll = ScrollController();
  bool _away = false;

  /// The current lesson is above the screen (the button points up).
  bool _above = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Start at the current lesson when it is not on the first screen.
      if (mounted && _offscreen() != 0) unawaited(_jump(animate: false));
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// The current lesson's top, in pixels from the top of the visible map,
  /// measured through the slivers so it is right even far off screen.
  (double, double)? _nodeTop() {
    final node = widget.currentKey.currentContext?.findRenderObject();
    if (node is! RenderBox || !node.attached || !_scroll.hasClients) {
      return null;
    }
    final viewport = RenderAbstractViewport.maybeOf(node);
    if (viewport == null) return null;
    final at = viewport.getOffsetToReveal(node, 0).offset;
    return (at - _scroll.position.pixels, node.size.height);
  }

  /// -1 above the viewport, 1 below it, 0 on screen (or not built).
  int _offscreen() {
    final top = _nodeTop();
    if (top == null) return 0;
    final (y, h) = top;
    if (y + h < 0) return -1;
    if (y > _scroll.position.viewportDimension) return 1;
    return 0;
  }

  void _check() {
    final where = _offscreen();
    final away = where != 0;
    if (away != _away || (where == -1) != _above) {
      setState(() {
        _away = away;
        _above = where == -1;
      });
    }
  }

  /// How far to scroll so the current lesson sits 40% down the screen.
  double? _delta() {
    final top = _nodeTop();
    if (top == null) return null;
    return top.$1 - _scroll.position.viewportDimension * .4;
  }

  Future<void> _jump({bool animate = true}) async {
    final delta = _delta();
    if (delta == null || !_scroll.hasClients) return;
    final p = _scroll.position;
    final to = (p.pixels + delta).clamp(p.minScrollExtent, p.maxScrollExtent);
    if (!animate || context.motion.reduced) {
      _scroll.jumpTo(to);
    } else {
      await _scroll.animateTo(
        to,
        duration: context.motion.screen,
        curve: context.motion.enter,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        CustomScrollView(
          controller: _scroll,
          slivers: [
            for (final s in widget.sections)
              SliverMainAxisGroup(
                slivers: [
                  PinnedHeaderSliver(
                    child: UnitHeader(unit: s.unit, onGuide: widget.onGuide),
                  ),
                  if (s.top case final top?) SliverToBoxAdapter(child: top),
                  SliverPadding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: m.space4,
                    ),
                    sliver: SliverToBoxAdapter(child: s.body),
                  ),
                ],
              ),
            if (widget.footer case final footer?)
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  m.space4,
                  0,
                  m.space4,
                  m.space7,
                ),
                sliver: SliverToBoxAdapter(child: footer),
              ),
          ],
        ),
        if (_away)
          PositionedDirectional(
            end: m.space4,
            bottom: m.space4,
            child: _JumpButton(
              up: _above,
              label: l10n.homeJumpToCurrent,
              onTap: _jump,
            ),
          ),
      ],
    );
  }
}

/// The unit header: label, Arabic and German title, the unit guide. It sits
/// on the page colour so the path scrolls under it cleanly.
class UnitHeader extends StatelessWidget {
  const new({required this.unit, this.onGuide, super.key});

  final HomeUnit unit;
  final ValueChanged<HomeUnit>? onGuide;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (face, edge) = unitColors(context, unit.number);
    final downloaded = unit.packId != null;
    final label = l10n.homeUnitLabel(unit.number, unit.level);
    final progress = l10n.homeLessonsDone(unit.lessonsDone, unit.nodes.length);
    return ColoredBox(
      color: c.background,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          m.space4,
          m.space2,
          m.space4,
          m.space2,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: face,
            borderRadius: BorderRadius.circular(m.radiusCard),
            boxShadow: [BoxShadow(color: edge, offset: Offset(0, m.cardEdge))],
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.all(m.space3),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    container: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          downloaded ? '$label · $progress' : label,
                          style: text.labelMedium?.copyWith(color: c.onBrand),
                        ),
                        Text(
                          unit.titleAr,
                          style: text.titleLarge?.copyWith(
                            color: c.onBrand,
                            height: 1.3,
                          ),
                        ),
                        GermanText(
                          unit.titleDe,
                          style: text.bodyMedium?.copyWith(color: c.onBrand),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: m.space2),
                if (downloaded && onGuide != null)
                  IconButton(
                    onPressed: () => onGuide!(unit),
                    tooltip: l10n.homeGuide(unit.number),
                    style: IconButton.styleFrom(
                      fixedSize: Size.square(m.minTouch + m.space1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(m.radiusSmall),
                      ),
                      side: BorderSide(color: c.onBrand, width: 2),
                      foregroundColor: c.onBrand,
                    ),
                    icon: const PapoIcon(PapoIcons.book),
                  )
                else if (!downloaded)
                  PapoTag(
                    label: l10n.homeUnitAfter(unit.number - 1),
                    background: c.locked,
                    foreground: c.lockedInk,
                    icon: PapoIcons.lock,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «ارجع للدرس الحالي»: a 52dp rounded square with an arrow (design A-Map).
class _JumpButton extends StatelessWidget {
  const new({required this.up, required this.label, required this.onTap});

  final bool up;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(m.radiusMd),
          side: BorderSide(color: c.cardEdge, width: 2),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(m.radiusMd),
          ),
          child: SizedBox.square(
            dimension: m.minTouch + m.space1,
            child: RotatedBox(
              quarterTurns: up ? 2 : 0,
              child: PapoIcon(PapoIcons.chevronDown, color: c.brandText),
            ),
          ),
        ),
      ),
    );
  }
}
