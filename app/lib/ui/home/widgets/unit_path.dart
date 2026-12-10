import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/home/widgets/lesson_card.dart';
import 'package:papo/ui/home/widgets/path_node.dart';
import 'package:papo/ui/home/widgets/path_rewards.dart';

/// The face and edge colour of unit [number]: four unit colours in turn
/// («الخريطة»: a colour per unit, from the tokens).
(Color, Color) unitColors(BuildContext context, int number) {
  final c = context.colors;
  return switch ((number - 1) % 4) {
    0 => (c.unit1, c.unit1Edge),
    1 => (c.unit2, c.unit2Edge),
    2 => (c.unit3, c.unit3Edge),
    _ => (c.unit4, c.unit4Edge),
  };
}

/// What the path of one unit shows and calls back.
final class UnitPathActions {
  const new({
    required this.onNode,
    required this.onStart,
    required this.onChest,
    required this.onTrophy,
  });

  /// A lesson node was tapped (the map opens its card or explains the lock).
  final ValueChanged<HomeNode> onNode;
  final ValueChanged<HomeNode> onStart;
  final VoidCallback onChest;
  final VoidCallback onTrophy;
}

/// One unit's lessons on a calm S-curve, the chest in the middle and the
/// trophy at the end. Papo stands beside the current lesson and a sparrow
/// beside a later bend, doing small things that never compete with the path
/// («حركة Papo قصيرة»). Status is colour, icon and label together, never
/// colour alone («أدوار الألوان»).
class UnitPath extends StatelessWidget {
  const new({
    required this.unit,
    required this.chest,
    required this.actions,
    required this.xp,
    this.openNode,
    this.currentKey,
    this.papoMood = PapoMood.wave,
    super.key,
  });

  final HomeUnit unit;
  final ChestState chest;
  final UnitPathActions actions;

  /// XP a new lesson gives, shown on its card.
  final int xp;

  /// The lesson whose card is open, by number.
  final int? openNode;

  /// Marks the current lesson so the map can jump back to it.
  final GlobalKey? currentKey;
  final PapoMood papoMood;

  /// Where row [i] sits, as a fraction of the free half width (the design's
  /// 0, 56, 84, 56, 0 px on a 360 screen, then the other side).
  static double bend(int i) => 0.66 * math.sin(math.pi * i / 4);

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final (face, edge) = unitColors(context, unit.number);
    final rows = <Widget>[];
    var row = 0;
    void add(Widget item, {Widget? friend, Widget? below}) {
      if (rows.isNotEmpty) rows.add(SizedBox(height: m.space2));
      rows.add(_Row(bend: bend(row), friend: friend, child: item));
      if (below != null) {
        rows
          ..add(SizedBox(height: m.space3))
          ..add(below);
      }
      row++;
    }

    for (final (i, node) in unit.nodes.indexed) {
      final current = node.status == NodeStatus.current;
      final open = openNode == node.number;
      add(
        KeyedSubtree(
          key: current ? currentKey : null,
          child: PathNode(
            node: node,
            face: face,
            edge: edge,
            showBubble: !open,
            onStart: () => actions.onNode(node),
            onLocked: () => actions.onNode(node),
          ),
        ),
        friend: _friend(context, i, current),
        below: open
            ? LessonCard(
                node: node,
                total: unit.nodes.length,
                xp: xp,
                face: face,
                edge: edge,
                onStart: () => actions.onStart(node),
              )
            : null,
      );
      if (i + 1 == unit.chestAt && unit.chest != null) {
        add(
          ChestNode(
            state: chest,
            gems: unit.chest!.gems,
            freezes: unit.chest!.freezes,
            at: unit.chestAt,
            onOpen: actions.onChest,
          ),
        );
      }
    }
    add(TrophyNode(unit: unit.number, won: unit.done, onTap: actions.onTrophy));
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: m.space4),
      child: Column(children: rows),
    );
  }

  /// Papo next to the current lesson; the sparrow next to the third lesson of
  /// every unit.
  Widget? _friend(BuildContext context, int i, bool current) {
    final m = context.metrics;
    if (current) {
      return PapoMascot(size: m.nodeSizeCurrent * 1.1, mood: papoMood);
    }
    if (i == 2) {
      return PapoMascot(size: m.nodeSize, scene: PapoScene.bird);
    }
    return null;
  }
}

/// One row: the item at its bend, a friend on the free side.
class _Row extends StatelessWidget {
  const new({required this.bend, required this.child, this.friend});

  final double bend;
  final Widget child;
  final Widget? friend;

  @override
  Widget build(BuildContext context) {
    final aligned = Align(
      alignment: AlignmentDirectional(bend, 0),
      child: child,
    );
    if (friend == null) return aligned;
    final side = bend > 0.05 ? -0.92 : 0.92;
    return Stack(
      alignment: Alignment.center,
      children: [
        aligned,
        Align(
          alignment: AlignmentDirectional(side, 0),
          child: ExcludeSemantics(child: friend),
        ),
      ],
    );
  }
}
