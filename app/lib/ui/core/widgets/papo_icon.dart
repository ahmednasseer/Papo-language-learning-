import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

export 'package:papo/ui/core/widgets/papo_icons.g.dart';

/// One icon of Papo's own set («أيقونات Papo»). Built by
/// `tool/icons/build_icons.py`; never a Material icon.
@immutable
class PapoIconData {
  const new(this.name, {this.brand = false, this.mirrorInRtl = false});

  final String name;

  /// Brand icons (flame, gem, chest…) keep their own colours.
  final bool brand;

  /// Arrows and direction-bound shapes flip right-to-left («اتجاه الواجهة»).
  final bool mirrorInRtl;

  String get asset => 'assets/icons/$name.svg';

  @override
  bool operator ==(Object other) => other is PapoIconData && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'PapoIconData($name)';
}

/// Draws a [PapoIconData]. Size and colour default to the surrounding
/// [IconTheme], so it works inside buttons and bars like [Icon].
///
/// [semanticLabel] makes the icon visible to screen readers; leave it null
/// when a text label next to it already says the same («الوضع الفاتح
/// والإتاحة»).
class PapoIcon extends StatelessWidget {
  const new(this.icon, {this.size, this.color, this.semanticLabel, super.key});

  final PapoIconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    final tint =
        color ?? theme.color ?? DefaultTextStyle.of(context).style.color;
    Widget child = SvgPicture.asset(
      icon.asset,
      width: side,
      height: side,
      colorFilter: icon.brand || tint == null
          ? null
          : ColorFilter.mode(tint, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
    if (icon.mirrorInRtl && Directionality.of(context) == TextDirection.rtl) {
      child = Transform.flip(flipX: true, child: child);
    }
    child = SizedBox.square(dimension: side, child: child);
    if (semanticLabel == null) return ExcludeSemantics(child: child);
    return Semantics(label: semanticLabel, image: true, child: child);
  }
}
