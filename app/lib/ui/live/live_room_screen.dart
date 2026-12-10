import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/live/room/live_room_view_model.dart';
import 'package:papo/ui/live/room/widgets/room_bar.dart';
import 'package:papo/ui/live/room/widgets/room_chat.dart';
import 'package:papo/ui/live/room/widgets/room_header.dart';
import 'package:papo/ui/live/room/widgets/room_sheets.dart';
import 'package:papo/ui/live/room/widgets/room_unavailable.dart';
import 'package:papo/ui/live/room/widgets/seats_panel.dart';

/// The live room (P11), full screen without the tab bar, on ZEGOCLOUD
/// (ADR-0011). Seats with avatar, name, level and mic; empty and locked
/// seats; 6 learners at most («اللايف 6 بالكتير»). Only the teacher is on
/// camera («أقل بيانات شخصية»). The learner decides when to go on the mic,
/// after a calm line («طمأنة قبل الكلام», «تقليل قلق الكلام»). Chat is fixed
/// phrases and reactions («أمان الرسايل»), with «بلّغ عن محتوى» one tap
/// away. Gifts have a fixed price shown before sending («هدايا اللايف»).
/// When the teacher ends the class, everyone moves to the end screen
/// («مفيش مسار مقطوع»).
class LiveRoomScreen extends ConsumerWidget {
  const new({required this.classId, super.key});

  final String classId;

  void _snack(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final provider = liveRoomViewModelProvider(classId);
    final vm = ref.read(provider.notifier);
    ref.listen(provider, (before, now) {
      final ended = now.value?.ended ?? false;
      if (ended && !(before?.value?.ended ?? false)) {
        final teacher = now.value!.info.isTeacher;
        context.pushReplacement(
          '/live/ended/$classId${teacher ? '?role=teacher' : ''}',
        );
      }
    });
    final state = ref.watch(provider);

    void leave() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(state.value?.info.isTeacher ?? false ? '/teacher' : '/live');
      }
    }

    Future<void> report() async {
      final reason = await showReportSheet(context);
      if (reason == null || !context.mounted) return;
      final r = await vm.report(reason);
      if (!context.mounted) return;
      _snack(context, switch (r) {
        Ok() => l.liveReportThanks,
        Err(:final failure) => failureMessage(l, failure),
      });
    }

    Future<void> mic() async {
      final step = await vm.tapMic();
      if (step != MicStep.ask || !context.mounted) return;
      final allow = await confirmRoom(
        context,
        question: l.liveMicWhy,
        yes: l.exSpeakMicAllow,
        no: l.exSpeakMicLater,
      );
      await vm.answerMicAsk(allow: allow);
    }

    Future<void> chat() async {
      final id = await showPhraseSheet(context);
      if (id == null) return;
      final r = await vm.say(id);
      if (r case Err(:final failure) when context.mounted) {
        _snack(context, failureMessage(l, failure));
      }
    }

    Future<void> reactions() async {
      final id = await showReactionSheet(context);
      if (id != null) await vm.react(id);
    }

    Future<void> gift() async {
      final list = await vm.gifts();
      if (!context.mounted) return;
      switch (list) {
        case Err(:final failure):
          _snack(context, failureMessage(l, failure));
        case Ok(:final value):
          final picked = await showGiftSheet(context, value);
          if (picked == null || !context.mounted) return;
          final ok = await confirmRoom(
            context,
            question: l.liveGiftConfirm(picked.nameAr, picked.priceGems),
            yes: l.liveGiftSend,
            no: l.shopNotNow,
          );
          if (!ok) return;
          final r = await vm.sendGift(picked.id);
          if (!context.mounted) return;
          _snack(context, switch (r) {
            Ok() => l.liveGiftSent,
            Err(:final failure) => failureMessage(l, failure),
          });
      }
    }

    Future<void> endClass() async {
      final ok = await confirmRoom(
        context,
        question: l.liveEndConfirm,
        yes: l.liveEndYes,
        no: l.liveKeep,
      );
      if (!ok) return;
      final r = await vm.endClass();
      if (r case Err(:final failure) when context.mounted) {
        _snack(context, failureMessage(l, failure));
      }
    }

    return Scaffold(
      body: SafeArea(
        child: switch (state) {
          AsyncData(:final value) => _Room(
            state: value,
            onLeave: leave,
            onReport: report,
            onEnd: value.info.isTeacher ? endClass : null,
            bar: RoomBar(
              micOn: value.micOn,
              handUp: value.handUp,
              onChat: chat,
              onReact: reactions,
              onMic: mic,
              onHand: value.info.isTeacher ? null : vm.toggleHand,
              onGift: value.info.isTeacher ? null : gift,
            ),
          ),
          AsyncError(:final error) => RoomUnavailable(
            failure: error is LiveRoomJoinError
                ? error.failure
                : const UnexpectedFailure(),
            onRetry: () => ref.invalidate(provider),
            onPractice: () => context.go('/ai'),
            onBack: leave,
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _Room extends StatelessWidget {
  const new({
    required this.state,
    required this.onLeave,
    required this.onReport,
    required this.bar,
    this.onEnd,
  });

  final LiveRoomUiState state;
  final VoidCallback onLeave;
  final VoidCallback onReport;
  final VoidCallback? onEnd;
  final Widget bar;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final video = state.video;
    return Column(
      children: [
        RoomHeader(
          info: state.info,
          onLeave: onLeave,
          onReport: onReport,
          onEnd: onEnd,
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: m.space4,
              vertical: m.space2,
            ),
            children: [
              if (video != null)
                StreamBuilder<Widget?>(
                  stream: video.teacherVideo,
                  builder: (context, snap) => snap.data == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: EdgeInsetsDirectional.only(bottom: m.space3),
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
              SeatsPanel(info: state.info, seats: state.seats),
              SizedBox(height: m.space2),
              Text(
                state.info.isTeacher
                    ? l.liveTeacherCameraNote
                    : l.liveCameraNote,
                style: text.bodySmall?.copyWith(color: c.inkMuted),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: m.space3),
              RoomWelcomeCard(onReport: onReport),
              SizedBox(height: m.space3),
              for (final msg in state.messages) RoomMessageTile(message: msg),
              if (!state.info.isTeacher)
                Text(
                  l.liveReassure,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: c.inkMuted),
                ),
            ],
          ),
        ),
        bar,
      ],
    );
  }
}
