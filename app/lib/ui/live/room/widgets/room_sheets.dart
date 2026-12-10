import 'package:flutter/material.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/live/room/room_phrases.dart';

/// The fixed phrases; returns the picked id («أمان الرسايل»).
Future<String?> showPhraseSheet(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showPapoSheet<String>(
    context,
    builder: (ctx) {
      final m = ctx.metrics;
      final c = ctx.colors;
      final text = Theme.of(ctx).textTheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l.liveChatTitle, style: text.titleLarge),
          ),
          SizedBox(height: m.space1),
          Text(
            l.liveChatNote,
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space3),
          for (final p in roomPhrases) ...[
            PapoCard(
              onTap: () => Navigator.of(ctx).pop(p.id),
              semanticsLabel: '${p.german}، ${p.arabic(l)}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GermanText(p.german, style: text.titleMedium),
                  Text(p.arabic(l), style: text.bodySmall),
                ],
              ),
            ),
            SizedBox(height: m.space2),
          ],
        ],
      );
    },
  );
}

/// Four fixed reactions; returns the picked id.
Future<String?> showReactionSheet(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showPapoSheet<String>(
    context,
    builder: (ctx) {
      final m = ctx.metrics;
      final text = Theme.of(ctx).textTheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l.liveReactionsTitle, style: text.titleLarge),
          ),
          SizedBox(height: m.space3),
          Wrap(
            spacing: m.space2,
            runSpacing: m.space2,
            alignment: WrapAlignment.center,
            children: [
              for (final r in roomReactions)
                PapoCard(
                  onTap: () => Navigator.of(ctx).pop(r.id),
                  semanticsLabel: r.label(l),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(r.emoji, style: text.headlineMedium),
                      Text(r.label(l), style: text.labelMedium),
                    ],
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );
}

/// «أمان الرسايل»: report in two taps — open, pick a reason.
Future<String?> showReportSheet(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showPapoSheet<String>(
    context,
    builder: (ctx) {
      final m = ctx.metrics;
      final text = Theme.of(ctx).textTheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l.liveReportTitle, style: text.titleLarge),
          ),
          SizedBox(height: m.space3),
          for (final (id, label) in [
            ('abuse', l.liveReportAbuse),
            ('inappropriate', l.liveReportInappropriate),
            ('other', l.liveReportOther),
          ]) ...[
            PapoCard(
              onTap: () => Navigator.of(ctx).pop(id),
              semanticsLabel: label,
              child: Row(
                children: [
                  const PapoIcon(PapoIcons.flag),
                  SizedBox(width: m.space2),
                  Expanded(child: Text(label, style: text.titleMedium)),
                ],
              ),
            ),
            SizedBox(height: m.space2),
          ],
        ],
      );
    },
  );
}

/// «هدايا اللايف»: the fixed list with prices; returns the picked gift.
Future<LiveGift?> showGiftSheet(BuildContext context, List<LiveGift> gifts) {
  final l = AppLocalizations.of(context);
  return showPapoSheet<LiveGift>(
    context,
    builder: (ctx) {
      final m = ctx.metrics;
      final text = Theme.of(ctx).textTheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l.liveGiftTitle, style: text.titleLarge),
          ),
          SizedBox(height: m.space3),
          for (final g in gifts) ...[
            PapoCard(
              onTap: () => Navigator.of(ctx).pop(g),
              semanticsLabel: '${g.nameAr}، ${l.liveGiftPrice(g.priceGems)}',
              child: Row(
                children: [
                  PapoIcon(_giftIcon(g.icon), size: m.iconLarge),
                  SizedBox(width: m.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.nameAr, style: text.titleMedium),
                        Row(
                          children: [
                            PapoIcon(PapoIcons.gem, size: m.iconSmall),
                            SizedBox(width: m.space1),
                            Flexible(
                              child: Text(
                                l.liveGiftPrice(g.priceGems),
                                style: text.labelLarge,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: m.space2),
          ],
          Text(l.liveGiftNote, style: text.bodySmall),
        ],
      );
    },
  );
}

PapoIconData _giftIcon(String icon) => switch (icon) {
  'flower' => PapoIcons.giftFlower,
  'book' => PapoIcons.book,
  _ => PapoIcons.giftTea,
};

/// A yes/no question with the action named on the button.
Future<bool> confirmRoom(
  BuildContext context, {
  required String question,
  required String yes,
  required String no,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(no),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(yes),
          ),
        ],
      ),
    ) ??
    false;
