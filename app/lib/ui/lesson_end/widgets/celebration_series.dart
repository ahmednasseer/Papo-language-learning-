import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/lesson_end/widgets/end_steps.dart';

/// The frame of the lesson-end series («سلسلة احتفال نهاية الدرس»): one
/// [EndStep] at a time under a row of dots and «تخطّي». A tap anywhere moves
/// on; «تخطّي» and the last tap go to the summary. With «احتفالات قليلة» or
/// reduced motion the caller skips the series and shows the one still
/// summary («مدد الحركة»).
///
/// The steps come from `endStepsFor`; this frame knows nothing about them,
/// so a new step is one entry in that list.
class CelebrationSeries extends StatefulWidget {
  const new({required this.steps, required this.onFinished, super.key});

  final List<EndStep> steps;
  final VoidCallback onFinished;

  @override
  State<CelebrationSeries> createState() => _CelebrationSeriesState();
}

class _CelebrationSeriesState extends State<CelebrationSeries> {
  int _page = 0;

  void _next() {
    if (_page + 1 >= widget.steps.length) {
      widget.onFinished();
    } else {
      setState(() => _page++);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) return const SizedBox.shrink();
    final m = context.metrics;
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final step = widget.steps[_page];
    final ink = step.onBrand ? c.onBrand : c.inkMuted;
    final page = Theme(
      // Text on the brand page reads light without each page restyling it.
      data: step.onBrand
          ? Theme.of(context).copyWith(
              textTheme: Theme.of(context).textTheme
                  .apply(bodyColor: c.onBrand, displayColor: c.onBrand),
            )
          : Theme.of(context),
      child: Builder(builder: step.build),
    );
    return AnimatedContainer(
      duration: context.motion.screen,
      color: step.onBrand ? c.brand : c.background,
      child: Semantics(
        button: true,
        label: l10n.endTapToContinue,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _next,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  m.space5,
                  m.space2,
                  m.space2,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _Dots(
                        count: widget.steps.length,
                        current: _page,
                        onBrand: step.onBrand,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onFinished,
                      style: TextButton.styleFrom(foregroundColor: ink),
                      child: Text(l10n.endSkip),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: context.motion.screen,
                  child: KeyedSubtree(
                    key: ValueKey('end-${step.id}'),
                    child: page,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.all(m.space5),
                child: Text(
                  l10n.endTapToContinue,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the learner is in the series: the current dot is a short pill.
class _Dots extends StatelessWidget {
  const new({
    required this.count,
    required this.current,
    required this.onBrand,
  });

  final int count;
  final int current;
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final on = onBrand ? c.onBrand : c.brand;
    final off = onBrand ? c.brandRing : c.border;
    return Semantics(
      label: l10n.endStepOf(current + 1, count),
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: context.motion.select,
              width: i == current ? m.space5 : m.space2,
              height: m.space2,
              margin: EdgeInsetsDirectional.only(end: m.space1),
              decoration: BoxDecoration(
                color: i == current ? on : off,
                borderRadius: BorderRadius.circular(m.radiusPill),
              ),
            ),
        ],
      ),
    );
  }
}
