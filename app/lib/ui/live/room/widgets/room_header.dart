import 'package:flutter/material.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// P11 header: class level and title, the class id, leave, and for the
/// teacher «انهي الحصة».
class RoomHeader extends StatelessWidget {
  const new({
    required this.info,
    required this.onLeave,
    required this.onReport,
    this.onEnd,
    super.key,
  });

  final RoomInfo info;
  final VoidCallback onLeave;
  final VoidCallback onReport;

  /// Teacher only.
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        m.space4,
        m.space2,
        m.space2,
        m.space2,
      ),
      child: Row(
        children: [
          Container(
            width: m.iconTile,
            height: m.iconTile,
            decoration: BoxDecoration(
              color: c.brandSoft,
              borderRadius: BorderRadius.circular(m.radiusMd),
              border: Border.all(color: c.brand, width: 2),
            ),
            child: Center(child: PapoIcon(PapoIcons.live, color: c.brandDeep)),
          ),
          SizedBox(width: m.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l.liveRoomHeader(info.level, info.titleAr),
                    style: text.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  l.liveRoomId(info.classId),
                  style: text.bodySmall?.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
          if (onEnd case final end?)
            Padding(
              padding: EdgeInsetsDirectional.only(start: m.space1),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: c.wrongInk,
                  foregroundColor: c.wrongSurface,
                ),
                onPressed: end,
                child: Text(l.liveEndClass),
              ),
            )
          else
            IconButton(
              tooltip: l.liveReport,
              onPressed: onReport,
              icon: PapoIcon(PapoIcons.flag, color: c.inkMuted),
            ),
          IconButton(
            tooltip: l.liveLeave,
            onPressed: onLeave,
            icon: const PapoIcon(PapoIcons.close),
          ),
        ],
      ),
    );
  }
}
