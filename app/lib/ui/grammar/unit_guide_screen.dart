import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/domain/models/audio_id.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/lesson/widgets/teaching_views.dart';

final FutureProviderFamily<ContentPack?, String> _packProvider = FutureProvider
    .autoDispose
    .family<ContentPack?, String>((ref, id) async {
      final result = await ref.watch(lessonRepositoryProvider).packs();
      return switch (result) {
        Ok(:final value) => value.where((p) => p.packId == id).firstOrNull,
        Err() => null,
      };
    });

/// Unit guide (P2 "دليل الوحدة"): the grammar table and the unit's words,
/// each line plays its audio. A quick look before a lesson, no test.
class UnitGuideScreen extends ConsumerWidget {
  const new({required this.packId, super.key});

  final String packId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final m = context.metrics;
    final audio = ref.read(audioServiceProvider);
    final pack = ref.watch(_packProvider(packId));
    return Scaffold(
      appBar: PapoTopBar(
        title: l10n.guideTitle(pack.value?.unit ?? 1),
        onBack: () => context.pop(),
      ),
      body: switch (pack) {
        AsyncValue(:final value?) => ListView(
          padding: EdgeInsetsDirectional.all(m.space4),
          children: [
            Row(
              children: [
                PapoMascot(size: m.nodeSize, mood: PapoMood.wave),
                SizedBox(width: m.space2),
                Expanded(
                  child: Text(
                    l10n.guideIntro,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
            SizedBox(height: m.space4),
            if (value.lessons[value.grammarLessonId]?.items
                    .whereType<RuleTableStep>()
                    .firstOrNull
                case final rule?)
              RuleTableView(step: rule, onPlay: audio.play),
            SizedBox(height: m.space5),
            SectionTitle(l10n.guideWords(value.words.length)),
            SizedBox(height: m.space2),
            for (final w in value.words)
              MergeSemantics(
                child: ListTile(
                  contentPadding: EdgeInsetsDirectional.zero,
                  minTileHeight: m.minTouch + m.space2,
                  onTap: () => audio.play(AudioId.forGerman(w.display)),
                  leading: PapoIcon(
                    PapoIcons.speaker,
                    color: context.colors.brand,
                  ),
                  title: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GermanText(
                      w.display,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  subtitle: Text(w.ar),
                ),
              ),
            SizedBox(height: m.space4),
            PapoButton(label: l10n.guideStart, onPressed: () => context.pop()),
          ],
        ),
        AsyncValue(hasValue: true) ||
        AsyncValue(hasError: true) => StateMessage(
          message: l10n.failureContent,
          actionLabel: l10n.backHome,
          onAction: () => context.pop(),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
