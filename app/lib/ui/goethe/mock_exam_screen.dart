import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/domain/engine/exam_scoring.dart';
import 'package:papo/domain/models/assessment.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/goethe/mock_exam_view_model.dart';

/// Practice exam screen (P8 "Modellsatz").
class MockExamScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final vm = ref.read(mockExamViewModelProvider.notifier);
    final state = ref.watch(mockExamViewModelProvider).value;
    if (state == null) return const Scaffold(body: SizedBox.shrink());
    final exam = state.exam;
    return Scaffold(
      appBar: PapoTopBar(title: exam.titleDe, onBack: () => context.pop()),
      body: SafeArea(
        child: state.result != null
            ? _Result(result: state.result!)
            : !state.started
            ? ListView(
                padding: EdgeInsetsDirectional.all(m.space4),
                children: [
                  Text(l.mockIntro, style: text.bodyLarge),
                  SizedBox(height: m.space3),
                  // «لغة الامتحان»: the exam's own words first.
                  SectionTitle(l.mockExamWords),
                  for (final w in exam.examWords)
                    ListTile(
                      contentPadding: EdgeInsetsDirectional.zero,
                      title: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: GermanText(w.de),
                      ),
                      subtitle: Text(w.ar),
                    ),
                  SizedBox(height: m.space3),
                  Text(
                    l.mockMinutes(exam.parts.fold(0, (s, p) => s + p.minutes)),
                    style: text.titleMedium,
                  ),
                  SizedBox(height: m.space4),
                  PapoButton(label: l.mockStart, onPressed: vm.start),
                  SizedBox(height: m.space2),
                  Text(l.goetheDisclaimer, style: text.bodySmall),
                ],
              )
            : _Part(state: state),
      ),
    );
  }
}

class _Part extends ConsumerWidget {
  const new({required this.state});

  final MockState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final vm = ref.read(mockExamViewModelProvider.notifier);
    final part = state.exam.parts[state.part];
    final mins = state.secondsLeft ~/ 60;
    final secs = (state.secondsLeft % 60).toString().padLeft(2, '0');
    final skill = part.skill.de;
    return Column(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.all(m.space3),
          child: Row(
            children: [
              GermanText('$skill · Teil ${part.teil}', style: text.titleMedium),
              const Spacer(),
              // The exam's own timer, like the real one — not a pressure trick.
              Semantics(
                label: l.mockTimeLeft(mins),
                child: Text('$mins:$secs', style: text.titleMedium),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsetsDirectional.all(m.space4),
            children: [
              Text(part.instructionsAr, style: text.bodyLarge),
              SizedBox(height: m.space3),
              for (final item in part.items) ...[
                switch (item) {
                  final ListenChoiceItem i => _Choice(
                    header: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PapoButton(
                          label: l.mockPlaysLeft(
                            i.plays - (state.plays[i.id] ?? 0),
                          ),
                          tone: PapoButtonTone.quiet,
                          onPressed: (state.plays[i.id] ?? 0) >= i.plays
                              ? null
                              : () => vm.play(i),
                        ),
                        SizedBox(height: m.space2),
                        GermanText(i.questionDe, style: text.titleMedium),
                      ],
                    ),
                    options: i.options,
                    selected: state.choices[i.id],
                    onSelect: (x) => vm.choose(i.id, x),
                  ),
                  final ReadChoiceItem i => _Choice(
                    header: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PapoCard(
                          child: GermanText(i.textDe, style: text.bodyLarge),
                        ),
                        SizedBox(height: m.space2),
                        GermanText(i.questionDe, style: text.titleMedium),
                      ],
                    ),
                    options: i.options,
                    selected: state.choices[i.id],
                    onSelect: (x) => vm.choose(i.id, x),
                  ),
                  final FormItem i => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PapoCard(
                        child: GermanText(i.textDe, style: text.bodyLarge),
                      ),
                      for (final (fi, f) in i.fields.indexed)
                        Padding(
                          padding: EdgeInsetsDirectional.only(top: m.space2),
                          child: TextField(
                            textDirection: TextDirection.ltr,
                            autocorrect: false,
                            onChanged: (v) => vm.type(i.id, fi, v),
                            decoration: InputDecoration(labelText: f.labelDe),
                          ),
                        ),
                    ],
                  ),
                  final SpeakChecklistItem i => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GermanText(i.promptDe, style: text.titleLarge),
                      Text(
                        l.mockSpeakTick,
                        style: text.bodyMedium?.copyWith(color: c.inkMuted),
                      ),
                      for (final (ci, label) in i.checklist.indexed)
                        CheckboxListTile(
                          contentPadding: EdgeInsetsDirectional.zero,
                          value: state.ticks[i.id]?.contains(ci) ?? false,
                          onChanged: (_) => vm.tick(i.id, ci),
                          title: GermanText(label),
                        ),
                    ],
                  ),
                },
                SizedBox(height: m.space4),
              ],
            ],
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.all(m.space4),
          child: PapoButton(
            label: state.part + 1 < state.exam.parts.length
                ? l.mockNextPart
                : l.mockFinish,
            onPressed: vm.nextPart,
          ),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const new({
    required this.header,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final Widget header;
  final List<String> options;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        SizedBox(height: m.space2),
        for (final (i, o) in options.indexed)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: m.space2),
            child: PapoChoiceTile(
              label: o,
              selected: selected == i,
              onTap: () => onSelect(i),
            ),
          ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const new({required this.result});

  final MockResult result;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final weak = result.weakest;
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        Text(l.mockResultTitle(result.totalPercent), style: text.headlineSmall),
        Text(
          result.passes ? l.mockAbovePass : l.mockBelowPass,
          style: text.bodyLarge,
        ),
        SizedBox(height: m.space3),
        for (final p in result.parts)
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            title: GermanText(p.skill.de),
            trailing: Text(
              '${p.percent}%',
              style: text.titleMedium?.copyWith(
                color: p.percent >= result.passPercent
                    ? c.correctInk
                    : c.rewardDeep,
              ),
            ),
          ),
        SizedBox(height: m.space2),
        PapoCard(
          color: c.rewardSoft,
          borderColor: c.rewardSoft,
          child: Text(l.mockWeakest(weak.skill.de), style: text.bodyMedium),
        ),
        SizedBox(height: m.space2),
        Text(
          l.goetheDisclaimer,
          style: text.bodySmall?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space3),
        PapoButton(label: l.guideStart, onPressed: () => context.go('/learn')),
      ],
    );
  }
}
