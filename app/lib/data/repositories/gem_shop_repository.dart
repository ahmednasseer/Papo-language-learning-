import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/auth_service.dart';
import 'package:papo/data/services/billing_service.dart';
import 'package:papo/domain/engine/gem_policy.dart';

/// What the server says about this learner's gems (ADR-0009).
final class GemStatus {
  const new({
    required this.gems,
    required this.parentConsent,
    required this.packsThisMonth,
    required this.monthlyCap,
    this.serverVerdicts = const {},
  });

  final int gems;
  final bool parentConsent;
  final int packsThisMonth;

  /// Null for adults; one pack a month otherwise («الفلوس والصغيرين»).
  final int? monthlyCap;
  final Map<String, GemVerdict> serverVerdicts;

  /// The stricter of the app's rule and the server's answer.
  GemVerdict verdictFor(String productId, {required bool adult}) {
    final local = GemPolicy.verdict(
      adult: adult,
      parentConsent: parentConsent,
      packsThisMonth: packsThisMonth,
    );
    final server = serverVerdicts[productId];
    if (server == null || server == GemVerdict.allowed) return local;
    return server;
  }
}

/// `/v1/purchases/*` on API Gateway.
abstract interface class GemApi {
  Future<Result<GemStatus>> status({required bool adult});
  Future<Result<GemStatus>> giveParentConsent({required bool adult});

  /// `Ok(true)` once the server credited the gems for [p].
  Future<Result<bool>> verify(StorePurchase p, {required bool adult});
}

class NoBackendGemApi implements GemApi {
  const new();
  @override
  Future<Result<GemStatus>> status({required bool adult}) async =>
      const Err(OfflineFailure());
  @override
  Future<Result<GemStatus>> giveParentConsent({required bool adult}) async =>
      const Err(OfflineFailure());
  @override
  Future<Result<bool>> verify(StorePurchase p, {required bool adult}) async =>
      const Err(OfflineFailure());
}

class AwsGemApi implements GemApi {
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
    String route,
    Map<String, Object?> body,
  ) async {
    final token = await _auth.idToken();
    if (token == null) return const Err(OfflineFailure());
    try {
      final r = await _client
          .post(
            _baseUrl.resolve('v1/purchases/$route'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      if (r.statusCode != 200) return const Err(OfflineFailure());
      return Ok((jsonDecode(r.body) as Map).cast<String, Object?>());
    } on Object catch (e) {
      _logger.warn('purchases call failed', {'failure': '${e.runtimeType}'});
      return const Err(OfflineFailure());
    }
  }

  static GemStatus _status(Map<String, Object?> j) => GemStatus(
    gems: (j['gems'] as num?)?.toInt() ?? 0,
    parentConsent: j['parentConsent'] == true,
    packsThisMonth: (j['packsThisMonth'] as num?)?.toInt() ?? 0,
    monthlyCap: (j['monthlyCap'] as num?)?.toInt(),
    serverVerdicts: {
      for (final e
          in ((j['verdicts'] as Map?) ?? const {})
              .cast<String, Object?>()
              .entries)
        e.key: ?GemPolicy.fromServer(e.value as String?),
    },
  );

  @override
  Future<Result<GemStatus>> status({required bool adult}) async =>
      switch (await _post('status', {'adult': adult})) {
        Ok(:final value) => Ok(_status(value)),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<GemStatus>> giveParentConsent({required bool adult}) async =>
      switch (await _post('parent-consent', {'adult': adult})) {
        Ok(:final value) => Ok(_status(value)),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<bool>> verify(StorePurchase p, {required bool adult}) async =>
      switch (await _post('verify', {
        'platform': p.platform,
        'productId': p.productId,
        'token': p.token,
        'adult': adult,
      })) {
        Ok(:final value) => Ok(value['credited'] == true),
        Err(:final failure) => Err(failure),
      };
}

/// The gem shop (ADR-0009): store prices, the server's balance and rules,
/// and the purchase flow. A purchase is finished only after the server
/// credited it; refused or failed ones stay unfinished, so Google Play
/// refunds them by itself.
class GemShopRepository {
  new({required this._billing, required this._api, required this._logger});

  final BillingService _billing;
  final GemApi _api;
  final AppLogger _logger;
  StreamSubscription<StorePurchase>? _sub;
  final StreamController<int> _credited = StreamController.broadcast();

  /// Fires the new state of a purchase once the server credited it.
  Stream<int> get credited => _credited.stream;

  Future<Result<List<GemOffer>>> offers() => _billing.gemOffers();

  Future<Result<GemStatus>> status({required bool adult}) =>
      _api.status(adult: adult);

  Future<Result<GemStatus>> giveParentConsent({required bool adult}) =>
      _api.giveParentConsent(adult: adult);

  /// Checks the rule first, so the store sheet never opens for a purchase
  /// that would be refused («الفلوس والصغيرين»).
  Future<Result<void>> buy(
    GemOffer offer,
    GemStatus status, {
    required bool adult,
  }) async {
    switch (status.verdictFor(offer.productId, adult: adult)) {
      case GemVerdict.needsParentConsent:
        return const Err(
          PurchaseBlockedFailure(PurchaseBlock.needsParentConsent),
        );
      case GemVerdict.monthlyCapReached:
        return const Err(PurchaseBlockedFailure(PurchaseBlock.monthlyCap));
      case GemVerdict.allowed:
        return await _billing.buyGems(offer);
    }
  }

  /// Starts handling store purchases (also ones left from an earlier run).
  void start({required bool Function() adult}) {
    _sub ??= _billing.gemPurchases.listen((p) async {
      final r = await _api.verify(p, adult: adult());
      switch (r) {
        case Ok(value: true):
          await _billing.finish(p);
          _credited.add(1);
        case Ok():
          _logger.warn('gem purchase refused', {'product': p.productId});
        case Err():
          // Left unfinished; tried again on the next start.
          _logger.warn('gem purchase not verified yet', {
            'product': p.productId,
          });
      }
    });
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    await _credited.close();
  }
}
