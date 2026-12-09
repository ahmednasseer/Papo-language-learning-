import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/domain/models/story.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/stories/stories_screen.dart';

/// One story chapter (P5). Lines appear one by one with their audio; the
/// Arabic shows on tap only, so the learner reads German first («الاسترجاع من
/// الدماغ»).
/// Questions can be retried with no penalty; leaving keeps nothing lost.
class StoryPlayerScreen extends ConsumerStatefulWidget {
  const new({required this.storyId, super.key});

  final String storyId;

  @override
  ConsumerState<StoryPlayerScreen> createState() => _StoryPlayerScreenState();
}

class _StoryPlayerScreenState extends ConsumerState<StoryPlayerScreen> {
  int _step = 0;
  int? _pick;
  int _tries = 0;
  int _firstTry = 0;
  bool _finished = false;
  final Set<int> _translated = {};

  Story? get _story {
    final data = ref.read(storiesProvider).value;
    return data?.$1.stories.where((s) => s.id == widget.storyId).firstOrNull;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _playCurrent());
  }

  void _playCurrent() {
    final st = _story?.steps.elementAtOrNull(_step);
    if (st is StoryLine) {
      unawaited(ref.read(audioServiceProvider).play(st.audioId));
    }
  }

  Future<void> _next() async {
    final story = _story;
    if (story == null) return;
    final cur = story.steps[_step];
    if (cur is StoryQuestion && _pick != cur.correct) return;
    if (_step >= story.steps.length - 1) {
      final questions = story.steps.whereType<StoryQuestion>().length;
      await ref
          .read(storiesRepositoryProvider)
          .finish(
            story.id,
            firstTry: _firstTry,
            questions: questions,
            wordIds: story.wordIds,
          );
      ref.invalidate(storiesProvider);
      if (mounted) setState(() => _finished = true);
      return;
    }
    setState(() {
      _step++;
      _pick = null;
      _tries = 0;
    });
    _playCurrent();
  }

  void _answer(StoryQuestion q, int i) {
    if (_pick == q.correct) return;
    setState(() {
      _pick = i;
      if (i == q.correct && _tries == 0) _firstTry++;
      if (i != q.correct) _tries++;
    });
  }

  Future<void> _leave() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.storyLeaveTitle),
        content: Text(l.storyLeaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.storyContinue),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.quitExit),
          ),
        ],
      ),
    );
    if ((ok ?? false) && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    ref.watch(storiesProvider);
    final story = _story;
    if (story == null) return const Scaffold(body: SizedBox.shrink());
    if (_finished) return _done(story);
    final cur = story.steps[_step];
    final shown = [
      for (var i = 0; i <= _step; i++)
        if (story.steps[i] case final StoryLine line) (i, line),
    ].reversed.toList();
    return Scaffold(
      appBar: PapoTopBar(title: story.titleDe, onBack: _leave),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: _step / (story.steps.length - 1),
              color: c.correctAccent,
            ),
            Expanded(
              child: ListView(
                reverse: true,
                padding: EdgeInsetsDirectional.all(m.space4),
                children: [
                  if (cur case final StoryQuestion q) ...[
                    for (final (i, o) in q.options.indexed)
                      Padding(
                        padding: EdgeInsetsDirectional.only(top: m.space2),
                        child: PapoChoiceTile(
                          label: o,
                          selected: _pick == i,
                          onTap: () => _answer(q, i),
                        ),
                      ),
                    Text(q.question, style: text.titleLarge),
                    if (_pick != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _pick == q.correct
                              ? l.storyRight(q.why)
                              : l.storyAlmost,
                          style: text.bodyMedium?.copyWith(
                            color: _pick == q.correct
                                ? c.correctInk
                                : c.wrongInk,
                          ),
                        ),
                      ),
                  ],
                  for (final (i, line) in shown) ...[
                    SizedBox(height: m.space2),
                    _Bubble(
                      line: line,
                      current: i == _step,
                      showAr: _translated.contains(i),
                      onPlay: () =>
                          ref.read(audioServiceProvider).play(line.audioId),
                      onTranslate: () => setState(
                        () => _translated.contains(i)
                            ? _translated.remove(i)
                            : _translated.add(i),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.all(m.space4),
              child: PapoButton(
                label: _step >= story.steps.length - 1
                    ? l.storyFinish
                    : l.continueAction,
                onPressed: cur is StoryQuestion && _pick != cur.correct
                    ? null
                    : _next,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _done(Story story) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final questions = story.steps.whereType<StoryQuestion>().length;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsetsDirectional.all(m.space5),
          children: [
            Center(
              child: PapoMascot(
                size: m.nodeSizeCurrent * 1.5,
                mood: PapoMood.celebrate,
              ),
            ),
            Text(
              l.storyDone,
              textAlign: TextAlign.center,
              style: text.headlineSmall,
            ),
            Text(
              story.canDoAr,
              textAlign: TextAlign.center,
              style: text.bodyLarge,
            ),
            SizedBox(height: m.space3),
            Text(
              l.storyFirstTry(_firstTry, questions),
              textAlign: TextAlign.center,
              style: text.bodyMedium,
            ),
            SizedBox(height: m.space3),
            SectionTitle(l.storyNewWords),
            for (final (de, ar) in story.newWords)
              ListTile(
                contentPadding: EdgeInsetsDirectional.zero,
                title: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GermanText(de),
                ),
                subtitle: Text(ar),
              ),
            SizedBox(height: m.space4),
            PapoButton(
              label: l.guideStart,
              onPressed: () => context.go('/learn'),
            ),
            TextButton(
              onPressed: () => context.pop(),
              child: Text(l.practiceStories),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const new({
    required this.line,
    required this.current,
    required this.showAr,
    required this.onPlay,
    required this.onTranslate,
  });

  final StoryLine line;
  final bool current;
  final bool showAr;
  final VoidCallback onPlay;
  final VoidCallback onTranslate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final who = switch (line.who) {
      Speaker.narrator => null,
      Speaker.lina => l.storyLina,
      Speaker.karim => l.storyKarim,
    };
    final mine = line.who == Speaker.karim;
    return Align(
      alignment: line.who == Speaker.narrator
          ? Alignment.center
          : mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        padding: EdgeInsetsDirectional.all(m.space3),
        decoration: BoxDecoration(
          color: line.who == Speaker.narrator
              ? c.background
              : (mine ? c.brandSoft : c.card),
          borderRadius: BorderRadius.circular(m.radiusLarge),
          border: Border.all(color: current ? c.brandRing : c.border, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (who != null)
              Text(who, style: text.labelMedium?.copyWith(color: c.brandDeep)),
            GermanText(line.de, style: text.bodyLarge),
            if (showAr)
              Text(
                line.ar,
                style: text.bodyMedium?.copyWith(color: c.inkMuted),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onPlay,
                  tooltip: l.exListenPlay,
                  icon: PapoIcon(PapoIcons.speaker, color: c.brand),
                ),
                TextButton(
                  onPressed: onTranslate,
                  child: Text(
                    showAr ? l.storyHideTranslation : l.storyTranslate,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
