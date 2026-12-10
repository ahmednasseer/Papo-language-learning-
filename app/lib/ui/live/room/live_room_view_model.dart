import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/data/services/recorder_service.dart';
import 'package:papo/ui/live/teacher/teacher_view_model.dart';

/// What the room screen draws (P11).
final class LiveRoomUiState {
  const new({
    required this.info,
    required this.seats,
    required this.messages,
    required this.micOn,
    required this.handUp,
    required this.ended,
    this.video,
  });

  final RoomInfo info;
  final List<RoomSeat> seats;

  /// The last messages, oldest first (fixed phrases and reactions only).
  final List<RoomMessage> messages;
  final bool micOn;
  final bool handUp;

  /// The teacher ended the class; the screen moves to the end screen.
  final bool ended;

  /// Only the teacher is on camera («أقل بيانات شخصية»).
  final LiveVideoSurface? video;

  LiveRoomUiState copyWith({
    List<RoomSeat>? seats,
    List<RoomMessage>? messages,
    bool? micOn,
    bool? handUp,
    bool? ended,
  }) => LiveRoomUiState(
    info: info,
    seats: seats ?? this.seats,
    messages: messages ?? this.messages,
    micOn: micOn ?? this.micOn,
    handUp: handUp ?? this.handUp,
    ended: ended ?? this.ended,
    video: video,
  );
}

/// Why the room did not open; the screen says what happened and what to do.
final class LiveRoomJoinError implements Exception {
  const new(this.failure);
  final AppFailure failure;
}

/// How a mic tap should go: ask first («طمأنة قبل الكلام»), or go.
enum MicStep { ask, toggled, refused }

/// The live room (P11) on ZEGOCLOUD (ADR-0011): seats, mic, hand, the
/// fixed-phrase chat, reactions, gifts and, for the teacher, ending the
/// class.
class LiveRoomViewModel extends AsyncNotifier<LiveRoomUiState> {
  new(this.classId);

  final String classId;
  static const int _keepMessages = 30;

  LiveRoomConnection? _room;
  bool _micAsked = false;

  @override
  Future<LiveRoomUiState> build() async {
    final live = ref.watch(liveServiceProvider);
    final joined = await live.join(classId);
    final room = switch (joined) {
      Ok(:final value) => value,
      Err(:final failure) => throw LiveRoomJoinError(failure),
    };
    _room = room;
    final seatsSub = room.seats.listen((s) {
      final now = state.value;
      if (now != null) state = AsyncData(now.copyWith(seats: s));
    });
    final messagesSub = room.messages.listen((m) {
      final now = state.value;
      if (now == null) return;
      final all = [...now.messages, m];
      state = AsyncData(
        now.copyWith(
          messages: all.length > _keepMessages
              ? all.sublist(all.length - _keepMessages)
              : all,
        ),
      );
    });
    unawaited(
      room.ended.then((_) {
        final now = state.value;
        if (now != null && ref.mounted) {
          state = AsyncData(now.copyWith(ended: true));
        }
      }),
    );
    ref.onDispose(() {
      unawaited(seatsSub.cancel());
      unawaited(messagesSub.cancel());
      unawaited(room.leave());
    });
    return LiveRoomUiState(
      info: room.info,
      seats: const [],
      messages: const [],
      micOn: false,
      handUp: false,
      ended: false,
      video: room is LiveVideoSurface ? room as LiveVideoSurface : null,
    );
  }

  /// First mic tap without permission: the screen shows the calm line
  /// first («طمأنة قبل الكلام»).
  Future<MicStep> tapMic() async {
    final now = state.value;
    if (now == null) return MicStep.refused;
    if (!now.micOn &&
        !_micAsked &&
        !await ref.read(recorderServiceProvider).hasPermission()) {
      return MicStep.ask;
    }
    return _setMic(!now.micOn);
  }

  /// After the calm line: [allow] is the learner's answer.
  Future<MicStep> answerMicAsk({required bool allow}) async {
    _micAsked = true;
    if (!allow) return MicStep.refused;
    final granted = await ref.read(recorderServiceProvider).requestPermission();
    if (granted != MicPermission.granted) return MicStep.refused;
    return _setMic(true);
  }

  Future<MicStep> _setMic(bool on) async {
    final r = await _room?.setMic(on: on);
    final now = state.value;
    if (r is! Ok<void> || now == null) return MicStep.refused;
    state = AsyncData(now.copyWith(micOn: on));
    return MicStep.toggled;
  }

  Future<void> toggleHand() async {
    final now = state.value;
    if (now == null) return;
    final r = await _room?.raiseHand(up: !now.handUp);
    if (r is Ok<void>) state = AsyncData(now.copyWith(handUp: !now.handUp));
  }

  Future<Result<void>> say(String phraseId) async =>
      await _room?.say(phraseId) ?? const Err(OfflineFailure());

  Future<Result<void>> react(String reactionId) async =>
      await _room?.react(reactionId) ?? const Err(OfflineFailure());

  /// «أمان الرسايل»: report in two taps at most.
  Future<Result<void>> report(String reason) =>
      ref.read(liveServiceProvider).reportContent(classId, reason);

  Future<Result<List<LiveGift>>> gifts() =>
      ref.read(liveServiceProvider).gifts();

  /// «هدايا اللايف»: fixed price, confirmed on screen before this runs.
  Future<Result<int>> sendGift(String giftId) => ref
      .read(liveServiceProvider)
      .sendGift(
        classId,
        giftId,
        requestId: ref.read(idGeneratorProvider).newId(),
      );

  /// Teacher only: the server closes the room, then everyone is told.
  Future<Result<void>> endClass() async {
    final r = await ref.read(liveServiceProvider).endClass(classId);
    if (r is Err<void>) return r;
    await _room?.announceEnd();
    // The dashboard drops the ended class.
    ref.invalidate(teacherViewModelProvider);
    final now = state.value;
    if (now != null) state = AsyncData(now.copyWith(ended: true));
    return const Ok(null);
  }
}

final liveRoomViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<LiveRoomViewModel, LiveRoomUiState, String>(LiveRoomViewModel.new);
