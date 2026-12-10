import 'package:flutter/material.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';

/// When the room cannot open: what happened and what to do, never a bare
/// «لا يوجد اتصال» («مفيش مسار مقطوع»: every state has its screen).
class RoomUnavailable extends StatelessWidget {
  const new({
    required this.failure,
    required this.onRetry,
    required this.onPractice,
    required this.onBack,
    super.key,
  });

  final AppFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onPractice;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final (icon, title, body, todo, canRetry) = switch (failure) {
      NotSetUpFailure() => (
        PapoIcons.live,
        l.liveUnavailableNotSetUpTitle,
        l.liveUnavailableNotSetUpBody,
        l.liveUnavailableNotSetUpDo,
        false,
      ),
      OfflineFailure() => (
        PapoIcons.cloudDone,
        l.liveUnavailableOfflineTitle,
        l.liveUnavailableOfflineBody,
        l.liveUnavailableOfflineDo,
        true,
      ),
      PermissionDeniedFailure() => (
        PapoIcons.clock,
        l.liveUnavailableClosedTitle,
        l.liveUnavailableClosedBody,
        l.liveUnavailableClosedDo,
        true,
      ),
      _ => (
        PapoIcons.help,
        l.liveUnavailableOtherTitle,
        failureMessage(l, failure),
        l.liveUnavailableOfflineDo,
        true,
      ),
    };
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space5),
      children: [
        Center(child: IconTile(icon, size: m.iconTile * 1.5)),
        SizedBox(height: m.space4),
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: m.space2),
        Text(body, style: text.bodyLarge, textAlign: TextAlign.center),
        SizedBox(height: m.space4),
        PapoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.liveWhatToDo,
                style: text.labelLarge?.copyWith(color: c.inkMuted),
              ),
              SizedBox(height: m.space1),
              Text(todo, style: text.bodyLarge),
            ],
          ),
        ),
        SizedBox(height: m.space5),
        if (canRetry) ...[
          PapoButton(label: l.liveTryAgain, onPressed: onRetry),
          SizedBox(height: m.space2),
        ],
        PapoButton(
          label: l.liveEndedPractice,
          tone: canRetry ? PapoButtonTone.quiet : PapoButtonTone.primary,
          onPressed: onPractice,
        ),
        SizedBox(height: m.space2),
        TextButton(onPressed: onBack, child: Text(l.liveBackToClasses)),
      ],
    );
  }
}
