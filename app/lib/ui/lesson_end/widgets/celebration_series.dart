import 'package:flutter/material.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

/// The lesson-end series before the summary («سلسلة احتفال نهاية الدرس»):
/// short screens, each one real fact about this lesson, every one skipped by
/// one tap, and «تخطّي» jumps to the summary. Papo's dance is the 1.5 s
/// [PapoScene.celebrate] and then stops («احتفال قصير»).
///
/// A screen is shown only when its fact happened: the no-mistakes title only
/// for a perfect lesson. With «احتفالات قليلة» or reduced motion the caller
/// skips the series and shows the one still summary («مدد الحركة»).
class CelebrationSeries extends StatefulWidget {
  const new({
    required this.result,
    required this.lesson,
    required this.onFinished,
    super.key,
  });

  final LessonResult result;
  final Lesson? lesson;
  final VoidCallback onFinished;

  @override
  State<CelebrationSeries> createState() => _CelebrationSeriesState();
}

class _CelebrationSeriesState extends State<CelebrationSeries> {
  int _page = 0;

  List<Widget Function(BuildContext)> get _pages => [
    _done,
    if (widget.result.perfect) _noMistakes,
    _numbers,
    if (widget.lesson != null) _canNow,
  ];

  void _next() {
    if (_page + 1 >= _pages.length) {
      widget.onFinished();
    } else {
      setState(() => _page++);
    }
  }

  Widget _done(BuildContext context) {
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    return _Page(
      top: PapoMascot(
        size: m.nodeSizeCurrent * 1.8,
        mood: PapoMood.celebrate,
        scene: PapoScene.celebrate,
      ),
      title: l10n.doneTitle(widget.result.perfect.toString()),
      body: widget.lesson?.titleAr,
    );
  }

  Widget _noMistakes(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Page(title: l10n.endNoMistakesTitle, body: l10n.endNoMistakesBody);
  }

  Widget _numbers(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = widget.result;
    return _Page(
      title: l10n.endNumbersTitle,
      body: l10n.donePendingNote,
      extra: Wrap(
        alignment: WrapAlignment.center,
        spacing: context.metrics.space3,
        runSpacing: context.metrics.space3,
        children: [
          _Stat(value: l10n.doneXp(r.xp), label: 'XP'),
          if (r.newWords > 0)
            _Stat(value: '+${r.newWords}', label: l10n.endWordsLabel),
        ],
      ),
    );
  }

  Widget _canNow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lesson = widget.lesson!;
    final c = context.colors;
    return _Page(
      title: l10n.doneCanNow('other'),
      body: lesson.canDoAr,
      extra: GermanText(
        lesson.canDoDe,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: c.brandDeep),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Semantics(
      button: true,
      label: l10n.endTapToContinue,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _next,
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: widget.onFinished,
                child: Text(l10n.endSkip),
              ),
            ),
            Expanded(
              child: KeyedSubtree(
                key: ValueKey(_page),
                child: _pages[_page](context),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.all(m.space4),
              child: Text(
                l10n.endTapToContinue,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: c.inkMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const new({required this.title, this.top, this.body, this.extra});

  final Widget? top;
  final String title;
  final String? body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final body = this.body;
    final top = this.top;
    final extra = this.extra;
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.all(m.space5),
      child: Column(
        children: [
          if (top != null) ...[top, SizedBox(height: m.space4)],
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: text.headlineSmall,
            ),
          ),
          if (body != null) ...[
            SizedBox(height: m.space2),
            Text(body, textAlign: TextAlign.center, style: text.bodyLarge),
          ],
          if (extra != null) ...[SizedBox(height: m.space4), extra],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const new({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsetsDirectional.all(m.space4),
      decoration: BoxDecoration(
        color: c.brandSoft,
        borderRadius: BorderRadius.circular(m.space3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: text.headlineSmall),
          Text(label, style: text.bodySmall?.copyWith(color: c.inkMuted)),
        ],
      ),
    );
  }
}
