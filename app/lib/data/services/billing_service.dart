import 'dart:async';
import 'dart:io' show Platform;

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:url_launcher/url_launcher.dart';

/// Plans sold in the app («شكل التسعير»). Prices come from the store in the
/// learner's currency, so Egypt and the Gulf each see their own price.
enum PlusPlan { monthly, yearly, examPack }

final class PlanOffer {
  const new({required this.plan, required this.price, required this.productId});
  final PlusPlan plan;

  /// Localised price string from the store, never hard-coded («السعر ظاهر
  /// وثابت»).
  final String price;
  final String productId;
}

/// A gem pack (ADR-0009): a fixed number of gems for the store's price in
/// the learner's currency, both shown before buying («السعر ظاهر وثابت»,
/// «الفلوس والصغيرين»).
final class GemOffer {
  const new({required this.productId, required this.gems, required this.price});
  final String productId;
  final int gems;

  /// Localised store price, never hard-coded.
  final String price;
}

/// One store purchase waiting for the server to credit it.
final class StorePurchase {
  const new({
    required this.productId,
    required this.token,
    required this.platform,
    this.handle,
  });
  final String productId;

  /// Play purchase token, or the App Store transaction id.
  final String token;

  /// `android` or `ios`.
  final String platform;

  /// The plugin's own object, needed to finish the purchase.
  final Object? handle;
}

/// Store billing only («طرق الدفع», «فوترة المتجر جوه التطبيق»). The receipt is
/// verified by the
/// backend, which owns the entitlement and the gems («السيرفر بيحسب XP
/// والسلسلة»).
abstract interface class BillingService {
  Future<Result<List<PlanOffer>>> offers();
  Future<Result<void>> buy(PlanOffer offer);

  /// «الثقة في الدفع»: cancel in one tap — the store's own subscription page.
  Future<void> manageSubscription();
  Stream<String> get purchasedProductIds;

  Future<Result<List<GemOffer>>> gemOffers();
  Future<Result<void>> buyGems(GemOffer offer);

  /// Gem purchases the store reports as paid, not yet finished.
  Stream<StorePurchase> get gemPurchases;

  /// Finishes (consumes) a purchase. Called only after the server credited
  /// it: on Google Play an unfinished purchase is refunded by the store.
  Future<void> finish(StorePurchase purchase);
}

class StoreBillingService implements BillingService {
  new({required this._logger});

  final AppLogger _logger;
  final InAppPurchase _iap = InAppPurchase.instance;

  static const Map<PlusPlan, String> productIds = {
    PlusPlan.monthly: 'papo_plus_monthly',
    PlusPlan.yearly: 'papo_plus_yearly',
    PlusPlan.examPack: 'papo_goethe_exam_pack',
  };

  /// ADR-0009: round, fixed amounts («الفلوس والصغيرين»). Same list as the
  /// server's.
  static const Map<String, int> gemPacks = {
    'papo_gems_100': 100,
    'papo_gems_500': 500,
    'papo_gems_1200': 1200,
  };

  final Map<String, ProductDetails> _details = {};

  @override
  Stream<StorePurchase> get gemPurchases => _iap.purchaseStream.expand(
    (list) => [
      for (final p in list)
        if (gemPacks.containsKey(p.productID) &&
            (p.status == PurchaseStatus.purchased ||
                p.status == PurchaseStatus.restored))
          StorePurchase(
            productId: p.productID,
            token: Platform.isIOS
                ? (p.purchaseID ?? '')
                : p.verificationData.serverVerificationData,
            platform: Platform.isIOS ? 'ios' : 'android',
            handle: p,
          ),
    ],
  );

  @override
  Future<Result<List<GemOffer>>> gemOffers() async {
    try {
      if (!await _iap.isAvailable()) return const Err(OfflineFailure());
      final response = await _iap.queryProductDetails(gemPacks.keys.toSet());
      for (final d in response.productDetails) {
        _details[d.id] = d;
      }
      return Ok([
        for (final e in gemPacks.entries)
          if (_details[e.key] case final d?)
            GemOffer(productId: d.id, gems: e.value, price: d.price),
      ]);
    } on Object catch (e) {
      _logger.warn('billing gem offers', {'failure': '${e.runtimeType}'});
      return const Err(OfflineFailure());
    }
  }

  @override
  Future<Result<void>> buyGems(GemOffer offer) async {
    final details = _details[offer.productId];
    if (details == null) return const Err(UnexpectedFailure());
    try {
      // No automatic consume: the purchase is finished only after the
      // server credited the gems (see [finish]). No retry («مفيش إعادة تلقائية
      // للكتابة»).
      await _iap.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: details),
        autoConsume: false,
      );
      return const Ok(null);
    } on Object catch (e) {
      _logger.warn('billing buy gems', {'failure': '${e.runtimeType}'});
      return const Err(UnexpectedFailure());
    }
  }

  @override
  Future<void> finish(StorePurchase purchase) async {
    final p = purchase.handle;
    if (p is! PurchaseDetails) return;
    try {
      if (Platform.isAndroid) {
        await _iap
            .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
            .consumePurchase(p);
      } else if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
      }
    } on Object catch (e) {
      _logger.warn('billing finish', {'failure': '${e.runtimeType}'});
    }
  }

  @override
  Stream<String> get purchasedProductIds => _iap.purchaseStream.expand(
    (list) => [
      for (final p in list)
        if (p.status == PurchaseStatus.purchased ||
            p.status == PurchaseStatus.restored)
          p.productID,
    ],
  );

  @override
  Future<Result<List<PlanOffer>>> offers() async {
    try {
      if (!await _iap.isAvailable()) return const Err(OfflineFailure());
      final response = await _iap.queryProductDetails(
        productIds.values.toSet(),
      );
      for (final d in response.productDetails) {
        _details[d.id] = d;
      }
      return Ok([
        for (final e in productIds.entries)
          if (_details[e.value] case final d?)
            PlanOffer(plan: e.key, price: d.price, productId: d.id),
      ]);
    } on Object catch (e) {
      _logger.warn('billing offers', {'failure': '${e.runtimeType}'});
      return const Err(OfflineFailure());
    }
  }

  @override
  Future<Result<void>> buy(PlanOffer offer) async {
    final details = _details[offer.productId];
    if (details == null) return const Err(UnexpectedFailure());
    try {
      // No automatic retry on a purchase («مفيش إعادة تلقائية للكتابة»).
      await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: details),
      );
      return const Ok(null);
    } on Object catch (e) {
      _logger.warn('billing buy', {'failure': '${e.runtimeType}'});
      return const Err(UnexpectedFailure());
    }
  }

  @override
  Future<void> manageSubscription() async {
    await launchUrl(
      Uri.parse(
        Platform.isIOS
            ? 'https://apps.apple.com/account/subscriptions'
            : 'https://play.google.com/store/account/subscriptions',
      ),
      mode: LaunchMode.externalApplication,
    );
  }
}
