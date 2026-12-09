import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/data/services/recorder_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/state_message.dart';

/// The live room (P11), full screen without the tab bar, on ZEGOCLOUD
/// (ADR-0011). Gifts for the teacher are allowed with a fixed price shown
/// before sending («هدايا اللايف», ADR-0009); lucky bags, slot machines, wheels
/// and
/// rankings stay out — they are gambling-like («ممنوع العشوائية»). 6 learners
/// at most
/// («اللايف 6 بالكتير»). The learner decides when to go on the mic, after a
/// calm line
/// («طمأنة قبل الكلام», «تقليل قلق الكلام»). Only the teacher is on camera.
class LiveRoomScreen extends ConsumerStatefulWidget {
  const new({required this.classId, super.key});

  final String classId;

  @override
  ConsumerState<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends ConsumerState<LiveRoomScreen> {
  LiveRoomConnection? _room;
  Result<LiveRoomConnection>? _join;
  bool _mic = false;
  bool _hand = false;
  bool _micAsked = false;

  @override
  void initState() {
    super.initState();
    unawaited(_connect());
  }

  Future<void> _connect() async {
    final r = await ref.read(liveServiceProvider).join(widget.classId);
    if (!mounted) return;
    setState(() {
      _join = r;
      if (r case Ok(:final value)) _room = value;
    });
  }

  @override
  void dispose() {
    unawaited(_room?.leave());
    super.dispose();
  }

  Future<void> _toggleMic() async {
    final recorder = ref.read(recorderServiceProvider);
    if (!_mic && !_micAsked && !await recorder.hasPermission()) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(l.liveMicWhy),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l.exSpeakMicLater),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l.exSpeakMicAllow),
            ),
          ],
        ),
      );
      _micAsked = true;
      if (!(go ?? false)) return;
      if (await recorder.requestPermission() != MicPermission.granted) return;
    }
    final r = await _room?.setMic(on: !_mic);
    if (r is Ok<void> && mounted) setState(() => _mic = !_mic);
  }

  /// «هدايا اللايف»: the fixed list with prices; one confirmation before the
  /// gems
  /// go. No ranking, no animation that grows with the price.
  Future<void> _giftSheet(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final live = ref.read(liveServiceProvider);
    final gifts = await live.gifts();
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (gifts) {
      case Err(:final failure):
        messenger.showSnackBar(
          SnackBar(content: Text(failureMessage(l, failure))),
        );
        return;
      case Ok(value: final list):
        final picked = await showPapoSheet<LiveGift>(
          context,
          builder: (ctx) {
            final m = ctx.metrics;
            final text = Theme.of(ctx).textTheme;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(l.liveGiftTitle, style: text.titleLarge),
                ),
                SizedBox(height: m.space3),
                for (final g in list) ...[
                  PapoCard(
                    onTap: () => Navigator.of(ctx).pop(g),
                    semanticsLabel:
                        '${g.nameAr}، ${l.liveGiftPrice(g.priceGems)}',
                    child: Row(
                      children: [
                        PapoIcon(_giftIcon(g.icon), size: m.iconLarge),
                        SizedBox(width: m.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.nameAr, style: text.titleMedium),
                              Row(
                                children: [
                                  PapoIcon(PapoIcons.gem, size: m.iconSmall),
                                  SizedBox(width: m.space1),
                                  Flexible(
                                    child: Text(
                                      l.liveGiftPrice(g.priceGems),
                                      style: text.labelLarge,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: m.space2),
                ],
                Text(l.liveGiftNote, style: text.bodySmall),
              ],
            );
          },
        );
        if (picked == null || !context.mounted) return;
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(l.liveGiftConfirm(picked.nameAr, picked.priceGems)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(l.shopNotNow),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(l.liveGiftSend),
              ),
            ],
          ),
        );
        if (!(ok ?? false)) return;
        final r = await live.sendGift(
          widget.classId,
          picked.id,
          requestId: ref.read(idGeneratorProvider).newId(),
        );
        messenger.showSnackBar(
          SnackBar(
            content: Text(switch (r) {
              Ok() => l.liveGiftSent,
              Err(:final failure) => failureMessage(l, failure),
            }),
          ),
        );
    }
  }

  static PapoIconData _giftIcon(String icon) => switch (icon) {
    'flower' => PapoIcons.giftFlower,
    'book' => PapoIcons.book,
    _ => PapoIcons.giftTea,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final join = _join;
    return Scaffold(
      appBar: PapoTopBar(
        title: l.liveRoomTitle,
        onBack: () => context.pop(),
        actions: [
          IconButton(
            tooltip: l.liveReport,
            onPressed: () async {
              await ref
                  .read(liveServiceProvider)
                  .reportContent(widget.classId, 'learner_report');
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l.chatThanks)));
              }
            },
            icon: const PapoIcon(PapoIcons.flag),
          ),
        ],
      ),
      body: switch (join) {
        null => const SizedBox.shrink(),
        Err(:final failure) => StateMessage(
          message: failureMessage(l, failure),
          actionLabel: l.backHome,
          onAction: () => context.pop(),
        ),
        Ok() => Column(
          children: [
            if (_room case final LiveVideoSurface video)
              StreamBuilder<Widget?>(
                stream: video.teacherVideo,
                builder: (context, snap) => snap.data == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: EdgeInsetsDirectional.all(m.space4),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(m.radiusLarge),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Semantics(
                              label: l.liveTeacherVideo,
                              child: snap.data,
                            ),
                          ),
                        ),
                      ),
              ),
            Expanded(
              child: StreamBuilder<List<RoomSeat>>(
                stream: _room!.seats,
                builder: (context, snap) {
                  final seats = snap.data ?? const <RoomSeat>[];
                  // «اختبار RTL بتكبير 2»: tall tiles, so names fit at text
                  // scale 2.0.
                  return GridView.count(
                    crossAxisCount: 3,
                    childAspectRatio: 0.62,
                    padding: EdgeInsetsDirectional.all(m.space4),
                    mainAxisSpacing: m.space3,
                    crossAxisSpacing: m.space3,
                    children: [
                      for (final s in seats)
                        Semantics(
                          label: [
                            s.alias,
                            if (s.micOn) l.liveMicOnLabel,
                            if (s.handUp) l.liveHandUpLabel,
                          ].join('، '),
                          excludeSemantics: true,
                          child: Container(
                            decoration: BoxDecoration(
                              color: s.isTeacher ? c.brandSoft : c.card,
                              borderRadius: BorderRadius.circular(
                                m.radiusLarge,
                              ),
                              border: Border.all(
                                color: s.micOn ? c.brand : c.border,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                PapoIcon(
                                  s.isTeacher
                                      ? PapoIcons.teacher
                                      : PapoIcons.me,
                                  color: c.brand,
                                  size: m.space6,
                                ),
                                Text(
                                  s.isMe ? l.liveYou : s.alias,
                                  style: text.labelMedium,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (s.handUp)
                                  PapoIcon(
                                    PapoIcons.hand,
                                    color: c.reward,
                                    size: m.space4,
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.all(m.space4),
              child: Column(
                children: [
                  Text(
                    l.liveReassure,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: c.inkMuted),
                  ),
                  SizedBox(height: m.space2),
                  Row(
                    children: [
                      Expanded(
                        child: PapoButton(
                          label: _mic ? l.liveMicOff : l.liveMicOn,
                          onPressed: _toggleMic,
                        ),
                      ),
                      SizedBox(width: m.space2),
                      Expanded(
                        child: PapoButton(
                          label: _hand ? l.liveHandDown : l.liveHandUp,
                          tone: PapoButtonTone.quiet,
                          onPressed: () async {
                            final r = await _room?.raiseHand(up: !_hand);
                            if (r is Ok<void> && mounted) {
                              setState(() => _hand = !_hand);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () => _giftSheet(context),
                    icon: PapoIcon(PapoIcons.gift, color: c.brand),
                    label: Text(l.liveGiftButton),
                  ),
                  TextButton(
                    onPressed: () => context.go('/ai'),
                    child: Text(l.livePrepShort),
                  ),
                ],
              ),
            ),
          ],
        ),
      },
    );
  }
}
