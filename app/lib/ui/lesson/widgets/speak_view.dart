import 'package:flutter/material.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/lesson/lesson_draft.dart';

/// "رد بصوتك". Papo asks, the learner answers out loud.
///
/// - The microphone is asked for here, the first time, with the reason
///   and a "بعدين" that turns the exercise into tap-only («الصلاحية في وقتها»).
/// - A calm line first: mistakes are normal and nobody else hears («طمأنة قبل
/// الكلام»).
/// - No red, no wrong buzz, ever («الكلام من غير X أحمر», «الكلام من غير صوت
/// غلط»).
class SpeakView extends StatelessWidget {
  const new({
    required this.exercise,
    required this.mic,
    required this.enabled,
    required this.onPlayPrompt,
    required this.onPlayTarget,
    required this.onAllowMic,
    required this.onLater,
    required this.onToggleRecord,
    required this.onSaidSilently,
    super.key,
  });

  final SpeakExercise exercise;
  final MicStep mic;
  final bool enabled;
  final VoidCallback onPlayPrompt;
  final VoidCallback onPlayTarget;
  final VoidCallback onAllowMic;
  final VoidCallback onLater;
  final VoidCallback onToggleRecord;
  final VoidCallback onSaidSilently;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.exSpeakTitle, style: text.titleLarge),
        SizedBox(height: m.space3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            PapoMascot(size: m.nodeSize, talking: true),
            SizedBox(width: m.space2),
            Expanded(
              child: Semantics(
                button: true,
                label: l10n.exSpeakPlayPrompt(exercise.promptAr),
                child: InkWell(
                  onTap: onPlayPrompt,
                  borderRadius: BorderRadius.circular(m.radiusLarge),
                  child: Container(
                    constraints: BoxConstraints(minHeight: m.minTouch),
                    padding: EdgeInsetsDirectional.all(m.space3),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(m.radiusLarge),
                      border: Border.all(color: c.border, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GermanText(exercise.promptDe, style: text.titleMedium),
                        Text(
                          l10n.exSpeakPromptMeaning(exercise.promptAr),
                          style: text.bodySmall?.copyWith(color: c.inkMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: m.space4),
        Text(
          l10n.exSpeakSay,
          style: text.bodyMedium?.copyWith(color: c.inkMuted),
        ),
        Row(
          children: [
            Expanded(
              child: GermanText(exercise.targetDe, style: text.headlineSmall),
            ),
            IconButton(
              onPressed: onPlayTarget,
              tooltip: l10n.exSpeakHearModel,
              icon: PapoIcon(PapoIcons.speaker, color: c.brand),
            ),
          ],
        ),
        SizedBox(height: m.space4),
        switch (mic) {
          MicStep.ask => _MicAsk(onAllow: onAllowMic, onLater: onLater),
          MicStep.ready || MicStep.recording => _Recorder(
            recording: mic == MicStep.recording,
            enabled: enabled,
            onTap: onToggleRecord,
          ),
          MicStep.silent => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.exSpeakSilentHelp, style: text.bodyMedium),
              SizedBox(height: m.space3),
              PapoButton(
                label: l10n.exSpeakHearSentence,
                onPressed: onPlayTarget,
                tone: PapoButtonTone.quiet,
              ),
              SizedBox(height: m.space2),
              PapoButton(
                label: l10n.exSpeakSaidIt,
                onPressed: enabled ? onSaidSilently : null,
              ),
            ],
          ),
        },
      ],
    );
  }
}

class _MicAsk extends StatelessWidget {
  const new({required this.onAllow, required this.onLater});

  final VoidCallback onAllow;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.brandSoft,
        borderRadius: BorderRadius.circular(m.radiusLarge),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.all(m.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.exSpeakMicWhy, style: text.titleMedium),
            SizedBox(height: m.space1),
            Text(l10n.exSpeakReassure, style: text.bodyMedium),
            SizedBox(height: m.space4),
            PapoButton(label: l10n.exSpeakMicAllow, onPressed: onAllow),
            SizedBox(height: m.space2),
            TextButton(onPressed: onLater, child: Text(l10n.exSpeakMicLater)),
          ],
        ),
      ),
    );
  }
}

class _Recorder extends StatelessWidget {
  const new({
    required this.recording,
    required this.enabled,
    required this.onTap,
  });

  final bool recording;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final size = m.nodeSizeCurrent;
    return Column(
      children: [
        Semantics(
          button: true,
          enabled: enabled,
          label: recording ? l10n.exSpeakStop : l10n.exSpeakRecord,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: enabled ? onTap : null,
            child: AnimatedContainer(
              duration: context.motion.select,
              width: size,
              height: size,
              decoration: BoxDecoration(
                // Neutral, never red («الكلام من غير X أحمر»): brand when idle,
                // deep brand
                // with a ring while recording.
                color: recording ? c.brandDeep : c.brand,
                shape: BoxShape.circle,
                boxShadow: [
                  if (recording) BoxShadow(color: c.brandRing, spreadRadius: 8),
                ],
              ),
              child: PapoIcon(
                recording ? PapoIcons.stop : PapoIcons.mic,
                color: c.onBrand,
                size: size * 0.45,
              ),
            ),
          ),
        ),
        SizedBox(height: m.space2),
        Semantics(
          liveRegion: true,
          child: Text(
            recording ? l10n.exSpeakRecording : l10n.exSpeakTapToTalk,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
