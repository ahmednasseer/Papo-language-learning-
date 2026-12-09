import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/economy_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/shop/gem_packs_section.dart';

/// The shop (P6): gems are earned, or bought in fixed packs through store
/// billing («الجواهر من التعلم أو المتجر», ADR-0009), and buy optional
/// things only («الجواهر للحاجات الاختيارية»). Prices are fixed and shown
/// before buying, with no countdowns («السعر ظاهر وثابت»). One door:
/// حسابي ← المتجر («باب واحد لكل صفحة»).
class ShopScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: PapoTopBar(
      title: AppLocalizations.of(context).shopTitle,
      onBack: () => context.pop(),
    ),
    body: const _ShopBody(),
  );
}

class _ShopBody extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final repo = ref.watch(economyRepositoryProvider);
    final gems = ref.watch(homeViewModelProvider).value?.progress.gems ?? 0;
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        PapoCard(
          color: c.brandSoft,
          borderColor: c.brandSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.shopBalance(gems), style: text.titleLarge),
              Text(l.shopEarnedOnly, style: text.bodySmall),
            ],
          ),
        ),
        SizedBox(height: m.space4),
        const GemPacksSection(),
        SizedBox(height: m.space4),
        SectionTitle(l.shopThings),
        for (final item in repo.catalog)
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            minTileHeight: m.minTouch + m.space3,
            title: Text(item.nameAr, style: text.bodyLarge),
            subtitle: Text(item.detailAr),
            trailing: TextButton.icon(
              onPressed: () => _confirm(context, ref, item, gems),
              icon: PapoIcon(PapoIcons.gem, color: c.brand),
              label: Text('${item.price}'),
            ),
          ),
      ],
    );
  }

  Future<void> _confirm(
    BuildContext context,
    WidgetRef ref,
    ShopItem item,
    int gems,
  ) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.shopConfirmTitle(item.nameAr)),
        content: Text(
          gems >= item.price
              ? l.shopConfirmBody(item.price, gems - item.price)
              : l.shopNotEnough(item.price - gems),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.shopNotNow),
          ),
          if (gems >= item.price)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l.shopBuy),
            ),
        ],
      ),
    );
    if (!(ok ?? false) || !context.mounted) return;
    final result = await ref.read(economyRepositoryProvider).buy(item);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l.shopBought,
          Err(:final failure) => failureMessage(l, failure),
        }),
      ),
    );
  }
}
