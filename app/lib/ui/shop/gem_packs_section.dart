import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/gem_shop_repository.dart';
import 'package:papo/data/services/billing_service.dart';
import 'package:papo/domain/engine/gem_policy.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';

final class GemShopView {
  const new({required this.offers, required this.status});
  final List<GemOffer> offers;
  final GemStatus status;
}

final FutureProvider<Result<GemShopView>> gemShopProvider =
    FutureProvider.autoDispose<Result<GemShopView>>((ref) async {
      final repo = ref.watch(gemShopRepositoryProvider);
      final adult = (await ref.watch(profileControllerProvider.future))
          .adultConfirmed;
      final offers = await repo.offers();
      final status = await repo.status(adult: adult);
      return switch ((offers, status)) {
        (Ok(value: final o), Ok(value: final s)) => Ok(
          GemShopView(offers: o, status: s),
        ),
        (Err(:final failure), _) => Err(failure),
        (_, Err(:final failure)) => Err(failure),
      };
    });

/// Gem packs (ADR-0009): store billing only («فوترة المتجر جوه التطبيق»), a
/// fixed number of
/// gems for the store's price, both shown before buying, no countdowns and
/// no "best value" pressure («السعر ظاهر وثابت»). Minors: a parent's yes and
/// one pack
/// a month («الفلوس والصغيرين»). Gems never buy lessons, hints or XP («الجواهر
/// للحاجات الاختيارية»).
class GemPacksSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final shop = ref.watch(gemShopProvider);
    final adult =
        ref.watch(profileControllerProvider).value?.adultConfirmed ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l.gemPacksTitle),
        Text(
          l.gemPacksRules,
          style: text.bodySmall?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space2),
        switch (shop) {
          AsyncValue(value: Err(:final failure)) => Text(
            failureMessage(l, failure),
            style: text.bodyMedium,
          ),
          AsyncValue(value: Ok(:final value)) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (value.status.monthlyCap case final cap?)
                Padding(
                  padding: EdgeInsetsDirectional.only(bottom: m.space2),
                  child: Text(
                    l.gemPacksMinorCap(cap, value.status.packsThisMonth),
                    style: text.bodySmall,
                  ),
                ),
              for (final o in value.offers)
                ListTile(
                  contentPadding: EdgeInsetsDirectional.zero,
                  minTileHeight: m.minTouch + m.space3,
                  leading: PapoIcon(PapoIcons.gem, color: c.brand),
                  title: Text(l.gemPackName(o.gems), style: text.bodyLarge),
                  trailing: TextButton(
                    onPressed: () => _buy(context, ref, o, value.status, adult),
                    child: Text(o.price),
                  ),
                ),
            ],
          ),
          _ => const SizedBox.shrink(),
        },
      ],
    );
  }

  Future<void> _buy(
    BuildContext context,
    WidgetRef ref,
    GemOffer offer,
    GemStatus status,
    bool adult,
  ) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(gemShopRepositoryProvider);
    var current = status;
    if (current.verdictFor(offer.productId, adult: adult) ==
        GemVerdict.needsParentConsent) {
      final yes = await _ask(
        context,
        title: l.gemParentTitle,
        body: l.gemParentBody,
        confirm: l.gemParentYes,
      );
      if (!yes || !context.mounted) return;
      final r = await repo.giveParentConsent(adult: adult);
      if (r case Ok(:final value)) {
        current = value;
      } else {
        if (context.mounted) _say(context, l.failureOffline);
        return;
      }
      if (!context.mounted) return;
    }
    // «السعر ظاهر وثابت»: the real price and the fixed amount, before the store
    // sheet.
    final ok = await _ask(
      context,
      title: l.gemConfirmTitle(offer.gems),
      body: l.gemConfirmBody(offer.price, offer.gems),
      confirm: l.gemConfirmBuy(offer.price),
    );
    if (!ok || !context.mounted) return;
    final r = await repo.buy(offer, current, adult: adult);
    if (!context.mounted) return;
    if (r case Err(:final failure)) _say(context, failureMessage(l, failure));
    ref.invalidate(gemShopProvider);
  }

  static Future<bool> _ask(
    BuildContext context, {
    required String title,
    required String body,
    required String confirm,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(AppLocalizations.of(ctx).shopNotNow),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(confirm),
            ),
          ],
        ),
      ) ??
      false;

  static void _say(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}

/// Gem packs as an action in place, for when gems are short in Papo AI, live
/// or a story — not a second door to the shop («باب واحد لكل صفحة»).
Future<void> showGemPacksSheet(BuildContext context) =>
    showPapoSheet<void>(context, builder: (_) => const GemPacksSection());
