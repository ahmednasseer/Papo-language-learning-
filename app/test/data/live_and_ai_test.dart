import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/ai_service.dart';
import 'package:papo/data/services/auth_service.dart';
import 'package:papo/data/services/aws_live_service.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/data/services/zego/zego_engine.dart';
import 'package:papo/data/services/zego/zego_room_connection.dart';
import 'package:papo/domain/engine/feature_schedule.dart';

import '../../testing/fakes.dart';

class _SignedIn extends OfflineAuthService {
  const new();
  @override
  Future<String?> idToken() async => 'firebase-token';
}

AppLogger _logger() => AppLogger(sink: RecordingLogSink());

const _ticket = ZegoJoinTicket(
  appId: 42,
  roomId: 'class_c1',
  userId: 'me',
  userName: 'learner-2',
  token: '04token',
  teacherUserId: 'teacher',
  isTeacher: false,
  maxMembers: 7,
);

/// ZEGOCLOUD behind `LiveRoomConnection` (ADR-0011), tested with a fake engine.
void main() {
  group('ZegoRoomConnection', () {
    late FakeZegoEngine engine;
    late ZegoRoomConnection room;
    var renewals = 0;

    setUp(() async {
      engine = FakeZegoEngine();
      renewals = 0;
      room = ZegoRoomConnection(
        engine: engine,
        ticket: _ticket,
        logger: _logger(),
        renewToken: () async {
          renewals++;
          return const Ok('04fresh');
        },
      );
    });

    test('logs in with the alias and room size 6 + teacher '
        '(«اللايف 6 بالكتير», «أقل بيانات شخصية»)', () async {
      expect(await room.connect(), isA<Ok<void>>());
      expect(engine.calls, ['create:42', 'login:class_c1:learner-2:7']);
      final seats = await room.seats.first;
      expect(seats.single.isMe, isTrue);
      expect(seats.single.micOn, isFalse);
    });

    test('mic on publishes audio only, camera off; mic off '
        'stops it («طمأنة قبل الكلام»)', () async {
      await room.connect();
      await room.setMic(on: true);
      expect(engine.calls, contains('publish:class_c1_me:camera=false'));
      expect(engine.calls.last, 'mute:false');
      await room.setMic(on: false);
      expect(engine.calls.sublist(engine.calls.length - 2), [
        'mute:true',
        'stopPublish',
      ]);
    });

    test('others, the teacher video, hands and token renewal', () async {
      await room.connect();
      final updates = <List<RoomSeat>>[];
      final sub = room.seats.listen(updates.add);
      engine
        ..push(
          const ZegoUsersChanged(
            added: true,
            users: [('teacher', 'Frau Weber'), ('u3', 'learner-3')],
          ),
        )
        ..push(
          const ZegoStreamsChanged(
            added: true,
            streams: [('teacher', 's-t'), ('u3', 's-3')],
          ),
        )
        ..push(
          const ZegoCommandReceived(
            fromUserId: 'u3',
            command: '{"t":"hand","up":true}',
          ),
        )
        ..push(const ZegoTokenWillExpire());
      await pumpEventQueue();
      final seats = updates.last;
      expect(seats.first.isTeacher, isTrue);
      expect(seats.firstWhere((s) => s.alias == 'learner-3').micOn, isTrue);
      expect(seats.firstWhere((s) => s.alias == 'learner-3').handUp, isTrue);
      expect(engine.calls, containsAll(['play:s-t:7', 'play:s-3:-', 'renew']));
      expect(renewals, 1);
      expect(engine.lastToken, '04fresh');

      await room.raiseHand(up: true);
      expect(engine.calls.last, 'cmd:{"t":"hand","up":true}');
      await sub.cancel();
    });

    test('a refused login is an error and the engine is closed', () async {
      engine.loginCode = 1002033;
      expect(await room.connect(), isErr<OfflineFailure>());
      expect(engine.destroyed, isTrue);
    });

    test('leaving logs out and destroys the engine', () async {
      await room.connect();
      await room.setMic(on: true);
      await room.leave();
      expect(engine.calls, containsAll(['stopPublish', 'logout']));
      expect(engine.destroyed, isTrue);
    });
  });

  group('AwsLiveService', () {
    test(
      'join gets a short token from the backend, then connects ZEGO',
      () async {
        final engine = FakeZegoEngine();
        final calls = <String>[];
        final live = AwsLiveService(
          baseUrl: Uri.parse('https://api.example/'),
          auth: const _SignedIn(),
          logger: _logger(),
          engineFactory: () => engine,
          client: MockClient((req) async {
            calls.add(req.url.path);
            expect(req.headers['Authorization'], 'Bearer firebase-token');
            return switch (req.url.path) {
              '/v1/live/token' => http.Response(
                jsonEncode({
                  'appId': 42,
                  'roomId': 'class_c1',
                  'userId': 'me',
                  'userName': 'learner-2',
                  'token': '04abc',
                  'teacherUserId': 'teacher',
                  'isTeacher': false,
                  'maxMembers': 7,
                }),
                200,
              ),
              '/v1/live/gift' => http.Response(
                jsonEncode({'ok': false, 'reason': 'not_enough_gems'}),
                409,
              ),
              _ => http.Response('{}', 404),
            };
          }),
        );
        final r = await live.join('c1');
        expect(r, isA<Ok<LiveRoomConnection>>());
        expect(engine.lastToken, '04abc');
        expect(
          await live.sendGift('c1', 'gift-tea', requestId: 'req-1'),
          isErr<NotEnoughGemsFailure>(),
        );
        expect(calls, ['/v1/live/token', '/v1/live/gift']);
      },
    );
  });

  group('AwsAiService (ADR-0010)', () {
    AwsAiService ai(Map<String, Object?> status, {int chatCode = 200}) =>
        AwsAiService(
          baseUrl: Uri.parse('https://api.example/'),
          auth: const _SignedIn(),
          logger: _logger(),
          client: MockClient(
            (req) async => switch (req.url.path) {
              '/v1/ai/status' => http.Response(jsonEncode(status), 200),
              '/v1/ai/chat' => http.Response(
                jsonEncode({'error': 'user_limit'}),
                chatCode,
              ),
              _ => http.Response('{}', 200),
            },
          ),
        );

    test('status names the company and the free turns left', () async {
      final s = await ai({
        'enabled': true,
        'consent': false,
        'provider': 'Amazon Web Services (Amazon Bedrock)',
        'turnsLeft': 20,
      }).status();
      expect(s.availability, AiAvailability.needsConsent);
      expect(s.providerName, contains('Amazon'));
      expect(s.turnsLeft, 20);
    });

    test(
      'a used-up budget is its own state and failure, not "offline"',
      () async {
        final none = await ai({
          'enabled': true,
          'consent': true,
          'turnsLeft': 0,
        }).status();
        expect(none.availability, AiAvailability.dailyLimit);
        final r = await ai({}, chatCode: 429).send(
          scenario: 'cafe',
          level: 'A1',
          history: const [AiTurn(fromLearner: true, text: 'Hallo')],
        );
        expect(r, isErr<DailyLimitFailure>());
      },
    );

    test('«الميزات بالجواهر مش بالأيام»: an unpaid day shows the server '
        'price; 402 is "not enough gems"', () async {
      final s = await ai({
        'enabled': true,
        'consent': true,
        'turnsLeft': 20,
        'access': {'open': false, 'reason': 'locked', 'price': 15, 'gems': 9},
      }).status();
      expect(s.availability, AiAvailability.needsGems);
      expect(s.access.price, 15);
      expect(s.access.missing, 6);
      final trial = await ai({
        'enabled': true,
        'consent': true,
        'turnsLeft': 20,
        'access': {'open': true, 'reason': 'trial', 'price': 0, 'gems': 0},
      }).status();
      expect(trial.availability, AiAvailability.available);
      expect(trial.access.reason, AccessReason.trial);
      final r = await ai({}, chatCode: 402).send(
        scenario: 'cafe',
        level: 'A1',
        history: const [AiTurn(fromLearner: true, text: 'Hallo')],
      );
      expect(r, isErr<NotEnoughGemsFailure>());
    });
  });
}
