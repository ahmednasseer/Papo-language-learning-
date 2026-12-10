import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';

/// P11 bottom bar: chat, reactions, mic, hand and gifts for a learner;
/// the teacher has no hand and no gifts.
class RoomBar extends StatelessWidget {
  const new({
    required this.micOn,
    required this.handUp,
    required this.onChat,
    required this.onReact,
    required this.onMic,
    this.onHand,
    this.onGift,
    super.key,
  });

  final bool micOn;
  final bool handUp;
  final VoidCallback onChat;
  final VoidCallback onReact;
  final VoidCallback onMic;
  final VoidCallback? onHand;
  final VoidCallback? onGift;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: m.space3,
            vertical: m.space2,
          ),
          child: Row(
            children: [
              _Round(icon: PapoIcons.chat, label: l.liveChat, onTap: onChat),
              _Round(
                icon: PapoIcons.party,
                label: l.liveReactions,
                onTap: onReact,
              ),
              _Round(
                icon: micOn ? PapoIcons.mic : PapoIcons.micOff,
                label: micOn ? l.liveMicOff : l.liveMicOn,
                onTap: onMic,
                active: micOn,
              ),
              if (onHand case final hand?)
                _Round(
                  icon: PapoIcons.hand,
                  label: handUp ? l.liveHandDown : l.liveHandUp,
                  onTap: hand,
                  active: handUp,
                ),
              const Spacer(),
              if (onGift case final gift?)
                Semantics(
                  button: true,
                  label: l.liveGiftButton,
                  excludeSemantics: true,
                  child: Material(
                    color: c.reward,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(m.radiusMd),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(m.radiusMd),
                      onTap: gift,
                      child: SizedBox(
                        width: m.minTouch + m.space2,
                        height: m.minTouch + m.space2,
                        child: Center(
                          child: PapoIcon(PapoIcons.gift, color: c.rewardDeep),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final PapoIconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: m.space2),
      child: Tooltip(
        message: label,
        child: Semantics(
          button: true,
          toggled: active ? true : null,
          label: label,
          excludeSemantics: true,
          child: Material(
            color: active ? c.brand : c.background,
            shape: CircleBorder(side: BorderSide(color: c.border)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox(
                width: m.minTouch,
                height: m.minTouch,
                child: Center(
                  child: PapoIcon(icon, color: active ? c.onBrand : c.ink),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
