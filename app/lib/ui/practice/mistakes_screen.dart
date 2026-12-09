import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/state_message.dart';

final FutureProvider<Result<List<MistakeEntry>>> _mistakesProvider =
    FutureProvider.autoDispose<Result<List<MistakeEntry>>>(
      (ref) => ref.watch(learnerRepositoryProvider).openMistakes(),
    );

/// «أخطائي»: answers the learner got wrong, with the right answer and why
/// («تلميح قبل الإجابة»). It is about the work, never the person («التعليق على
/// الشغل مش الشخص»).
class MistakesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(_mistakesProvider);
    return Scaffold(
      appBar: PapoTopBar(
        title: l.practiceMistakes,
        onBack: () => context.pop(),
      ),
      body: switch (state) {
        AsyncValue(value: Err(:final failure)) => StateMessage(
          message: failureMessage(l, failure),
          actionLabel: l.retry,
          onAction: () => ref.invalidate(_mistakesProvider),
        ),
        AsyncValue(value: Ok(value: final list)) when list.isEmpty =>
          StateMessage(
            message: l.mistakesEmpty,
            actionLabel: l.practiceNextLesson,
            onAction: () => context.go('/learn'),
          ),
        AsyncValue(value: Ok(value: final list)) => ListView.builder(
          padding: EdgeInsetsDirectional.all(m.space4),
          itemCount: list.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: EdgeInsetsDirectional.only(bottom: m.space3),
                child: Text(
                  l.mistakesIntro,
                  style: text.bodyMedium?.copyWith(color: c.inkMuted),
                ),
              );
            }
            final e = list[i - 1];
            return Padding(
              padding: EdgeInsetsDirectional.only(bottom: m.space3),
              child: PapoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.mistakesYouWrote(
                        e.answer.isEmpty ? '—' : '\u2068${e.answer}\u2069',
                      ),
                      style: text.bodyMedium?.copyWith(color: c.inkMuted),
                    ),
                    SizedBox(height: m.space1),
                    Text(
                      l.mistakesRight('\u2068${e.correctAnswer}\u2069'),
                      style: text.titleMedium?.copyWith(color: c.correctInk),
                    ),
                    if (e.reason.isNotEmpty)
                      Text('\u2068${e.reason}\u2069', style: text.bodyMedium),
                    SizedBox(height: m.space2),
                    Wrap(
                      spacing: m.space2,
                      children: [
                        TextButton(
                          onPressed: () =>
                              context.push('/lesson/${e.lessonId}'),
                          child: Text(l.mistakesRedoLesson),
                        ),
                        TextButton(
                          onPressed: () async {
                            await ref
                                .read(learnerRepositoryProvider)
                                .resolveMistake(e.id);
                            ref.invalidate(_mistakesProvider);
                          },
                          child: Text(l.mistakesGotIt),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
