import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/data/services/ai_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/ai/ai_call_view.dart';
import 'package:papo/ui/ai/ai_chat_view_model.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/shop/gem_packs_section.dart';

/// Tab 3, Papo AI (P9-AiVoice): a call with Papo as a friend («Papo صاحبك
/// مش أداة», ADR-0023), open to every age with the safety inside the talk
/// («أمان Papo AI لكل الأعمار», ADR-0024). It says it is AI («تقدير
/// تدريبي»); consent first («موافقة قبل الـ AI»); a «يوم كلام» with gems,
/// the first day free («الميزات بالجواهر مش بالأيام»).
class AiChatScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(aiChatViewModelProvider);

    Widget gate(
      String body, {
      String? action,
      VoidCallback? onAction,
      String? second,
      VoidCallback? onSecond,
    }) => Center(
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.all(m.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PapoMascot(size: m.nodeSizeCurrent * 1.4, mood: PapoMood.think),
            SizedBox(height: m.space3),
            Text(body, textAlign: TextAlign.center, style: text.bodyLarge),
            if (action != null) ...[
              SizedBox(height: m.space4),
              PapoButton(label: action, onPressed: onAction),
            ],
            if (second != null) ...[
              SizedBox(height: m.space2),
              TextButton(onPressed: onSecond, child: Text(second)),
            ],
          ],
        ),
      ),
    );

    return SafeArea(
      // Open from day one for every age («الميزات بالجواهر مش بالأيام»,
      // «أمان Papo AI لكل الأعمار»).
      child: switch (state) {
        AsyncValue(:final value?) => switch (value.availability) {
          AiAvailability.offline => gate(l.aiOffline),
          AiAvailability.disabled => gate(l.aiDisabled),
          AiAvailability.dailyLimit => gate(l.aiDailyLimit),
          // A «يوم كلام» at the server's price; the first day was free.
          AiAvailability.needsGems => GemGate(
            title: l.tabAi,
            body: l.aiGateBody(value.access.price),
            mascot: PapoMascot(
              size: m.nodeSizeCurrent * 1.4,
              mood: PapoMood.wave,
            ),
            access: value.access,
            payLabel: l.aiGatePay(value.access.price),
            busy: value.unlocking,
            onPay: () => _confirmUnlock(context, ref, value),
            onEarn: () => context.go('/learn'),
            onBuyGems: () => showGemPacksSheet(context),
          ),
          AiAvailability.needsConsent => _Consent(
            providerName: value.providerName,
            onAgree: () => ref.read(aiChatViewModelProvider.notifier).consent(),
          ),
          AiAvailability.available => AiCallView(state: value),
        },
        _ => const SizedBox.shrink(),
      },
    );
  }
}

/// «السعر ظاهر وثابت»: the price and the balance after it, before any gem
/// is taken.
Future<void> _confirmUnlock(
  BuildContext context,
  WidgetRef ref,
  AiChatState s,
) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.aiGateConfirmTitle),
      content: Text(
        l.shopConfirmBody(s.access.price, s.access.gems - s.access.price),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l.shopNotNow),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l.aiGatePay(s.access.price)),
        ),
      ],
    ),
  );
  if (!(ok ?? false)) return;
  final failure = await ref
      .read(aiChatViewModelProvider.notifier)
      .unlockToday();
  if (failure != null && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(failureMessage(l, failure))));
  }
}

class _Consent extends StatelessWidget {
  const new({required this.onAgree, required this.providerName});

  final VoidCallback onAgree;

  /// «موافقة قبل الـ AI»: the company is named, from the server.
  final String providerName;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space5),
      children: [
        Text(l.aiConsentTitle, style: text.headlineSmall),
        SizedBox(height: m.space2),
        Text(l.aiConsentBody, style: text.bodyLarge),
        if (providerName.isNotEmpty) ...[
          SizedBox(height: m.space2),
          Text(l.aiConsentProvider(providerName), style: text.bodyLarge),
        ],
        SizedBox(height: m.space2),
        Text(l.aiConsentFree, style: text.bodyMedium),
        SizedBox(height: m.space4),
        PapoButton(label: l.aiConsentAgree, onPressed: onAgree),
        SizedBox(height: m.space2),
        TextButton(
          onPressed: () => context.go('/learn'),
          child: Text(l.shopNotNow),
        ),
      ],
    );
  }
}
