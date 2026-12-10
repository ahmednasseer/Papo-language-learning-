import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/live/class_time.dart';
import 'package:papo/ui/live/teacher/teacher_view_model.dart';

/// The approved teacher's dashboard (P13): make a class, see the coming
/// ones with their seats and price, and enter the room when it opens.
class TeacherDashboardView extends ConsumerWidget {
  const new({required this.state, super.key});

  final TeacherState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final vm = ref.read(teacherViewModelProvider.notifier);
    final now = ref.watch(clockProvider).now();
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        Row(
          children: [
            const IconTile(PapoIcons.teacher),
            SizedBox(width: m.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l.teacherHello(state.name),
                      style: text.headlineSmall,
                    ),
                  ),
                  Text(l.liveCertified, style: text.labelLarge),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: m.space2),
        Text(l.teacherApprovedLine, style: text.bodyMedium),
        SizedBox(height: m.space4),
        PapoButton(
          label: l.teacherNewClass,
          onPressed: () => context.push('/teacher/new'),
        ),
        SizedBox(height: m.space5),
        SectionTitle(l.teacherMyClasses),
        SizedBox(height: m.space2),
        if (state.classes.isEmpty)
          Text(
            l.teacherNoClasses,
            style: text.bodyLarge?.copyWith(color: c.inkMuted),
          ),
        for (final item in state.classes) ...[
          _ClassCard(item: item, now: now, open: vm.roomOpen(item)),
          SizedBox(height: m.space3),
        ],
        SizedBox(height: m.space3),
        Text(
          l.teacherPrivacy,
          style: text.bodySmall?.copyWith(color: c.inkMuted),
        ),
      ],
    );
  }
}

class _ClassCard extends StatelessWidget {
  const new({required this.item, required this.now, required this.open});

  final LiveClass item;
  final DateTime now;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final kind = switch (item.kind) {
      LiveKind.group => l.liveKindGroup,
      LiveKind.talk => l.liveKindTalk,
      LiveKind.course => l.liveKindCourse,
    };
    return PapoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: m.space2,
            runSpacing: m.space1,
            children: [
              PapoTag(
                label: item.level,
                background: c.brandSoft,
                foreground: c.brandDeep,
              ),
              PapoTag(
                label: kind,
                background: c.rewardSoft,
                foreground: c.rewardDeep,
              ),
            ],
          ),
          SizedBox(height: m.space2),
          Text(item.titleAr, style: text.titleMedium),
          SizedBox(height: m.space1),
          Text(
            '${classDay(l, item.startsAt, now)} · '
            '${classTime(l, item.startsAt)}',
            style: text.bodyMedium,
          ),
          Text(
            '${l.liveSeats(item.seatsTaken, item.seatsMax)} · '
            '${item.priceGems == 0 ? l.liveFree : l.livePrice(item.priceGems)}',
            style: text.bodyMedium?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space3),
          if (open)
            PapoButton(
              label: l.teacherEnterRoom,
              onPressed: () => context.push('/live/room/${item.id}'),
            )
          else
            Row(
              children: [
                PapoIcon(PapoIcons.clock, color: c.inkMuted, size: m.iconSmall),
                SizedBox(width: m.space1),
                Expanded(
                  child: Text(
                    l.teacherRoomOpensLater,
                    style: text.bodySmall?.copyWith(color: c.inkMuted),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
