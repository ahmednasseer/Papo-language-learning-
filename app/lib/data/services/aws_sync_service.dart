import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/outbox/outbox_store.dart';
import 'package:papo/data/services/auth_service.dart';
import 'package:papo/data/services/sync_service.dart';

/// `POST /v1/sync` on API Gateway (ADR-0006, ADR-0007). The Firebase ID
/// token goes in the Authorization header; the server takes the user id
/// from that token only («user ID من التوكن»).
class AwsSyncService implements SyncService {
  new({
    required this._baseUrl,
    required this._auth,
    required this._logger,
    required this._appBuild,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final Uri _baseUrl;
  final AuthService _auth;
  final AppLogger _logger;
  final int _appBuild;
  final http.Client _client;

  @override
  Future<Result<void>> deleteMyData() async {
    final token = await _auth.idToken();
    if (token == null) return const Ok(null);
    try {
      final r = await _client
          .delete(
            _baseUrl.resolve('v1/me'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 20));
      return r.statusCode == 200 || r.statusCode == 204
          ? const Ok(null)
          : const Err(OfflineFailure());
    } on Object {
      return const Err(OfflineFailure());
    }
  }

  @override
  Future<Result<SyncAck>> push(List<OutboxEvent> batch) async {
    final token = await _auth.idToken();
    // Not signed in yet («أول درس قبل الحساب»): events wait on the device.
    if (token == null) return const Err(OfflineFailure());
    try {
      final response = await _client
          .post(
            _baseUrl.resolve('v1/sync'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'appBuild': _appBuild,
              'events': [
                for (final e in batch)
                  {
                    'eventId': e.eventId,
                    'seq': e.seq,
                    'type': e.type,
                    'schemaVersion': e.schemaVersion,
                    'createdAt': e.createdAt.toUtc().toIso8601String(),
                    'payload': e.payload,
                  },
              ],
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        _logger.warn('sync http', {'count': response.statusCode});
        return const Err(OfflineFailure());
      }
      final body = (jsonDecode(response.body) as Map).cast<String, Object?>();
      return Ok(
        SyncAck(
          acceptedIds: [
            for (final id in body['accepted']! as List<Object?>) id! as String,
          ],
          rejected: (body['rejected'] as Map? ?? const {})
              .cast<String, String>(),
          serverXp: body['xp'] as int?,
          serverStreak: body['streak'] as int?,
          minSupportedBuild: body['minSupportedBuild'] as int?,
        ),
      );
    } on Object catch (e) {
      _logger.warn('sync failed', {'failure': '${e.runtimeType}'});
      return const Err(OfflineFailure());
    }
  }
}
