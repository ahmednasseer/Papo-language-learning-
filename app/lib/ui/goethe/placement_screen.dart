import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/repositories/assessment_repository.dart';
import 'package:papo/domain/engine/exam_scoring.dart';
import 'package:papo/domain/models/exercise.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/state_message.dart';
import 'package:papo/ui/lesson/widgets/choice_view.dart';

/// «اعرف مستواك» (P8): 2 minutes, 6 questions, easy to hard. "مش عارف"
/// is always there with no penalty («اعرف مستواك مش اختبار»). The word "اختبار"
/// never
/// appears.
class PlacementScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends ConsumerState<PlacementScreen> {
  bool _started = false;
  int _index = 0;
  int? _selected;
  final Map<String, int> _answers = {};
  String? _level;

  Future<void> _finish() async {
    final content = await ref.read(assessmentContentProvider.future);
    final level = Placement.level(content.placement, _answers);
    final right = Placement.correct(content.placement, _answers);
    final percent = (right * 100 / content.placement.length).round();
    final low = level == 'Pre-A1' ? 'Pre-A1' : level;
    final high = switch (level) {
      'Pre-A1' => 'A1',
      'A1' => 'A2',
      'A2' => 'B1',
      _ => 'B2',
    };
    // Placement reads grammar and meaning: it estimates Lesen and Hören
    // only. Writing and speaking stay "not measured yet" («تقدير CEFR بمدى»,
    // «المستوى من المحطات»).
    await ref
        .read(assessmentRepositoryProvider)
        .save(
          AssessmentResult(
            kind: AssessmentKind.placement,
            level: level,
            takenAt: DateTime.now(),
            skills: [
              SkillRange(
                skill: Skill.lesen,
                low: low,
                high: high,
                percent: percent,
              ),
              SkillRange(
                skill: Skill.hoeren,
                low: low,
                high: high,
                percent: percent,
              ),
            ],
          ),
        );
    await ref
        .read(profileControllerProvider.notifier)
        .change((p) => p.copyWith(experience: level == 'Pre-A1' ? 0 : 2));
    setState(() => _level = level);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final content = ref.watch(assessmentContentProvider);
    return Scaffold(
      appBar: PapoTopBar(title: l.placementTitle, onBack: () => context.pop()),
      body: switch (content) {
        AsyncValue(:final value?) => Padding(
          padding: EdgeInsetsDirectional.all(m.space4),
          child: _level != null
              ? _result(
                  l,
                  _level!,
                  Placement.correct(value.placement, _answers),
                  value.placement.length,
                )
              : !_started
              ? ListView(
                  children: [
                    Text(l.placementIntroTitle, style: text.headlineSmall),
                    SizedBox(height: m.space2),
                    Text(l.placementIntroBody, style: text.bodyLarge),
                    SizedBox(height: m.space5),
                    PapoButton(
                      label: l.onbPlacement,
                      onPressed: () => setState(() => _started = true),
                    ),
                    SizedBox(height: m.space2),
                    PapoButton(
                      label: l.placementFromStart,
                      tone: PapoButtonTone.quiet,
                      onPressed: () => context.go('/learn'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    LinearProgressIndicator(
                      value: _index / value.placement.length,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsetsDirectional.symmetric(
                          vertical: m.space4,
                        ),
                        child: Builder(
                          builder: (context) {
                            final item = value.placement[_index];
                            return ChoiceView(
                              exercise: ChoiceExercise(
                                id: item.id,
                                questionAr: item.questionAr,
                                questionDe: item.questionDe,
                                options: item.options,
                                correctIndex: item.correct,
                                optionsAreGerman: item.optionsDe,
                                feedback: const ExerciseFeedback(
                                  hint: '',
                                  answer: '',
                                  reason: '',
                                  nextTime: '',
                                ),
                              ),
                              selected: _selected,
                              onSelect: (i) => setState(() => _selected = i),
                            );
                          },
                        ),
                      ),
                    ),
                    PapoButton(
                      label: l.placementNext,
                      onPressed: _selected == null
                          ? null
                          : () => _answer(
                              value.placement.length,
                              value.placement[_index].id,
                              _selected!,
                            ),
                    ),
                    TextButton(
                      onPressed: () => _answer(
                        value.placement.length,
                        value.placement[_index].id,
                        -1,
                      ),
                      child: Text(l.placementDontKnow),
                    ),
                  ],
                ),
        ),
        AsyncValue(hasError: true) => StateMessage(
          message: l.failureContentCorrupt,
          actionLabel: l.backHome,
          onAction: () => context.pop(),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }

  void _answer(int total, String id, int choice) {
    _answers[id] = choice;
    if (_index + 1 >= total) {
      unawaited(_finish());
      return;
    }
    setState(() {
      _index++;
      _selected = null;
    });
  }

  Widget _result(AppLocalizations l, String level, int right, int total) {
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return ListView(
      children: [
        Text(l.placementResult(level), style: text.headlineSmall),
        Text(l.placementRight(right, total), style: text.bodyLarge),
        SizedBox(height: m.space2),
        Text(
          l.placementPracticeNote,
          style: text.bodySmall?.copyWith(color: context.colors.inkMuted),
        ),
        SizedBox(height: m.space4),
        PapoButton(
          label: l.practiceNextLesson,
          onPressed: () => context.go('/learn'),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GermanText(level == 'Pre-A1' ? "Los geht's!" : 'Super!'),
        ),
      ],
    );
  }
}
