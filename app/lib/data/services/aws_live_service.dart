import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/auth_service.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/data/services/zego/zego_engine.dart';
import 'package:papo/data/services/zego/zego_room_connection.dart';

/// `/v1/live/*` on API Gateway (ADR-0011). Booking and gifts are paid from
/// the server balance (ADR-0004, «هدايا اللايف»); joining gets a short ZEGO
/// token.
class AwsLiveService implements LiveService {
  new({
    required this._baseUrl,
    required this._auth,
    required this._logger,
    required this._engineFactory,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final Uri _baseUrl;
  final AuthService _auth;
  final AppLogger _logger;
  final ZegoEngine Function() _engineFactory;
  final http.Client _client;

  Future<Result<(int, Map<String, Object?>)>> _post(
    String route, [
    Map<String, Object?> body = const {},
  ]) async {
    final token = await _auth.idToken();
    if (token == null) return const Err(OfflineFailure());
    try {
      final r = await _client
          .post(
            _baseUrl.resolve('v1/live/$route'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (r.statusCode >= 500 || r.statusCode == 401) {
        return const Err(OfflineFailure());
      }
      return Ok((
        r.statusCode,
        (jsonDecode(r.body) as Map).cast<String, Object?>(),
      ));
    } on Object catch (e) {
      _logger.warn('live call failed', {'failure': '${e.runtimeType}'});
      return const Err(OfflineFailure());
    }
  }

  static AppFailure _refused(Map<String, Object?> body) =>
      switch (body['reason']) {
        'not_enough_gems' => const NotEnoughGemsFailure(),
        _ => const UnexpectedFailure(),
      };

  @override
  Future<Result<List<LiveClass>>> classes() async {
    final r = await _post('classes');
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(value: (_, final body)) => Ok(_classList(body['classes'])),
    };
  }

  static List<LiveClass> _classList(Object? raw) => [
    for (final item in (raw as List<Object?>? ?? const []))
      () {
        final c = (item! as Map).cast<String, Object?>();
        return LiveClass(
          id: c['id']! as String,
          titleAr: c['titleAr'] as String? ?? '',
          titleDe: c['titleDe'] as String? ?? '',
          level: c['level'] as String? ?? 'A1',
          teacherName: c['teacherName'] as String? ?? '',
          teacherRating: (c['teacherRating'] as num?)?.toDouble() ?? 0,
          startsAt: DateTime.parse(c['startsAt']! as String).toLocal(),
          seatsTaken: (c['seatsTaken'] as num?)?.toInt() ?? 0,
          seatsMax: (c['seatsMax'] as num?)?.toInt() ?? 6,
          priceGems: (c['priceGems'] as num?)?.toInt() ?? 0,
          booked: c['booked'] == true,
          kind: LiveKind.fromServer(c['kind']),
          teacherBio: c['teacherBio'] as String? ?? '',
          teacherStudents: (c['teacherStudents'] as num?)?.toInt() ?? 0,
        );
      }(),
  ];

  @override
  Future<Result<TeacherState>> teacherState() async {
    final r = await _post('teacher-status');
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(value: (200, final b)) => Ok(
        TeacherState(
          status: TeacherStatus.fromServer(b['status']),
          name: b['name'] as String? ?? '',
          note: b['note'] as String? ?? '',
          classes: _classList(b['classes']),
        ),
      ),
      Ok() => const Err(UnexpectedFailure()),
    };
  }

  @override
  Future<Result<LiveClass>> createClass(NewClass c) async {
    final r = await _post('create-class', {
      'titleAr': c.titleAr,
      'titleDe': c.titleDe,
      'level': c.level,
      'startsAt': c.startsAt.toUtc().toIso8601String(),
      'seatsMax': c.seatsMax,
      'priceGems': c.priceGems,
      'kind': c.kind.name,
    });
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(value: (200, final b)) => Ok(_classList([b['class']]).single),
      Ok(value: (403, _)) => const Err(PermissionDeniedFailure()),
      Ok(value: (_, final b)) => Err(switch (b['reason']) {
        'bad_title' => const CreateClassFailure(CreateClassRefusal.title),
        'bad_level' => const CreateClassFailure(CreateClassRefusal.level),
        'bad_time' => const CreateClassFailure(CreateClassRefusal.time),
        'bad_seats' => const CreateClassFailure(CreateClassRefusal.seats),
        'bad_price' => const CreateClassFailure(CreateClassRefusal.price),
        'overlap' => const CreateClassFailure(CreateClassRefusal.overlap),
        _ => const UnexpectedFailure(),
      }),
    };
  }

  @override
  Future<Result<void>> endClass(String classId) async {
    final r = await _post('end-class', {'classId': classId});
    return switch (r) {
      Err(:final failure) => Err(failure),
      // Already ended counts as done: the room is closed either way.
      Ok(value: (200, _)) || Ok(value: (409, _)) => const Ok(null),
      Ok() => const Err(PermissionDeniedFailure()),
    };
  }

  @override
  Future<Result<List<LiveGift>>> gifts() async {
    final r = await _post('classes');
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(value: (_, final body)) => Ok([
        for (final raw in (body['gifts'] as List<Object?>? ?? const []))
          () {
            final g = (raw! as Map).cast<String, Object?>();
            return LiveGift(
              id: g['id']! as String,
              nameAr: g['nameAr'] as String? ?? '',
              priceGems: (g['price']! as num).toInt(),
              icon: g['icon'] as String? ?? 'tea',
            );
          }(),
      ]),
    };
  }

  Future<Result<void>> _simple(String route, Map<String, Object?> body) async {
    final r = await _post(route, body);
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(value: (200, _)) => const Ok(null),
      Ok(value: (_, final b)) => Err(_refused(b)),
    };
  }

  @override
  Future<Result<void>> book(String classId) =>
      _simple('book', {'classId': classId});

  @override
  Future<Result<void>> cancel(String classId) =>
      _simple('cancel', {'classId': classId});

  @override
  Future<Result<void>> reportContent(String classId, String reason) =>
      _simple('report', {'classId': classId, 'reason': reason});

  @override
  Future<Result<void>> applyAsTeacher({
    required String name,
    required String levels,
    required String kinds,
    required String certificate,
  }) => _simple('apply', {
    'name': name,
    'levels': levels,
    'kinds': kinds,
    'certificate': certificate,
  });

  @override
  Future<Result<int>> sendGift(
    String classId,
    String giftId, {
    required String requestId,
  }) async {
    final r = await _post('gift', {
      'classId': classId,
      'giftId': giftId,
      'requestId': requestId,
    });
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(value: (200, final b)) => Ok((b['gems'] as num?)?.toInt() ?? 0),
      Ok(value: (_, final b)) => Err(_refused(b)),
    };
  }

  Future<Result<ZegoJoinTicket>> _ticket(String classId) async {
    final r = await _post('token', {'classId': classId});
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(value: (200, final b)) => Ok(ZegoJoinTicket.fromJson(b)),
      Ok() => const Err(PermissionDeniedFailure()),
    };
  }

  @override
  Future<Result<LiveRoomConnection>> join(String classId) async {
    final ticket = await _ticket(classId);
    switch (ticket) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        final room = ZegoRoomConnection(
          engine: _engineFactory(),
          ticket: value,
          logger: _logger,
          renewToken: () async => switch (await _ticket(classId)) {
            Ok(:final value) => Ok(value.token),
            Err(:final failure) => Err(failure),
          },
        );
        return switch (await room.connect()) {
          Ok() => Ok(room),
          Err(:final failure) => Err(failure),
        };
    }
  }

  @override
  Future<Result<List<TeacherNote>>> notesFromLastClass() async {
    final r = await _post('notes');
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(value: (_, final b)) => Ok([
        for (final raw in (b['notes'] as List<Object?>? ?? const []))
          () {
            final n = (raw! as Map).cast<String, Object?>();
            return TeacherNote(
              original: n['original'] as String? ?? '',
              fixed: n['fixed'] as String? ?? '',
              classTitleAr: n['classTitleAr'] as String? ?? '',
            );
          }(),
      ]),
    };
  }
}
