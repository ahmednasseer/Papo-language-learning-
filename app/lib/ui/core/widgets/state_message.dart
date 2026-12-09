import 'package:flutter/material.dart';
import 'package:papo/domain/engine/feature_schedule.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';

/// Empty, error and offline states: a calm line plus the next step («كل حالة
/// مكتوبة»).
class StateMessage extends StatelessWidget {
  const new({
    required this.message,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.all(m.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            SizedBox(height: m.space5),
            PapoButton(label: actionLabel, onPressed: onAction),
          ],
        ),
      ),
    );
  }
}

/// A paid feature, open from day one («الميزات بالجواهر مش بالأيام»,
/// ADR-0020): Papo, what it is, the fixed price and the balance shown before
/// anything is taken («السعر ظاهر وثابت»), and the next step («كل حالة
/// مكتوبة»). Enough gems: one button to pay (the screen confirms first). Not
/// enough: learning is the first way out, gem packs the second, in a sheet
/// («باب واحد لكل صفحة»).
class GemGate extends StatelessWidget {
  const new({
    required this.title,
    required this.body,
    required this.mascot,
    required this.access,
    required this.payLabel,
    required this.onPay,
    required this.onEarn,
    required this.onBuyGems,
    this.busy = false,
    super.key,
  });

  final String title;
  final String body;
  final Widget mascot;
  final FeatureAccess access;
  final String payLabel;
  final VoidCallback onPay;
  final VoidCallback onEarn;
  final VoidCallback onBuyGems;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final canPay = access.reason == AccessReason.canPay;
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        Semantics(header: true, child: Text(title, style: text.headlineSmall)),
        SizedBox(height: m.space5),
        Center(child: mascot),
        SizedBox(height: m.space4),
        PapoCard(
          color: c.brandSoft,
          borderColor: c.brandSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(body, textAlign: TextAlign.center, style: text.bodyLarge),
              SizedBox(height: m.space3),
              Semantics(
                liveRegion: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PapoIcon(PapoIcons.gem, size: m.space5),
                    SizedBox(width: m.space1),
                    Flexible(
                      child: Text(
                        l.gatePriceLine(access.price, access.gems),
                        style: text.titleMedium?.copyWith(color: c.gemDeep),
                      ),
                    ),
                  ],
                ),
              ),
              if (!canPay) ...[
                SizedBox(height: m.space1),
                Text(
                  l.gateMissing(access.missing, access.lessonsToEarn),
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: c.inkMuted),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: m.space5),
        if (canPay) ...[
          PapoButton(label: payLabel, onPressed: busy ? null : onPay),
          SizedBox(height: m.space2),
          TextButton(onPressed: onEarn, child: Text(l.gateEarn)),
        ] else ...[
          PapoButton(label: l.gateEarn, onPressed: onEarn),
          SizedBox(height: m.space2),
          PapoButton(
            label: l.gateBuyGems,
            tone: PapoButtonTone.quiet,
            onPressed: onBuyGems,
          ),
        ],
      ],
    );
  }
}
