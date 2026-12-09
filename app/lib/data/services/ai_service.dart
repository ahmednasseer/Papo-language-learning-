import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/auth_service.dart';
import 'package:papo/domain/engine/feature_schedule.dart';

/// One correction, shown as original vs fixed with the difference marked
/// («نصحّح الغلط بس»). `unsure` when the second check disagreed («مراجعة تانية
/// للتصحيح»).
final class AiCorrection {
  const new({
    required this.original,
    required this.fixed,
    required this.ruleAr,
    this.unsure = false,
  });
  final String original;
  final String fixed;

  /// From the teacher-reviewed rule bank, not model-written («مراجعة تانية
  /// للتصحيح»).
  final String ruleAr;
  final bool unsure;
}

final class AiReply {
  const new({
    required this.textDe,
    required this.textAr,
    required this.corrections,
    this.audioUrl,
    this.mood,
  });
  final String textDe;
  final String textAr;

  /// The face Papo shows with this reply, from the server's fixed list
  /// (`MOODS` in backend/src/domain/ai.ts), or null.
  final String? mood;

  /// At most one recast per turn during the talk («Papo AI ما بيقاطعش»).
  final List<AiCorrection> corrections;
  final String? audioUrl;
}

final class AiTurn {
  const new({required this.fromLearner, required this.text});
  final bool fromLearner;
  final String text;
}

/// Why the AI cannot answer right now. [needsGems]: today's «يوم كلام» is
/// not paid yet («الميزات بالجواهر مش بالأيام», ADR-0020).
enum AiAvailability {
  available,
  disabled,
  needsConsent,
  needsGems,
  dailyLimit,
  offline,
}

/// What `/v1/ai/status` says (ADR-0010, ADR-0020).
final class AiStatus {
  const new({
    required this.availability,
    this.providerName = '',
    this.turnsLeft = 0,
    this.voice = false,
    this.access = const FeatureAccess(reason: AccessReason.trial),
  });
  final AiAvailability availability;

  /// Today's access from the server: Plus, paid, the free first day, or
  /// the price to pay («السعر ظاهر وثابت»).
  final FeatureAccess access;

  /// «موافقة قبل الـ AI»: the company the text goes to, named on the consent
  /// screen.
  final String providerName;

  /// Free turns left today (🔵 20 a day).
  final int turnsLeft;

  /// Whether the provider can turn speech into text.
  final bool voice;
}

/// Papo AI through the backend proxy («الكلام بطريقين», «ميزانية الـ AI»): keys
/// never reach the
/// app; the server holds the free daily budget and the model routing
/// (ADR-0010).
abstract interface class AiService {
  Future<AiStatus> status();
  Future<Result<AiReply>> send({
    required String scenario,
    required String level,
    required List<AiTurn> history,
    String? imageBase64,
  });

  /// Speech to text for a spoken turn. The server deletes the raw audio
  /// right after transcribing and never uses voiceprints («الصوت من غير بصمة»,
  /// «الصوت نصيحة مش حكم»).
  Future<Result<String>> transcribe(String audioBase64);

  /// After the session: the top 3 mistakes («Papo AI ما بيقاطعش»).
  Future<Result<List<AiCorrection>>> sessionReview(List<AiTurn> history);
  Future<Result<void>> reportReply(
    String replyText, {
    required bool wrongCorrection,
  });

  /// Pays today's «يوم كلام» at the server's price, after the learner
  /// confirmed it (ADR-0020). The server checks the balance.
  Future<Result<void>> unlockToday();

  /// «موافقة قبل الـ AI»: consent stored on the server with its version.
  Future<Result<void>> giveConsent(int version);
  Future<Result<void>> withdrawConsent();
}

class NoBackendAiService implements AiService {
  const new();

  @override
  Future<AiStatus> status() async =>
      const AiStatus(availability: AiAvailability.offline);
  @override
  Future<Result<AiReply>> send({
    required String scenario,
    required String level,
    required List<AiTurn> history,
    String? imageBase64,
  }) async => const Err(OfflineFailure());
  @override
  Future<Result<String>> transcribe(String audioBase64) async =>
      const Err(OfflineFailure());
  @override
  Future<Result<List<AiCorrection>>> sessionReview(
    List<AiTurn> history,
  ) async => const Err(OfflineFailure());
  @override
  Future<Result<void>> reportReply(
    String replyText, {
    required bool wrongCorrection,
  }) async => const Err(OfflineFailure());
  @override
  Future<Result<void>> unlockToday() async => const Err(OfflineFailure());
  @override
  Future<Result<void>> giveConsent(int version) async =>
      const Err(OfflineFailure());
  @override
  Future<Result<void>> withdrawConsent() async => const Ok(null);
}

/// `/v1/ai/*` on API Gateway. A «يوم كلام» with gems, the first day free and
/// Plus every day (ADR-0020); 402 when today is not paid, 429 once today's
/// turns are used (ADR-0010).
class AwsAiService implements AiService {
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

  Future<Map<String, String>?> _headers() async {
    final token = await _auth.idToken();
    return token == null
        ? null
        : {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          };
  }

  Future<Result<Map<String, Object?>>> _post(
    String path,
    Map<String, Object?> body,
  ) async {
    final headers = await _headers();
    if (headers == null) return const Err(OfflineFailure());
    try {
      final r = await _client
          .post(
            _baseUrl.resolve(path),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      if (r.statusCode == 429) return const Err(DailyLimitFailure());
      if (r.statusCode == 402) return const Err(NotEnoughGemsFailure());
      if (r.statusCode != 200) return const Err(OfflineFailure());
      return Ok((jsonDecode(r.body) as Map).cast<String, Object?>());
    } on Object catch (e) {
      _logger.warn('ai call failed', {'failure': '${e.runtimeType}'});
      return const Err(OfflineFailure());
    }
  }

  @override
  Future<AiStatus> status() async {
    final r = await _post('v1/ai/status', const {});
    switch (r) {
      case Err():
        return const AiStatus(availability: AiAvailability.offline);
      case Ok(:final value):
        final left = (value['turnsLeft'] as num?)?.toInt() ?? 0;
        final access = FeatureAccess.fromServer(
          (value['access'] as Map?)?.cast<String, Object?>(),
        );
        return AiStatus(
          providerName: value['provider'] as String? ?? '',
          turnsLeft: left,
          voice: value['voice'] == true,
          access: access,
          availability: value['enabled'] != true
              ? AiAvailability.disabled
              : value['consent'] != true
              ? AiAvailability.needsConsent
              : !access.open
              ? AiAvailability.needsGems
              : left <= 0
              ? AiAvailability.dailyLimit
              : AiAvailability.available,
        );
    }
  }

  static List<AiCorrection> _corrections(Object? raw) => [
    for (final c in (raw as List<Object?>? ?? const []))
      () {
        final m = (c! as Map).cast<String, Object?>();
        return AiCorrection(
          original: m['original']! as String,
          fixed: m['fixed']! as String,
          ruleAr: m['ruleAr'] as String? ?? '',
          unsure: m['unsure'] == true,
        );
      }(),
  ];

  @override
  Future<Result<AiReply>> send({
    required String scenario,
    required String level,
    required List<AiTurn> history,
    String? imageBase64,
  }) async {
    final r = await _post('v1/ai/chat', {
      'scenario': scenario,
      'level': level,
      'history': [
        for (final t in history) {'learner': t.fromLearner, 'text': t.text},
      ],
      'image': ?imageBase64,
    });
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok(
        AiReply(
          textDe: value['de']! as String,
          textAr: value['ar'] as String? ?? '',
          corrections: _corrections(value['corrections']),
          audioUrl: value['audioUrl'] as String?,
          mood: value['mood'] as String?,
        ),
      ),
    };
  }

  @override
  Future<Result<String>> transcribe(String audioBase64) async {
    final r = await _post('v1/ai/transcribe', {
      'audio': audioBase64,
      'format': 'm4a',
    });
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok(value['text'] as String? ?? ''),
    };
  }

  @override
  Future<Result<List<AiCorrection>>> sessionReview(List<AiTurn> history) async {
    final r = await _post('v1/ai/review', {
      'history': [
        for (final t in history) {'learner': t.fromLearner, 'text': t.text},
      ],
    });
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok(_corrections(value['top'])),
    };
  }

  @override
  Future<Result<void>> reportReply(
    String replyText, {
    required bool wrongCorrection,
  }) async {
    final r = await _post('v1/ai/report', {
      'text': replyText,
      'wrongCorrection': wrongCorrection,
    });
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok() => const Ok(null),
    };
  }

  @override
  Future<Result<void>> unlockToday() async {
    final r = await _post('v1/ai/unlock', const {});
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok() => const Ok(null),
    };
  }

  @override
  Future<Result<void>> giveConsent(int version) async {
    final r = await _post('v1/ai/consent', {'version': version, 'given': true});
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok() => const Ok(null),
    };
  }

  @override
  Future<Result<void>> withdrawConsent() async {
    final r = await _post('v1/ai/consent', {'given': false});
    return switch (r) {
      Err(:final failure) => Err(failure),
      Ok() => const Ok(null),
    };
  }
}
