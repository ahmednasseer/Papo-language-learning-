import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/recordings_repository.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/state_message.dart';

final FutureProvider<Result<List<SavedRecording>>> _recordingsProvider =
    FutureProvider.autoDispose<Result<List<SavedRecording>>>(
      (ref) => ref.watch(recordingsRepositoryProvider).all(),
    );

/// "اسمع نفسك في أول شهر" («Papo بيحفظ كلماتك وصوتك»): the learner's own
/// recordings, kept on
/// the device, playable, exportable and deletable («الصوت من غير بصمة»).
class RecordingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(_recordingsProvider);
    return Scaffold(
      appBar: PapoTopBar(
        title: l.accountRecordings,
        onBack: () => context.pop(),
        actions: [
          if (state.value case Ok(value: final list) when list.isNotEmpty)
            IconButton(
              tooltip: l.accountExport,
              onPressed: () => ref.read(exportServiceProvider).shareFiles([
                for (final r in list) r.path,
              ]),
              icon: const PapoIcon(PapoIcons.export),
            ),
        ],
      ),
      body: switch (state) {
        AsyncValue(value: Err(:final failure)) => StateMessage(
          message: failureMessage(l, failure),
          actionLabel: l.retry,
          onAction: () => ref.invalidate(_recordingsProvider),
        ),
        AsyncValue(value: Ok(value: final list)) when list.isEmpty =>
          StateMessage(
            message: l.recordingsEmpty,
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
                  l.recordingsPrivacy,
                  style: text.bodySmall?.copyWith(color: c.inkMuted),
                ),
              );
            }
            final r = list[i - 1];
            return MergeSemantics(
              child: ListTile(
                contentPadding: EdgeInsetsDirectional.zero,
                minTileHeight: m.minTouch + m.space2,
                onTap: () => ref.read(audioServiceProvider).playFile(r.path),
                leading: PapoIcon(PapoIcons.play, color: c.brand),
                title: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GermanText(r.sentence, style: text.bodyLarge),
                ),
                subtitle: Text(
                  [
                    r.createdAt.day,
                    DateFormat.MMMM('ar').format(r.createdAt),
                  ].join(' '),
                ),
                trailing: IconButton(
                  tooltip: l.recordingsDelete,
                  icon: PapoIcon(PapoIcons.trash, color: c.inkMuted),
                  onPressed: () async {
                    await ref.read(recordingsRepositoryProvider).delete(r.id);
                    ref.invalidate(_recordingsProvider);
                  },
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
