import 'package:flutter/material.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/lesson_end/lesson_end_view_model.dart';
import 'package:papo/ui/lesson_end/widgets/end_motion.dart';
import 'package:papo/ui/lesson_end/widgets/end_stat_cards.dart';

// The pages of the lesson-end series, one per fact (End and EndPlay
// boards). Each page's motion ends within 1.5 s («احتفال قصير»), then it
// waits for a tap.

/// 1 · «خلصت الدرس!»: Papo flies in on the brand colour and plays the 1.5 s
/// celebrate scene, a few confetti fall, then the title pops.
class EndDonePage extends StatelessWidget {
  const new({required this.state, super.key});

  final LessonEndUiState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lesson = state.lesson;
    final number = state.lessonNumber;
    final count = state.lessonCount;
    final size = m.nodeSizeCurrent * 2.6;
    final sub = [
      if (lesson != null) '«${lesson.titleAr}»',
      if (number != null && count != null) l10n.endLessonOf(number, count),
    ].join(' · ');
    return Stack(
      children: [
        const Positioned.fill(child: _Confetti()),
        _Centered(
          children: [
            Enter(
              kind: EnterKind.fly,
              delay: const Duration(milliseconds: 100),
              duration: const Duration(milliseconds: 800),
              child: Container(
                width: size * 1.2,
                height: size * 1.2,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.brandSoft,
                  shape: BoxShape.circle,
                ),
                child: PapoMascot(
                  size: size,
                  mood: PapoMood.celebrate,
                  scene: PapoScene.celebrate,
                ),
              ),
            ),
            SizedBox(height: m.space5),
            Enter(
              kind: EnterKind.pop,
              delay: const Duration(milliseconds: 700),
              child: Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  lesson == null ? l10n.doneReviewTitle : l10n.endDoneTitle,
                  textAlign: TextAlign.center,
                  style: text.displaySmall?.copyWith(
                    color: c.onBrand,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            if (sub.isNotEmpty) ...[
              SizedBox(height: m.space2),
              Enter(
                delay: const Duration(milliseconds: 850),
                child: Text(
                  sub,
                  textAlign: TextAlign.center,
                  style: text.titleMedium?.copyWith(color: c.brandSoft),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// 2 · The title earned in this lesson, only when it happened.
class EndTitlePage extends StatelessWidget {
  const new({required this.title, super.key});

  final EndTitle title;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (icon, name, body) = switch (title.kind) {
      EndTitleKind.speaking => (
        PapoIcons.mic,
        l10n.endTitleSpeaking,
        l10n.endTitleSpeakingBody(title.count),
      ),
      EndTitleKind.noMistakes => (
        PapoIcons.star,
        l10n.endNoMistakesTitle,
        l10n.endNoMistakesBody,
      ),
      EndTitleKind.fixed => (
        PapoIcons.replay,
        l10n.endTitleFixed(title.count),
        l10n.endTitleFixedBody,
      ),
    };
    final tile = m.nodeSizeCurrent * 2.4;
    return _Centered(
      children: [
        Enter(
          kind: EnterKind.flip,
          duration: const Duration(milliseconds: 600),
          child: Container(
            width: tile,
            height: tile,
            decoration: BoxDecoration(
              color: c.rewardSoft,
              borderRadius: BorderRadius.circular(m.radiusXl),
              border: Border(
                top: BorderSide(color: c.rewardSoftEdge, width: 3),
                left: BorderSide(color: c.rewardSoftEdge, width: 3),
                right: BorderSide(color: c.rewardSoftEdge, width: 3),
                bottom: BorderSide(color: c.rewardSoftEdge, width: 8),
              ),
            ),
            child: PapoIcon(icon, color: c.rewardDeep, size: tile * 0.55),
          ),
        ),
        SizedBox(height: m.space5),
        Enter(
          delay: const Duration(milliseconds: 400),
          child: Text(
            l10n.endTitleEyebrow,
            style: text.titleSmall?.copyWith(
              color: c.rewardDeep,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(height: m.space1),
        Enter(
          kind: EnterKind.pop,
          delay: const Duration(milliseconds: 500),
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        SizedBox(height: m.space3),
        Enter(
          delay: const Duration(milliseconds: 800),
          child: Text(
            body,
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(color: c.inkMuted),
          ),
        ),
      ],
    );
  }
}

/// 3 · «أرقامك»: three cards that count up.
class EndNumbersPage extends StatelessWidget {
  const new({required this.result, super.key});

  final LessonResult result;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return _Centered(
      children: [
        Enter(
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l10n.endNumbersTitle,
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        SizedBox(height: m.space5),
        EndStatCards(result: result),
        SizedBox(height: m.space5),
        Enter(
          delay: const Duration(milliseconds: 900),
          child: Text(
            l10n.donePendingNote,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: c.inkMuted),
          ),
        ),
      ],
    );
  }
}

/// 4 · «بقيت تقدر»: what the learner can now do, in Arabic and German, the
/// words so far and the way to A1 («إشارات تقدم بتتغير»).
class EndCanNowPage extends StatelessWidget {
  const new({required this.state, super.key});

  final LessonEndUiState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lesson = state.lesson!;
    final r = state.result;
    return _Centered(
      stretch: true,
      children: [
        Enter(
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l10n.endCanNowTitle,
              textAlign: TextAlign.center,
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        SizedBox(height: m.space5),
        Enter(
          delay: const Duration(milliseconds: 150),
          child: EndCanNowCard(
            canDoAr: lesson.canDoAr,
            canDoDe: lesson.canDoDe,
          ),
        ),
        SizedBox(height: m.space4),
        Enter(
          delay: const Duration(milliseconds: 300),
          child: Container(
            padding: EdgeInsetsDirectional.all(m.space4),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(m.radiusCard),
              border: Border(
                top: BorderSide(color: c.border, width: 2),
                left: BorderSide(color: c.border, width: 2),
                right: BorderSide(color: c.border, width: 2),
                bottom: BorderSide(color: c.border, width: 5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Wraps under the label at large text instead of overflowing.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: m.space2,
                  children: [
                    Text(l10n.endTotalWords, style: text.bodyLarge),
                    Text.rich(
                      TextSpan(
                        text: l10n.endWordsCount(r.totalWords),
                        children: [
                          if (r.newWords > 0)
                            TextSpan(
                              // An LTR isolate keeps «(+5)» whole.
                              text: ' \u2066(+${r.newWords})\u2069',
                              style: TextStyle(color: c.correctInk),
                            ),
                        ],
                      ),
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: m.space3),
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.endPathA1, style: text.bodyLarge),
                    ),
                    Text(
                      '${state.a1Percent}%',
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: m.space2),
                _Bar(value: state.a1Percent / 100),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// «بقيت تقدر…» in Arabic with the German under it, also used by the summary.
class EndCanNowCard extends StatelessWidget {
  const new({required this.canDoAr, required this.canDoDe, super.key});

  final String canDoAr;
  final String canDoDe;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsetsDirectional.all(m.space4),
      decoration: BoxDecoration(
        color: c.brandSoft,
        borderRadius: BorderRadius.circular(m.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(canDoAr, style: text.titleMedium),
          SizedBox(height: m.space2),
          GermanText(
            canDoDe,
            style: text.titleMedium?.copyWith(color: c.brandDeep),
          ),
        ],
      ),
    );
  }
}

/// 5 · The streak, once a day: the flame lights, the number, the last seven
/// days as dots, today ringed («السلسلة بدرس واحد»، «سلسلة بتسامح»).
class EndStreakPage extends StatelessWidget {
  const new({required this.result, super.key});

  final LessonResult result;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final r = result;
    return _Centered(
      children: [
        Enter(
          kind: EnterKind.pop,
          duration: const Duration(milliseconds: 700),
          child: PapoIcon(
            PapoIcons.flame,
            color: c.reward,
            size: m.nodeSizeCurrent * 2,
          ),
        ),
        SizedBox(height: m.space3),
        CountUp(
          value: r.streakDays,
          format: (v) => '$v',
          delay: const Duration(milliseconds: 400),
          style: text.displayLarge?.copyWith(
            color: c.rewardDeep,
            fontWeight: FontWeight.w800,
          ),
        ),
        Enter(
          delay: const Duration(milliseconds: 800),
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l10n.endStreakDays(r.streakDays),
              textAlign: TextAlign.center,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        if (r.week.length == 7) ...[
          SizedBox(height: m.space4),
          Enter(
            delay: const Duration(milliseconds: 900),
            child: EndWeekDots(week: r.week),
          ),
        ],
        SizedBox(height: m.space4),
        Enter(
          delay: const Duration(milliseconds: 1000),
          child: Container(
            padding: EdgeInsetsDirectional.all(m.space3),
            decoration: BoxDecoration(
              color: c.rewardSoft,
              borderRadius: BorderRadius.circular(m.radiusCard),
            ),
            child: Text(
              l10n.endStreakBody,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: c.rewardDeep),
            ),
          ),
        ),
      ],
    );
  }
}

/// Seven dots, oldest first, today ringed. Filled = a lesson that day.
class EndWeekDots extends StatelessWidget {
  const new({required this.week, super.key});

  final List<bool> week;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final dot = m.space6;
    return Semantics(
      label: l10n.endWeekLabel(week.where((d) => d).length),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, done) in week.indexed)
            Container(
              width: dot,
              height: dot,
              margin: EdgeInsetsDirectional.symmetric(horizontal: m.space1),
              decoration: BoxDecoration(
                color: done ? c.reward : c.border,
                shape: BoxShape.circle,
                border: i == week.length - 1
                    ? Border.all(color: c.rewardDeep, width: 3)
                    : null,
              ),
              child: done
                  ? PapoIcon(PapoIcons.check, color: c.onBrand, size: dot * .6)
                  : null,
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const new({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    return ClipRRect(
      borderRadius: BorderRadius.circular(m.radiusPill),
      child: SizedBox(
        height: m.space3,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0, 1)),
          duration: context.motion.reduced
              ? Duration.zero
              : const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => LinearProgressIndicator(
            value: v,
            backgroundColor: c.border,
            color: c.correctAccent,
          ),
        ),
      ),
    );
  }
}

/// A page's column, centred in the space between the top row and the hint.
class _Centered extends StatelessWidget {
  const new({required this.children, this.stretch = false});

  final List<Widget> children;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: EdgeInsetsDirectional.symmetric(horizontal: m.space5),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: stretch
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.center,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// A few squares falling once over the first page, 1.4 s, then gone.
class _Confetti extends StatefulWidget {
  const new();

  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: _ConfettiPainter(
              t: _c.value,
              colors: [c.reward, c.rewardSoft, c.correctSurface, c.gemSoft],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  new({required this.t, required this.colors});

  final double t;
  final List<Color> colors;

  /// Fixed pieces (x as a share of the width, start delay, size): the same
  /// fall every time, nothing random («ممنوع العشوائية» keeps rewards fixed;
  /// the motion follows).
  static const List<(double, double, double)> _pieces = [
    (0.10, 0.10, 14),
    (0.30, 0.20, 10),
    (0.62, 0.15, 14),
    (0.85, 0.30, 10),
    (0.48, 0.35, 12),
    (0.20, 0.45, 9),
    (0.75, 0.05, 11),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, (x, delay, side)) in _pieces.indexed) {
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0 || p >= 1) continue;
      final opacity = p < 0.15 ? p / 0.15 : 1 - p;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: opacity);
      canvas
        ..save()
        ..translate(size.width * x, size.height * 0.05 + size.height * .6 * p)
        ..rotate(p * 5.6 + i)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: side, height: side),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
