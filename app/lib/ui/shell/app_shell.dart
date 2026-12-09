import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// The five-tab bar (A-Map): الرئيسية · تدريب · Papo AI · لايف · حسابي.
/// Papo AI sits in the middle as the biggest, raised target.
class AppShell extends StatelessWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: PapoTabBar(
        currentIndex: shell.currentIndex,
        onSelect: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        tabs: [
          (PapoIcons.home, l10n.tabHome),
          (PapoIcons.practice, l10n.tabPractice),
          (PapoIcons.ai, l10n.tabAi),
          (PapoIcons.live, l10n.tabLive),
          (PapoIcons.me, l10n.tabMe),
        ],
      ),
    );
  }
}

/// Bottom bar from the design (A-Map, P2–P10). The middle tab is the raised
/// Papo AI button; the selected tab gets a soft pill and a bold label.
class PapoTabBar extends StatelessWidget {
  const new({
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
    super.key,
  });

  final List<(PapoIconData, String)> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final middle = tabs.length ~/ 2;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.border, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: m.space1,
            vertical: m.space1,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, (icon, label)) in tabs.indexed)
                Expanded(
                  child: _Tab(
                    icon: icon,
                    label: label,
                    selected: i == currentIndex,
                    raised: i == middle,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.selected,
    required this.raised,
    required this.onTap,
  });

  final PapoIconData icon;
  final String label;
  final bool selected;
  final bool raised;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final motion = context.motion;
    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: selected || raised ? c.brandText : c.inkMuted,
      fontWeight: selected ? FontWeight.w800 : FontWeight.w400,
    );
    final Widget glyph;
    if (raised) {
      glyph = Transform.translate(
        offset: Offset(0, -m.space4),
        child: Container(
          width: m.navAi,
          height: m.navAi,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? c.brandPressed : c.brand,
            borderRadius: BorderRadius.circular(m.radiusMd),
            boxShadow: c.shadow(
              PapoElevation.edge,
              edgeColor: c.brandDeep,
              edge: m.buttonEdge,
            ),
          ),
          child: PapoIcon(icon, color: c.onBrand, size: m.iconLarge - 4),
        ),
      );
    } else {
      glyph = AnimatedContainer(
        duration: motion.select,
        curve: motion.enter,
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: m.space4,
          vertical: m.space1,
        ),
        decoration: BoxDecoration(
          color: selected ? c.brandSoft : c.card,
          borderRadius: BorderRadius.circular(m.radiusPill),
        ),
        child: PapoIcon(
          icon,
          color: selected ? c.brandText : c.inkMuted,
          size: m.icon,
        ),
      );
    }
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(m.radiusSmall),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: m.minTouch + m.space4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (raised)
                SizedBox(
                  height: m.navAi - m.space4,
                  child: OverflowBox(
                    maxHeight: m.navAi + m.space4,
                    alignment: Alignment.bottomCenter,
                    child: glyph,
                  ),
                )
              else
                glyph,
              SizedBox(height: m.space1),
              Text(
                label,
                style: labelStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
