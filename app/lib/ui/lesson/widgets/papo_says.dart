import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

/// Every German word the learner has met, lower case and without article,
/// to its Arabic meaning: the tap-for-meaning hint («تلميح قبل الإجابة»).
final glossaryProvider = FutureProvider<Map<String, String>>((ref) async {
  ref.watch(contentVersionProvider);
  final packs = await ref.read(lessonRepositoryProvider).packs();
  final out = <String, String>{};
  if (packs case Ok(:final value)) {
    for (final p in value) {
      for (final w in p.words) {
        out[_key(w.de)] = w.ar;
        for (final part in w.de.split(' ')) {
          out.putIfAbsent(_key(part), () => w.ar);
        }
      }
    }
  }
  return out;
});

/// German forms of the words this lesson introduces («كلمة جديدة باينة»).
final FutureProviderFamily<List<String>, String> newWordsProvider =
    FutureProvider.family<List<String>, String>((ref, lessonId) async {
      ref.watch(contentVersionProvider);
      final packs = await ref.read(lessonRepositoryProvider).packs();
      return switch (packs) {
        Ok(:final value) => [
          for (final p in value)
            for (final w in p.words)
              if (w.lessonId == lessonId) w.de,
        ],
        Err() => const [],
      };
    });

String _key(String de) => de
    .toLowerCase()
    .replaceAll(RegExp(r'^(der|die|das)\s+'), '')
    .replaceAll(RegExp('[!?.,;:]'), '')
    .trim();

/// Papo says the exercise's line in a speech bubble, the way a friend would
/// («Papo صاحبك مش أداة»، «Papo مرتبط بالنطق»). He talks while the line
/// plays. German words with a known meaning are dotted: one tap shows the
/// Arabic. Words new in this lesson are purple, with the «كلمة جديدة» badge
/// above («كلمة جديدة باينة»).
class PapoSays extends ConsumerStatefulWidget {
  const new({
    required this.line,
    this.german = true,
    this.newWords = const [],
    this.onPlay,
    super.key,
  });

  final String line;
  final bool german;

  /// German forms (as written in the lesson's words) new in this lesson.
  final List<String> newWords;
  final VoidCallback? onPlay;

  @override
  ConsumerState<PapoSays> createState() => _PapoSaysState();
}

class _PapoSaysState extends ConsumerState<PapoSays> {
  bool _talking = false;

  Future<void> _play() async {
    final play = widget.onPlay;
    if (play == null) return;
    setState(() => _talking = true);
    play();
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) setState(() => _talking = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final glossary = ref.watch(glossaryProvider).value ?? const {};
    final news = {for (final w in widget.newWords) _key(w)};
    final hasNew =
        widget.german &&
        widget.line.split(' ').any((t) => news.contains(_key(t)));

    final bubble = Container(
      padding: EdgeInsetsDirectional.all(m.space3),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(m.radiusLarge),
        border: Border.all(color: c.border, width: 2),
      ),
      child: Row(
        children: [
          if (widget.onPlay != null)
            IconButton(
              onPressed: _play,
              tooltip: l10n.exListenPlay,
              icon: PapoIcon(PapoIcons.speaker, color: c.brand),
            ),
          Flexible(
            child: widget.german
                ? _TappableGerman(
                    line: widget.line,
                    glossary: glossary,
                    news: news,
                    style: text.titleLarge,
                  )
                : Text(widget.line, style: text.titleLarge),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasNew) ...[
          Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: m.space2,
              vertical: m.space1 / 2,
            ),
            decoration: BoxDecoration(
              color: c.brandSoft,
              borderRadius: BorderRadius.circular(m.radiusSmall),
            ),
            child: Text(
              l10n.exNewWord,
              style: text.labelMedium?.copyWith(color: c.brandDeep),
            ),
          ),
          SizedBox(height: m.space2),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            PapoMascot(size: m.nodeSizeCurrent * 1.1, talking: _talking),
            SizedBox(width: m.space2),
            Expanded(child: bubble),
          ],
        ),
      ],
    );
  }
}

class _TappableGerman extends StatelessWidget {
  const new({
    required this.line,
    required this.glossary,
    required this.news,
    this.style,
  });

  final String line;
  final Map<String, String> glossary;
  final Set<String> news;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final words = line.split(' ');
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final w in words)
            if (glossary[_key(w)] case final meaning?)
              _HintWord(
                word: w,
                meaning: meaning,
                isNew: news.contains(_key(w)),
                style: style,
                line: c.brand,
                newInk: c.brandDeep,
              )
            else
              GermanText(w, style: style),
        ],
      ),
    );
  }
}

/// A dotted German word: tap shows its Arabic meaning just under it.
class _HintWord extends StatelessWidget {
  const new({
    required this.word,
    required this.meaning,
    required this.isNew,
    required this.line,
    required this.newInk,
    this.style,
  });

  final String word;
  final String meaning;
  final bool isNew;
  final Color line;
  final Color newInk;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: meaning,
      triggerMode: TooltipTriggerMode.tap,
      preferBelow: true,
      showDuration: const Duration(seconds: 3),
      child: Semantics(
        button: true,
        hint: l10n.exWordMeaningHint,
        child: Container(
          constraints: BoxConstraints(minHeight: context.metrics.minTouch),
          alignment: Alignment.center,
          child: Text.rich(
            TextSpan(text: word, locale: GermanText.german),
            locale: GermanText.german,
            style: style?.copyWith(
              color: isNew ? newInk : null,
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationColor: line,
              decorationThickness: 2,
            ),
          ),
        ),
      ),
    );
  }
}
