import 'package:flutter_test/flutter_test.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/gem_shop_repository.dart';
import 'package:papo/domain/engine/gem_policy.dart';

import '../../testing/fakes.dart';

/// Gem packs (ADR-0009): store billing only, server credit before the
/// purchase is finished, parent consent and a monthly cap for minors.
void main() {
  late FakeBillingService billing;
  late FakeGemApi api;
  late GemShopRepository repo;

  setUp(() {
    billing = FakeBillingService();
    api = FakeGemApi();
    repo = GemShopRepository(
      billing: billing,
      api: api,
      logger: AppLogger(sink: RecordingLogSink()),
    );
  });
  tearDown(() => repo.dispose());

  Future<GemStatus> status({required bool adult}) async =>
      (await repo.status(adult: adult) as Ok<GemStatus>).value;

  test('policy: adults buy; minors need a parent, then one pack a month', () {
    expect(
      GemPolicy.verdict(adult: true, parentConsent: false, packsThisMonth: 9),
      GemVerdict.allowed,
    );
    expect(
      GemPolicy.verdict(adult: false, parentConsent: false, packsThisMonth: 0),
      GemVerdict.needsParentConsent,
    );
    expect(
      GemPolicy.verdict(adult: false, parentConsent: true, packsThisMonth: 0),
      GemVerdict.allowed,
    );
    expect(
      GemPolicy.verdict(adult: false, parentConsent: true, packsThisMonth: 1),
      GemVerdict.monthlyCapReached,
    );
  });

  test(
    'adult: store sheet opens; finished only after the server credit',
    () async {
      final offers = (await repo.offers() as Ok).value as List;
      expect(offers, isNotEmpty);
      repo.start(adult: () => true);
      final credited = repo.credited.first;
      expect(
        await repo.buy(
          FakeBillingService.packs.first,
          await status(adult: true),
          adult: true,
        ),
        isA<Ok<void>>(),
      );
      expect(billing.bought, ['papo_gems_100']);
      billing.pay('papo_gems_100');
      await credited;
      expect(api.verified, ['papo_gems_100']);
      expect(billing.finished, ['papo_gems_100']);
      expect(api.gems, 100);
    },
  );

  test(
    'a credit the server refuses is never finished (the store refunds it)',
    () async {
      api.creditOk = false;
      repo.start(adult: () => true);
      billing.pay('papo_gems_500');
      await pumpEventQueue();
      expect(api.verified, ['papo_gems_500']);
      expect(billing.finished, isEmpty);
    },
  );

  test(
    'minor: no store sheet before a parent says yes; then the monthly cap',
    () async {
      final pack = FakeBillingService.packs.first;
      expect(
        await repo.buy(pack, await status(adult: false), adult: false),
        isErr<PurchaseBlockedFailure>(
          (f) => f.reason == PurchaseBlock.needsParentConsent,
        ),
      );
      expect(billing.bought, isEmpty);

      final consented =
          (await repo.giveParentConsent(adult: false) as Ok<GemStatus>).value;
      expect(await repo.buy(pack, consented, adult: false), isA<Ok<void>>());

      repo.start(adult: () => false);
      billing.pay(pack.productId);
      await pumpEventQueue();
      expect(
        await repo.buy(pack, await status(adult: false), adult: false),
        isErr<PurchaseBlockedFailure>(
          (f) => f.reason == PurchaseBlock.monthlyCap,
        ),
      );
      expect(billing.bought, hasLength(1));
    },
  );

  test("the server's stricter answer wins over the app's", () {
    const s = GemStatus(
      gems: 0,
      parentConsent: true,
      packsThisMonth: 0,
      monthlyCap: 1,
      serverVerdicts: {'papo_gems_100': GemVerdict.monthlyCapReached},
    );
    expect(
      s.verdictFor('papo_gems_100', adult: false),
      GemVerdict.monthlyCapReached,
    );
  });
}
