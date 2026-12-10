import 'package:flutter/material.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

/// Answer feedback: colour + mark + sentence, never colour alone («شكل الرد على
/// الإجابة»).
/// Hint first, then answer with reason and next step («تلميح قبل الإجابة»,
/// «التصحيح بيقول الخطوة الجاية»).
/// Speaking and matching get a neutral panel with no ✓/✗ («الكلام من غير X أحمر»).
/// Announced to screen readers as a live region.
class FeedbackPanel extends StatelessWidget {
  const new({
    required this.step,
    required this.onNext,
    this.practice = false,
    this.peek = true,
    super.key,
  });

  /// The small Papo on a right answer; off while the bigger `FixedPeek`
  /// shows, so there is one Papo at a time.
  final bool peek;

  final LessonStep step;
  final VoidCallback onNext;
  final bool practice;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ok = step is ShowingCorrect;
    // «قرّبت» is not a mistake: brand colours, never the wrong red.
    final near = switch (step) {
      ShowingHint(:final nearMiss) => nearMiss,
      _ => false,
    };
    final (
      Color surface,
      Color ink,
      PapoIconData icon,
      PapoButtonTone tone,
    ) = practice
        ? (c.brandSoft, c.brandDeep, PapoIcons.speaking, PapoButtonTone.primary)
        : near
        ? (c.brandSoft, c.brandDeep, PapoIcons.star, PapoButtonTone.primary)
        : ok
        ? (
            c.correctSurface,
            c.correctInk,
            PapoIcons.checkCircle,
            PapoButtonTone.correct,
          )
        : (
            c.wrongSurface,
            c.wrongInk,
            PapoIcons.crossCircle,
            PapoButtonTone.wrong,
          );

    final (
      String title,
      List<(String, String)> lines,
      String action,
    ) = switch (step) {
      ShowingCorrect(:final answer, :final reason) when practice => (
        l10n.fbPracticeTitle,
        [
          (l10n.fbPracticeModel, _isolate(answer)),
          if (reason case final r? when r.isNotEmpty) (l10n.fbWhy, r),
        ],
        l10n.continueAction,
      ),
      ShowingCorrect(:final answer, :final reason) => (
        l10n.fbCorrectTitle,
        [
          (l10n.fbCorrectMeaning, _isolate(answer)),
          if (reason case final r? when r.isNotEmpty) ('', r),
        ],
        l10n.continueAction,
      ),
      ShowingHint(nearMiss: true) => (
        l10n.fbNearMissTitle,
        [('', l10n.fbNearMissBody)],
        l10n.tryAgain,
      ),
      ShowingHint(:final hint) => (
        l10n.fbHintTitle,
        [(l10n.fbHintLabel, hint)],
        l10n.tryAgain,
      ),
      ShowingAnswer(:final answer, :final reason, :final nextTime) => (
        l10n.fbRevealTitle,
        [
          (l10n.fbRevealAnswer, _isolate(answer)),
          (l10n.fbWhy, reason),
          (l10n.fbNextTime, nextTime),
          ('', l10n.fbComesBack),
        ],
        l10n.continueAction,
      ),
      Answering() => ('', const <(String, String)>[], ''),
    };

    // At text scale 2.0 the panel can be tall: it scrolls instead of
    // overflowing, and never takes more than 60% of the screen («اختبار RTL
    // بتكبير 2»).
    final maxHeight = MediaQuery.sizeOf(context).height * 0.6;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(color: surface),
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(m.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    PapoIcon(icon, color: ink, size: m.space6),
                    SizedBox(width: m.space2),
                    Expanded(
                      child: Text(
                        title,
                        style: text.titleLarge?.copyWith(color: ink),
                      ),
                    ),
                    // Papo peeks at a correct answer: 1.3 s, then holds.
                    if (ok && peek)
                      PapoMascot(size: m.space6 * 2, scene: PapoScene.peek),
                  ],
                ),
              ),
              for (final (label, value) in lines) ...[
                SizedBox(height: m.space2),
                Text.rich(
                  TextSpan(
                    children: [
                      if (label.isNotEmpty)
                        TextSpan(
                          text: '$label ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      TextSpan(text: value),
                    ],
                  ),
                  style: text.bodyMedium?.copyWith(color: ink),
                ),
              ],
              SizedBox(height: m.space4),
              PapoButton(label: action, onPressed: onNext, tone: tone),
            ],
          ),
        ),
      ),
    );
  }
}

/// Answers usually start with German; a first-strong isolate keeps their
/// punctuation on the right side inside the Arabic panel («الألماني LTR
/// لوحده»).
String _isolate(String value) => '\u2068$value\u2069';
