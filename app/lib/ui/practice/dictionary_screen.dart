import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/models/audio_id.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/state_message.dart';

final FutureProvider<Result<List<(VocabWord, CardProgress)>>>
_dictionaryProvider =
    FutureProvider.autoDispose<Result<List<(VocabWord, CardProgress)>>>((
      ref,
    ) async {
      final packs = await ref.watch(lessonRepositoryProvider).packs();
      return switch (packs) {
        Err(:final failure) => Err(failure),
        Ok(:final value) => await ref.watch(learnerStoreProvider).dictionary([
          for (final p in value) ...p.words,
        ]),
      };
    });

/// «قاموسي»: every word the learner met, with article, plural, example and
/// how fresh it is. Tapping plays the word («شكل درس الكلمات», «نموذج الذاكرة
/// FSRS»).
class DictionaryScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(_dictionaryProvider);
    final audio = ref.read(audioServiceProvider);
    return Scaffold(
      appBar: PapoTopBar(
        title: l.practiceDictionary,
        onBack: () => context.pop(),
      ),
      body: switch (state) {
        AsyncValue(value: Err(:final failure)) => StateMessage(
          message: failureMessage(l, failure),
          actionLabel: l.retry,
          onAction: () => ref.invalidate(_dictionaryProvider),
        ),
        AsyncValue(value: Ok(value: final all)) => Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.all(m.space4),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  labelText: l.dictionarySearch,
                  prefixIcon: const PapoIcon(PapoIcons.search),
                ),
              ),
            ),
            Expanded(
              child: Builder(
                builder: (context) {
                  final q = Grader.normalizeGerman(_query);
                  final list = [
                    for (final e in all)
                      if (q.isEmpty ||
                          Grader.normalizeGerman(e.$1.display).contains(q) ||
                          e.$1.ar.contains(_query.trim()))
                        e,
                  ];
                  if (all.isEmpty) {
                    return StateMessage(
                      message: l.dictionaryEmpty,
                      actionLabel: l.practiceNextLesson,
                      onAction: () => context.go('/learn'),
                    );
                  }
                  if (list.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsetsDirectional.all(m.space5),
                        child: Text(
                          l.dictionaryNoMatch,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge,
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: m.space4,
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final (w, p) = list[i];
                      final (tag, bg, fg) = switch (p.status) {
                        CardStatus.mastered => (
                          l.grammarMastered,
                          c.correctSurface,
                          c.correctInk,
                        ),
                        CardStatus.due => (
                          l.dictionaryFading,
                          c.rewardSoft,
                          c.rewardDeep,
                        ),
                        _ => (l.grammarLearning, c.brandSoft, c.brandDeep),
                      };
                      return MergeSemantics(
                        child: ListTile(
                          contentPadding: EdgeInsetsDirectional.zero,
                          minTileHeight: m.minTouch + m.space4,
                          onTap: () => audio.play(AudioId.forGerman(w.display)),
                          leading: PapoIcon(PapoIcons.speaker, color: c.brand),
                          title: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: GermanText(
                              w.display,
                              style: text.titleMedium,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(w.ar, style: text.bodyMedium),
                              if (w.plural case final pl?)
                                GermanText(
                                  pl,
                                  style: text.bodySmall?.copyWith(
                                    color: c.inkMuted,
                                  ),
                                ),
                              GermanText(
                                w.example,
                                style: text.bodySmall?.copyWith(
                                  color: c.inkMuted,
                                ),
                              ),
                            ],
                          ),
                          trailing: PapoTag(
                            label: tag,
                            background: bg,
                            foreground: fg,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
