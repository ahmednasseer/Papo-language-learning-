import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/auth_service.dart';
import 'package:papo/data/services/live_service.dart';

/// A teacher application as the Papo team reviews it (ADR-0035).
final class TeacherApplicationView {
  const new({
    required this.userId,
    required this.name,
    required this.levels,
    required this.kinds,
    required this.certificate,
    required this.status,
    required this.appliedAt,
  });
  final String userId;
  final String name;
  final String levels;
  final String kinds;
  final String certificate;
  final TeacherStatus status;
  final DateTime appliedAt;
}

/// The admin journey: list teacher applications, approve or reject.
/// The server decides who is an admin (a Firebase custom claim or an
/// allow-list); the app only hides the door from everyone else.
abstract interface class AdminService {
  /// True only when the server says this user is an admin.
  Future<bool> isAdmin();
  Future<Result<List<TeacherApplicationView>>> applications();

  /// [note] is shown to the teacher on a rejection.
  Future<Result<void>> decide(
    String userId, {
    required bool approve,
    String note = '',
  });
}

class NoBackendAdminService implements AdminService {
  const new();
  @override
  Future<bool> isAdmin() async => false;
  @override
  Future<Result<List<TeacherApplicationView>>> applications() async =>
      const Err(NotSetUpFailure());
  @override
  Future<Result<void>> decide(
    String userId, {
    required bool approve,
    String note = '',
  }) async => const Err(NotSetUpFailure());
}

/// `/v1/admin/*` on API Gateway.
class AwsAdminService implements AdminService {
  new({
    required this._baseUrl,
    required this._auth,
    required this._logger,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final Uri _baseUrl;
  final AuthService _auth;
  final AppLogger _logger;
  final http.Client _client;

  Future<Result<Map<String, Object?>>> _post(
    String route, [
    Map<String, Object?> body = const {},
  ]) async {
    final token = await _auth.idToken();
    if (token == null) return const Err(OfflineFailure());
    try {
      final r = await _client
          .post(
            _baseUrl.resolve('v1/admin/$route'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (r.statusCode == 403) return const Err(PermissionDeniedFailure());
      if (r.statusCode >= 500 || r.statusCode == 401) {
        return const Err(OfflineFailure());
      }
      if (r.statusCode != 200) return const Err(UnexpectedFailure());
      return Ok((jsonDecode(r.body) as Map).cast<String, Object?>());
    } on Object catch (e) {
      _logger.warn('admin call failed', {'failure': '${e.runtimeType}'});
      return const Err(OfflineFailure());
    }
  }

  @override
  Future<bool> isAdmin() async => switch (await _post('me')) {
    Ok(:final value) => value['admin'] == true,
    Err() => false,
  };

  @override
  Future<Result<List<TeacherApplicationView>>> applications() async =>
      switch (await _post('applications')) {
        Err(:final failure) => Err(failure),
        Ok(:final value) => Ok([
          for (final raw
              in (value['applications'] as List<Object?>? ?? const []))
            () {
              final a = (raw! as Map).cast<String, Object?>();
              return TeacherApplicationView(
                userId: a['userId']! as String,
                name: a['name'] as String? ?? '',
                levels: a['levels'] as String? ?? '',
                kinds: a['kinds'] as String? ?? '',
                certificate: a['certificate'] as String? ?? '',
                status: TeacherStatus.fromServer(a['status']),
                appliedAt:
                    DateTime.tryParse(a['appliedAt'] as String? ?? '')
                        ?.toLocal() ??
                    DateTime.fromMillisecondsSinceEpoch(0),
              );
            }(),
        ]),
      };

  @override
  Future<Result<void>> decide(
    String userId, {
    required bool approve,
    String note = '',
  }) async => switch (await _post('decide', {
    'userId': userId,
    'approve': approve,
    'note': note,
  })) {
    Err(:final failure) => Err(failure),
    Ok() => const Ok(null),
  };
}
