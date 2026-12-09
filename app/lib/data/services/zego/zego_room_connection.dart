import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/data/services/zego/zego_engine.dart';

/// What `/v1/live/token` returns (ADR-0011). Short-lived; no secret.
final class ZegoJoinTicket {
  const new({
    required this.appId,
    required this.roomId,
    required this.userId,
    required this.userName,
    required this.token,
    required this.teacherUserId,
    required this.isTeacher,
    required this.maxMembers,
  });

  factory fromJson(Map<String, Object?> j) => ZegoJoinTicket(
    appId: (j['appId']! as num).toInt(),
    roomId: j['roomId']! as String,
    userId: j['userId']! as String,
    userName: j['userName']! as String,
    token: j['token']! as String,
    teacherUserId: j['teacherUserId']! as String,
    isTeacher: j['isTeacher'] == true,
    maxMembers: (j['maxMembers'] as num?)?.toInt() ?? 7,
  );

  final int appId;
  final String roomId;
  final String userId;

  /// An alias such as `learner-2`, never the real name («أقل بيانات شخصية»).
  final String userName;
  final String token;
  final String teacherUserId;
  final bool isTeacher;

  /// «اللايف 6 بالكتير»: 6 learners + the teacher.
  final int maxMembers;
}

/// A live class on ZEGOCLOUD (ADR-0011).
/// - Learners are audio only; the camera stays off («أقل بيانات شخصية»). Only
/// the
///   teacher publishes video.
/// - The mic is off on entry; the learner turns it on («طمأنة قبل الكلام»,
/// «تقليل قلق الكلام»).
/// - Raised hands go as a small room command, never as audio.
/// - The token is renewed from the backend before it runs out.
class ZegoRoomConnection implements LiveRoomConnection, LiveVideoSurface {
  new({
    required this._engine,
    required this._ticket,
    required this._renewToken,
    required this._logger,
  });

  final ZegoEngine _engine;
  final ZegoJoinTicket _ticket;
  final Future<Result<String>> Function() _renewToken;
  final AppLogger _logger;

  final Map<String, String> _users = {};
  final Map<String, String> _streamOf = {};
  final Set<String> _hands = {};
  bool _micOn = false;
  bool _publishing = false;
  bool _left = false;
  StreamSubscription<ZegoRoomEvent>? _sub;

  final StreamController<List<RoomSeat>> _seats = StreamController.broadcast();
  final StreamController<Widget?> _teacherVideo = StreamController.broadcast();
  List<RoomSeat> _lastSeats = const [];

  String get _myStream => '${_ticket.roomId}_${_ticket.userId}';

  @override
  Stream<List<RoomSeat>> get seats async* {
    yield _lastSeats;
    yield* _seats.stream;
  }

  @override
  Stream<Widget?> get teacherVideo => _teacherVideo.stream;

  /// Creates the engine and logs in. `Err` if ZEGO refuses.
  Future<Result<void>> connect() async {
    try {
      await _engine.create(_ticket.appId);
      _sub = _engine.events.listen(_onEvent);
      final code = await _engine.login(
        roomId: _ticket.roomId,
        userId: _ticket.userId,
        userName: _ticket.userName,
        token: _ticket.token,
        maxMembers: _ticket.maxMembers,
      );
      if (code != 0) {
        _logger.warn('live login refused', {'code': code});
        await _close();
        return const Err(OfflineFailure());
      }
      _users[_ticket.userId] = _ticket.userName;
      _emit();
      return const Ok(null);
    } on Object catch (e) {
      _logger.warn('live connect failed', {'failure': '${e.runtimeType}'});
      await _close();
      return const Err(OfflineFailure());
    }
  }

  Future<void> _onEvent(ZegoRoomEvent e) async {
    switch (e) {
      case ZegoUsersChanged(:final added, :final users):
        for (final (id, name) in users) {
          if (added) {
            _users[id] = name;
          } else {
            _users.remove(id);
            _hands.remove(id);
          }
        }
      case ZegoStreamsChanged(:final added, :final streams):
        for (final (userId, streamId) in streams) {
          if (added) {
            _streamOf[userId] = streamId;
            await _play(userId, streamId);
          } else {
            _streamOf.remove(userId);
            await _engine.stopPlaying(streamId);
            if (userId == _ticket.teacherUserId) _teacherVideo.add(null);
          }
        }
      case ZegoCommandReceived(:final fromUserId, :final command):
        _onCommand(fromUserId, command);
      case ZegoTokenWillExpire():
        final r = await _renewToken();
        if (r case Ok(:final value)) {
          await _engine.renewToken(_ticket.roomId, value);
        }
      case ZegoDisconnected():
        _users.removeWhere((id, _) => id != _ticket.userId);
        _streamOf.clear();
    }
    _emit();
  }

  Future<void> _play(String userId, String streamId) async {
    if (userId != _ticket.teacherUserId) {
      await _engine.startPlaying(streamId);
      return;
    }
    final view = await _engine.createView(
      (viewId) => unawaited(_engine.startPlaying(streamId, viewId: viewId)),
    );
    if (view == null) {
      await _engine.startPlaying(streamId);
    } else {
      _teacherVideo.add(view);
    }
  }

  void _onCommand(String from, String raw) {
    try {
      final j = (jsonDecode(raw) as Map).cast<String, Object?>();
      if (j['t'] == 'hand') {
        if (j['up'] == true) {
          _hands.add(from);
        } else {
          _hands.remove(from);
        }
      }
    } on Object {
      // Not ours; ignore.
    }
  }

  void _emit() {
    if (_left) return;
    final ids = _users.keys.toList()
      ..sort((a, b) {
        if (a == _ticket.teacherUserId) return -1;
        if (b == _ticket.teacherUserId) return 1;
        return (_users[a] ?? '').compareTo(_users[b] ?? '');
      });
    _lastSeats = [
      for (final id in ids)
        RoomSeat(
          alias: _users[id] ?? '',
          isTeacher: id == _ticket.teacherUserId,
          micOn: id == _ticket.userId ? _micOn : _streamOf.containsKey(id),
          handUp: _hands.contains(id),
          isMe: id == _ticket.userId,
        ),
    ];
    _seats.add(_lastSeats);
  }

  @override
  Future<Result<void>> setMic({required bool on}) async {
    try {
      if (on && !_publishing) {
        await _engine.startPublishing(_myStream, camera: _ticket.isTeacher);
        _publishing = true;
      }
      await _engine.muteMic(mute: !on);
      if (!on && _publishing && !_ticket.isTeacher) {
        await _engine.stopPublishing();
        _publishing = false;
      }
      _micOn = on;
      _emit();
      return const Ok(null);
    } on Object catch (e) {
      _logger.warn('live mic failed', {'failure': '${e.runtimeType}'});
      return const Err(UnexpectedFailure());
    }
  }

  @override
  Future<Result<void>> raiseHand({required bool up}) async {
    final code = await _engine.sendCommand(
      _ticket.roomId,
      jsonEncode({'t': 'hand', 'up': up}),
    );
    if (code != 0) return const Err(OfflineFailure());
    if (up) {
      _hands.add(_ticket.userId);
    } else {
      _hands.remove(_ticket.userId);
    }
    _emit();
    return const Ok(null);
  }

  @override
  Future<void> leave() async {
    if (_left) return;
    try {
      if (_publishing) await _engine.stopPublishing();
      await _engine.logout(_ticket.roomId);
    } on Object {
      // Leaving must never fail loudly.
    }
    await _close();
  }

  Future<void> _close() async {
    _left = true;
    await _sub?.cancel();
    try {
      await _engine.destroy();
    } on Object {
      // Already gone.
    }
    await _seats.close();
    await _teacherVideo.close();
  }
}
