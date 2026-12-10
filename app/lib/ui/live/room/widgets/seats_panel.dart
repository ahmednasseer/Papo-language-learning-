import 'package:flutter/material.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// The seats (P11): the teacher first, then six learner seats at most
/// («اللايف 6 بالكتير»). A seat the teacher did not open is locked; an open
/// one nobody took is empty. Each taken seat shows avatar, name, level and
/// the mic.
class SeatsPanel extends StatelessWidget {
  const new({required this.info, required this.seats, super.key});

  final RoomInfo info;
  final List<RoomSeat> seats;

  static const int _learnerSeats = 6;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final teacher = seats.where((s) => s.isTeacher).firstOrNull;
    final learners = seats.where((s) => !s.isTeacher).toList();
    final open = info.seatsMax.clamp(0, _learnerSeats);
    return Container(
      padding: EdgeInsetsDirectional.all(m.space3),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(m.radiusLarge),
        border: Border.all(color: c.border),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = (box.maxWidth - m.space2 * 3) / 4;
          return Wrap(
            spacing: m.space2,
            runSpacing: m.space3,
            children: [
              SizedBox(
                width: w,
                child: teacher == null
                    ? _EmptySeat(locked: false, teacherSeat: true)
                    : _Seat(seat: teacher),
              ),
              for (var i = 0; i < _learnerSeats; i++)
                SizedBox(
                  width: w,
                  child: i < learners.length
                      ? _Seat(seat: learners[i])
                      : _EmptySeat(locked: i >= open),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Seat extends StatelessWidget {
  const new({required this.seat});
  final RoomSeat seat;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final name = seat.isMe ? l.liveYou : seat.alias;
    final ring = seat.isTeacher
        ? c.reward
        : seat.micOn
        ? c.brand
        : c.border;
    return Semantics(
      label: [
        name,
        if (seat.isTeacher) l.liveTeacherBadge,
        ?seat.level,
        if (seat.micOn) l.liveMicOnLabel else l.liveMicOffLabel,
        if (seat.handUp) l.liveHandUpLabel,
      ].join('، '),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: m.iconTile,
                height: m.iconTile,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: seat.isTeacher ? c.rewardSoft : c.brandSoft,
                  border: Border.all(color: ring, width: 3),
                ),
                child: Text(
                  name.characters.first,
                  style: text.titleMedium?.copyWith(
                    color: seat.isTeacher ? c.rewardDeep : c.brandDeep,
                  ),
                  textScaler: TextScaler.noScaling,
                ),
              ),
              PositionedDirectional(
                bottom: -m.space1,
                end: -m.space1,
                child: _Badge(
                  icon: seat.micOn ? PapoIcons.mic : PapoIcons.micOff,
                  color: seat.micOn ? c.brand : c.inkMuted,
                ),
              ),
              if (seat.handUp)
                PositionedDirectional(
                  top: -m.space1,
                  end: -m.space1,
                  child: _Badge(icon: PapoIcons.hand, color: c.rewardDeep),
                ),
            ],
          ),
          SizedBox(height: m.space1),
          Text(
            name,
            style: text.labelMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          if (seat.isTeacher || seat.level != null)
            Container(
              padding: EdgeInsetsDirectional.symmetric(horizontal: m.space1),
              decoration: BoxDecoration(
                color: seat.isTeacher ? c.rewardSoft : c.brandSoft,
                borderRadius: BorderRadius.circular(m.radiusPill),
              ),
              child: Text(
                seat.isTeacher ? l.liveTeacherBadge : seat.level!,
                style: text.labelSmall?.copyWith(
                  color: seat.isTeacher ? c.rewardDeep : c.brandDeep,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const new({required this.icon, required this.color});
  final PapoIconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    return Container(
      padding: EdgeInsetsDirectional.all(m.space1 / 2),
      decoration: BoxDecoration(
        color: c.card,
        shape: BoxShape.circle,
        border: Border.all(color: c.border),
      ),
      child: PapoIcon(icon, size: m.iconSmall, color: color),
    );
  }
}

class _EmptySeat extends StatelessWidget {
  const new({required this.locked, this.teacherSeat = false});
  final bool locked;
  final bool teacherSeat;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final label = teacherSeat
        ? l.liveTeacherBadge
        : locked
        ? l.liveSeatLocked
        : l.liveSeatEmpty;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: m.iconTile,
            height: m.iconTile,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: locked ? c.locked : c.background,
              border: Border.all(color: locked ? c.lockedEdge : c.border),
            ),
            child: PapoIcon(
              locked
                  ? PapoIcons.lock
                  : teacherSeat
                  ? PapoIcons.teacher
                  : PapoIcons.plus,
              color: locked ? c.lockedInk : c.inkMuted,
            ),
          ),
          SizedBox(height: m.space1),
          Text(
            label,
            style: text.labelSmall?.copyWith(color: c.inkMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
