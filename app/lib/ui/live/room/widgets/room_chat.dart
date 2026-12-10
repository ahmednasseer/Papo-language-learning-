import 'package:flutter/material.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/live/room/room_phrases.dart';

/// The safety welcome (P11) with «بلّغ عن محتوى» one tap away
/// («أمان الرسايل»).
class RoomWelcomeCard extends StatelessWidget {
  const new({required this.onReport, super.key});
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsetsDirectional.all(m.space3),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(m.radiusLarge),
        border: Border.all(color: c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsetsDirectional.all(m.space1),
            decoration: BoxDecoration(
              color: c.rewardSoft,
              borderRadius: BorderRadius.circular(m.radiusSmall),
            ),
            child: PapoIcon(PapoIcons.shield, color: c.rewardDeep),
          ),
          SizedBox(width: m.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.liveWelcomeTitle, style: text.titleSmall),
                SizedBox(height: m.space1),
                Text(l.liveWelcomeBody, style: text.bodySmall),
                SizedBox(height: m.space2),
                FilledButton.icon(
                  onPressed: onReport,
                  icon: PapoIcon(PapoIcons.flag, color: c.onBrand),
                  label: Text(l.liveReport),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One chat line: a fixed phrase in German with its Arabic meaning, or a
/// reaction.
class RoomMessageTile extends StatelessWidget {
  const new({required this.message, super.key});
  final RoomMessage message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final who = message.isMe ? l.liveYou : message.from;
    final phrase = message.kind == RoomMessageKind.phrase
        ? phraseById(message.id)
        : null;
    final reaction = message.kind == RoomMessageKind.reaction
        ? reactionById(message.id)
        : null;
    if (phrase == null && reaction == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: m.space2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: m.icon * 0.75,
            backgroundColor: message.isTeacher ? c.rewardSoft : c.brandSoft,
            child: Text(
              who.characters.first,
              style: text.labelLarge?.copyWith(
                color: message.isTeacher ? c.rewardDeep : c.brandDeep,
              ),
              textScaler: TextScaler.noScaling,
            ),
          ),
          SizedBox(width: m.space2),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.isTeacher ? '$who · ${l.liveTeacherBadge}' : who,
                  style: text.labelMedium?.copyWith(color: c.inkMuted),
                ),
                SizedBox(height: m.space1),
                Container(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: m.space3,
                    vertical: m.space2,
                  ),
                  decoration: BoxDecoration(
                    color: message.isMe ? c.brandSoft : c.card,
                    borderRadius: BorderRadius.circular(m.radiusMd),
                    border: Border.all(color: c.border),
                  ),
                  child: phrase != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GermanText(phrase.german, style: text.bodyLarge),
                            Text(
                              phrase.arabic(l),
                              style: text.bodySmall?.copyWith(
                                color: c.inkMuted,
                              ),
                            ),
                          ],
                        )
                      : Semantics(
                          label: reaction!.label(l),
                          excludeSemantics: true,
                          child: Text(
                            reaction.emoji,
                            style: text.headlineSmall,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
