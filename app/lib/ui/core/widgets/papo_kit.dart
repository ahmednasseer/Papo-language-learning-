import 'package:flutter/material.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// Top bar for pages outside the tab bar (A-Map: they get a back button
/// instead of the bar). The arrow follows the reading direction («APIs
/// اتجاهية»).
class PapoTopBar extends StatelessWidget implements PreferredSizeWidget {
  const new({
    required this.title,
    required this.onBack,
    this.backLabel,
    this.actions = const [],
    super.key,
  });

  final String title;
  final VoidCallback onBack;
  final String? backLabel;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    return Material(
      color: c.background,
      child: Container(
        constraints: BoxConstraints(minHeight: m.minTouch + m.space3),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.brandSoft, width: 2)),
        ),
        padding: EdgeInsetsDirectional.symmetric(horizontal: m.space1),
        child: Row(
          children: [
            IconButton(
              onPressed: onBack,
              tooltip:
                  backLabel ??
                  MaterialLocalizations.of(context).backButtonTooltip,
              icon: const PapoIcon(PapoIcons.back),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// White rounded card with the design's soft border and bottom edge
/// («مكونات بحالاتها»، «درجات الارتفاع»: level edge by default).
class PapoCard extends StatelessWidget {
  const new({
    required this.child,
    this.color,
    this.borderColor,
    this.edgeColor,
    this.onTap,
    this.semanticsLabel,
    this.padding,
    this.elevation = PapoElevation.edge,
    super.key,
  });

  final Widget child;
  final Color? color;
  final Color? borderColor;
  final Color? edgeColor;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final EdgeInsetsGeometry? padding;
  final PapoElevation elevation;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final radius = BorderRadius.circular(m.radiusCard);
    final card = Ink(
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? c.border, width: 2),
        boxShadow: c.shadow(elevation, edgeColor: edgeColor),
      ),
      child: Padding(
        padding: padding ?? EdgeInsetsDirectional.all(m.space4),
        child: child,
      ),
    );
    final edged = Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: elevation == PapoElevation.edge ? m.cardEdge : 0,
      ),
      child: card,
    );
    if (onTap == null) {
      return Material(type: MaterialType.transparency, child: edged);
    }
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: m.minTouch),
            child: edged,
          ),
        ),
      ),
    );
  }
}

/// The soft colour families used behind icons and tags («أدوار الألوان»).
enum PapoTint { brand, correct, wrong, reward, gem, neutral }

extension PapoTintColors on PapoTint {
  (Color surface, Color ink) resolve(PapoColors c) => switch (this) {
    PapoTint.brand => (c.brandSoft, c.brandText),
    PapoTint.correct => (c.correctSurface, c.correctInk),
    PapoTint.wrong => (c.wrongSurface, c.wrongInk),
    PapoTint.reward => (c.rewardSoft, c.rewardDeep),
    PapoTint.gem => (c.gemSoft, c.gemDeep),
    PapoTint.neutral => (c.locked, c.lockedInk),
  };
}

/// A line icon on a soft tinted square (the design's list-row icon).
class IconTile extends StatelessWidget {
  const new(this.icon, {this.tint = PapoTint.brand, this.size, super.key});

  final PapoIconData icon;
  final PapoTint tint;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final (surface, ink) = tint.resolve(context.colors);
    final side = size ?? m.iconTile;
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(m.radiusSmall),
      ),
      child: PapoIcon(icon, color: ink, size: side * 0.55),
    );
  }
}

/// Section title inside a page.
class SectionTitle extends StatelessWidget {
  const new(this.text, {this.trailing, super.key});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Small coloured tag ("متقنة"، "جه ميعادها"…). Text, not colour alone,
/// carries the meaning («أدوار الألوان»).
class PapoTag extends StatelessWidget {
  const new({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;
  final PapoIconData? icon;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(m.radiusPill),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: m.space3,
          vertical: m.space1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              PapoIcon(icon!, size: m.space4, color: foreground),
              SizedBox(width: m.space1),
            ],
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A setting with a switch; the whole row is one 48dp+ target («حجم اللمس 48»).
class ToggleRow extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        contentPadding: EdgeInsetsDirectional.zero,
        activeThumbColor: c.onBrand,
        activeTrackColor: c.brand,
        title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: c.inkMuted),
              ),
      ),
    );
  }
}

/// A card row that opens something: tinted icon tile, title, detail
/// (P3-Hub). The whole card is one 48dp+ target («حجم اللمس 48»).
class NavRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail,
    this.tint = PapoTint.brand,
    super.key,
  });

  final PapoIconData icon;
  final String title;
  final String? detail;
  final PapoTint tint;

  /// Null shows the row as closed (muted, not tappable).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final closed = onTap == null;
    final row = MergeSemantics(
      child: PapoCard(
        onTap: onTap,
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: m.space4,
          vertical: m.space3,
        ),
        child: Row(
          children: [
            IconTile(icon, tint: closed ? PapoTint.neutral : tint),
            SizedBox(width: m.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.titleMedium?.copyWith(
                      color: closed ? c.inkMuted : c.ink,
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail!,
                      style: text.bodySmall?.copyWith(color: c.inkMuted),
                    ),
                ],
              ),
            ),
            if (!closed) ...[
              SizedBox(width: m.space2),
              PapoIcon(PapoIcons.chevron, color: c.inkMuted, size: m.iconSmall),
            ],
          ],
        ),
      ),
    );
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: m.space2),
      child: row,
    );
  }
}

/// Choice chip used by onboarding and filters.
class PapoChoiceTile extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.leading,
    super.key,
  });

  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(m.radiusSmall),
          child: AnimatedContainer(
            duration: context.motion.select,
            constraints: BoxConstraints(minHeight: m.minTouch + m.space2),
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: m.space4,
              vertical: m.space3,
            ),
            decoration: BoxDecoration(
              color: selected ? c.brandSoft : c.card,
              borderRadius: BorderRadius.circular(m.radiusSmall),
              border: Border.all(
                color: selected ? c.brand : c.border,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                if (leading != null) ...[leading!, SizedBox(width: m.space3)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: Theme.of(context).textTheme.bodyLarge),
                      if (detail != null)
                        Text(
                          detail!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: c.inkMuted),
                        ),
                    ],
                  ),
                ),
                if (selected) PapoIcon(PapoIcons.checkCircle, color: c.brand),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet with the app's look and a drag handle.
Future<T?> showPapoSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: context.colors.background,
  builder: (ctx) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: ctx.metrics.space4,
      end: ctx.metrics.space4,
      bottom: MediaQuery.viewInsetsOf(ctx).bottom + ctx.metrics.space4,
    ),
    child: SingleChildScrollView(child: builder(ctx)),
  ),
);
