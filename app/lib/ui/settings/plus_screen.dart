import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/billing_service.dart';
import 'package:papo/domain/engine/feature_schedule.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

final FutureProvider<Result<List<PlanOffer>>> _offersProvider =
    FutureProvider.autoDispose<Result<List<PlanOffer>>>(
      (ref) => ref.watch(billingServiceProvider).offers(),
    );

/// Papo Plus. Only ever opened by the learner — no forced paywall («شكل
/// التسعير»,
/// «ممنوع العداد وبيع حماية السلسلة»). Free stays free with no energy («مفيش
/// طاقة ولا قلوب»). Store billing in the
/// app («فوترة المتجر جوه التطبيق»); prices from the store in local currency
/// («شكل التسعير»); a
/// reminder before the trial turns paid and cancelling in one tap («الثقة في
/// الدفع»).
class PlusScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final offers = ref.watch(_offersProvider);
    final features = [
      l.plusFeatOffline,
      l.plusFeatAi,
      l.plusFeatGems(FeaturePrices.plusMonthlyGems),
      l.plusFeatMock,
    ];
    return Scaffold(
      appBar: PapoTopBar(title: l.plusTitle, onBack: () => context.pop()),
      body: ListView(
        padding: EdgeInsetsDirectional.all(m.space4),
        children: [
          Center(
            child: PapoMascot(
              size: m.nodeSizeCurrent * 1.3,
              mood: PapoMood.happy,
            ),
          ),
          SizedBox(height: m.space3),
          Text(
            l.plusHeadline,
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
          Text(
            l.plusFreeStaysFree,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space4),
          for (final f in features)
            ListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              leading: PapoIcon(PapoIcons.checkCircle, color: c.correctAccent),
              title: Text(f, style: text.bodyLarge),
            ),
          SizedBox(height: m.space4),
          switch (offers) {
            AsyncValue(value: Ok(value: final list)) when list.isNotEmpty =>
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final o in list) ...[
                    _OfferTile(offer: o),
                    SizedBox(height: m.space2),
                  ],
                ],
              ),
            AsyncValue(value: Ok()) || AsyncValue(value: Err()) => PapoCard(
              color: c.brandSoft,
              borderColor: c.brandSoft,
              child: Text(l.plusStoreUnavailable, style: text.bodyMedium),
            ),
            _ => const SizedBox.shrink(),
          },
          SizedBox(height: m.space3),
          Text(
            l.plusTrialTerms,
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space2),
          Text(
            l.plusPaymentNote,
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space3),
          TextButton(
            onPressed: () =>
                ref.read(billingServiceProvider).manageSubscription(),
            child: Text(l.plusCancel),
          ),
        ],
      ),
    );
  }
}

class _OfferTile extends ConsumerWidget {
  const new({required this.offer});

  final PlanOffer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final (title, sub) = switch (offer.plan) {
      PlusPlan.monthly => (l.plusMonthly, l.plusMonthlySub),
      PlusPlan.yearly => (l.plusYearly, l.plusYearlySub),
      PlusPlan.examPack => (l.plusExamPack, l.plusExamPackSub),
    };
    return PapoCard(
      borderColor: offer.plan == PlusPlan.yearly ? c.brand : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: text.titleMedium)),
              if (offer.plan == PlusPlan.yearly)
                PapoTag(
                  label: l.plusBestValue,
                  background: c.brandSoft,
                  foreground: c.brandDeep,
                ),
            ],
          ),
          Text(sub, style: text.bodySmall?.copyWith(color: c.inkMuted)),
          SizedBox(height: m.space2),
          // The price is the store's own string, fixed and shown before
          // buying («السعر ظاهر وثابت»).
          Text(offer.price, style: text.headlineSmall),
          SizedBox(height: m.space2),
          PapoButton(
            label: offer.plan == PlusPlan.examPack ? l.plusBuy : l.plusTryFree,
            onPressed: () async {
              final r = await ref.read(billingServiceProvider).buy(offer);
              if (r is Err<void> && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(failureMessage(l, r.failure))),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
