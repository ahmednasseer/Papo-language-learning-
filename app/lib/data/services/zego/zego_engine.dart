import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

/// Room events in plain Dart, so tests can drive a fake engine («interface
/// وfake لكل Repository»).
sealed class ZegoRoomEvent {
  const new();
}

final class ZegoUsersChanged extends ZegoRoomEvent {
  const new({required this.added, required this.users});
  final bool added;

  /// (userId, userName)
  final List<(String, String)> users;
}

final class ZegoStreamsChanged extends ZegoRoomEvent {
  const new({required this.added, required this.streams});
  final bool added;

  /// (userId, streamId)
  final List<(String, String)> streams;
}

final class ZegoCommandReceived extends ZegoRoomEvent {
  const new({required this.fromUserId, required this.command});
  final String fromUserId;
  final String command;
}

final class ZegoTokenWillExpire extends ZegoRoomEvent {
  const new();
}

final class ZegoDisconnected extends ZegoRoomEvent {
  const new();
}

/// The few ZEGO Express calls Papo uses (ADR-0011). Only
/// [ExpressZegoEngine] imports the SDK.
abstract interface class ZegoEngine {
  Stream<ZegoRoomEvent> get events;
  Future<void> create(int appId);

  /// 0 = logged in; anything else is ZEGO's error code.
  Future<int> login({
    required String roomId,
    required String userId,
    required String userName,
    required String token,
    required int maxMembers,
  });
  Future<void> logout(String roomId);
  Future<void> renewToken(String roomId, String token);
  Future<void> startPublishing(String streamId, {required bool camera});
  Future<void> stopPublishing();
  Future<void> muteMic({required bool mute});
  Future<void> startPlaying(String streamId, {int? viewId});
  Future<void> stopPlaying(String streamId);

  /// 0 = sent.
  Future<int> sendCommand(String roomId, String command);

  /// A video surface; [onViewId] gets the id to play a stream into.
  Future<Widget?> createView(void Function(int viewId) onViewId);
  Future<void> destroy();
}

class ExpressZegoEngine implements ZegoEngine {
  final StreamController<ZegoRoomEvent> _events = StreamController.broadcast();

  @override
  Stream<ZegoRoomEvent> get events => _events.stream;

  @override
  Future<void> create(int appId) async {
    // Token authentication: no AppSign in the app (ADR-0011).
    await ZegoExpressEngine.createEngineWithProfile(
      ZegoEngineProfile(appId, ZegoScenario.Default),
    );
    ZegoExpressEngine.onRoomUserUpdate = (roomId, type, users) => _events.add(
      ZegoUsersChanged(
        added: type == ZegoUpdateType.Add,
        users: [for (final u in users) (u.userID, u.userName)],
      ),
    );
    ZegoExpressEngine.onRoomStreamUpdate = (roomId, type, streams, extra) =>
        _events.add(
          ZegoStreamsChanged(
            added: type == ZegoUpdateType.Add,
            streams: [for (final s in streams) (s.user.userID, s.streamID)],
          ),
        );
    ZegoExpressEngine.onIMRecvCustomCommand = (roomId, from, command) => _events
        .add(ZegoCommandReceived(fromUserId: from.userID, command: command));
    ZegoExpressEngine.onRoomTokenWillExpire = (roomId, remaining) =>
        _events.add(const ZegoTokenWillExpire());
    ZegoExpressEngine.onRoomStateChanged =
        (roomId, reason, errorCode, extended) {
          if (reason == ZegoRoomStateChangedReason.KickOut ||
              reason == ZegoRoomStateChangedReason.ReconnectFailed ||
              reason == ZegoRoomStateChangedReason.LoginFailed) {
            _events.add(const ZegoDisconnected());
          }
        };
  }

  @override
  Future<int> login({
    required String roomId,
    required String userId,
    required String userName,
    required String token,
    required int maxMembers,
  }) async {
    final r = await ZegoExpressEngine.instance.loginRoom(
      roomId,
      ZegoUser(userId, userName),
      config: ZegoRoomConfig(maxMembers, true, token),
    );
    return r.errorCode;
  }

  @override
  Future<void> logout(String roomId) async {
    await ZegoExpressEngine.instance.logoutRoom(roomId);
  }

  @override
  Future<void> renewToken(String roomId, String token) =>
      ZegoExpressEngine.instance.renewToken(roomId, token);

  @override
  Future<void> startPublishing(String streamId, {required bool camera}) async {
    await ZegoExpressEngine.instance.enableCamera(camera);
    await ZegoExpressEngine.instance.startPublishingStream(streamId);
  }

  @override
  Future<void> stopPublishing() =>
      ZegoExpressEngine.instance.stopPublishingStream();

  @override
  Future<void> muteMic({required bool mute}) =>
      ZegoExpressEngine.instance.muteMicrophone(mute);

  @override
  Future<void> startPlaying(String streamId, {int? viewId}) =>
      ZegoExpressEngine.instance.startPlayingStream(
        streamId,
        canvas: viewId == null ? null : ZegoCanvas(viewId),
      );

  @override
  Future<void> stopPlaying(String streamId) =>
      ZegoExpressEngine.instance.stopPlayingStream(streamId);

  @override
  Future<int> sendCommand(String roomId, String command) async =>
      (await ZegoExpressEngine.instance.sendCustomCommand(
        roomId,
        command,
        [],
      )).errorCode;

  @override
  Future<Widget?> createView(void Function(int viewId) onViewId) =>
      ZegoExpressEngine.instance.createCanvasView(onViewId);

  @override
  Future<void> destroy() async {
    ZegoExpressEngine.onRoomUserUpdate = null;
    ZegoExpressEngine.onRoomStreamUpdate = null;
    ZegoExpressEngine.onIMRecvCustomCommand = null;
    ZegoExpressEngine.onRoomTokenWillExpire = null;
    ZegoExpressEngine.onRoomStateChanged = null;
    await ZegoExpressEngine.destroyEngine();
    await _events.close();
  }
}
