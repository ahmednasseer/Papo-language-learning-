import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/repositories/assessment_repository.dart';
import 'package:papo/domain/engine/exam_scoring.dart';
import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/models/assessment.dart';

final class MockState {
  const new({
    required this.exam,
    this.started = false,
    this.part = 0,
    this.choices = const {},
    this.plays = const {},
    this.fields = const {},
    this.ticks = const {},
    this.secondsLeft = 0,
    this.result,
  });

  final MockExam exam;
  final bool started;
  final int part;
  final Map<String, int> choices;
  final Map<String, int> plays;
  final Map<String, Map<int, String>> fields;
  final Map<String, Set<int>> ticks;
  final int secondsLeft;
  final MockResult? result;

  MockState copyWith({
    bool? started,
    int? part,
    Map<String, int>? choices,
    Map<String, int>? plays,
    Map<String, Map<int, String>>? fields,
    Map<String, Set<int>>? ticks,
    int? secondsLeft,
    MockResult? result,
  }) => MockState(
    exam: exam,
    started: started ?? this.started,
    part: part ?? this.part,
    choices: choices ?? this.choices,
    plays: plays ?? this.plays,
    fields: fields ?? this.fields,
    ticks: ticks ?? this.ticks,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    result: result ?? this.result,
  );
}

/// A full timed practice exam in Modellsatz shape («امتحان تجريبي كامل»). Each
/// listening
/// clip plays as many times as the real exam allows. Scored against the
/// level's real pass rule, shown as «تقدير تدريبي» («مؤشر الجاهزية», «تقدير
/// تدريبي»).
class MockExamViewModel extends AsyncNotifier<MockState> {
  Timer? _timer;

  @override
  Future<MockState> build() async {
    ref.onDispose(() => _timer?.cancel());
    final content = await ref.watch(assessmentContentProvider.future);
    return MockState(exam: content.mock);
  }

  MockState get _s => state.requireValue;
  void _emit(MockState s) => state = AsyncData(s);

  void start() {
    _emit(
      _s.copyWith(
        started: true,
        part: 0,
        secondsLeft: _s.exam.parts.first.minutes * 60,
      ),
    );
    _tick();
  }

  void _tick() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final s = state.value;
      if (s == null || s.result != null) return;
      if (s.secondsLeft <= 1) {
        nextPart();
      } else {
        _emit(s.copyWith(secondsLeft: s.secondsLeft - 1));
      }
    });
  }

  Future<void> play(ListenChoiceItem item) async {
    final used = _s.plays[item.id] ?? 0;
    if (used >= item.plays) return;
    _emit(_s.copyWith(plays: {..._s.plays, item.id: used + 1}));
    await ref.read(audioServiceProvider).play(item.audioId);
  }

  void choose(String itemId, int index) =>
      _emit(_s.copyWith(choices: {..._s.choices, itemId: index}));

  void type(String itemId, int field, String value) => _emit(
    _s.copyWith(
      fields: {
        ..._s.fields,
        itemId: {...?_s.fields[itemId], field: value},
      },
    ),
  );

  void tick(String itemId, int index) {
    final set = {...?_s.ticks[itemId]};
    set.contains(index) ? set.remove(index) : set.add(index);
    _emit(_s.copyWith(ticks: {..._s.ticks, itemId: set}));
  }

  void nextPart() {
    final s = _s;
    if (s.part + 1 < s.exam.parts.length) {
      _emit(
        s.copyWith(
          part: s.part + 1,
          secondsLeft: s.exam.parts[s.part + 1].minutes * 60,
        ),
      );
    } else {
      unawaited(_finish());
    }
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final s = _s;
    final scores = [
      for (final p in s.exam.parts)
        () {
          var points = 0;
          var max = 0;
          for (final item in p.items) {
            switch (item) {
              case ListenChoiceItem(:final id, :final correct) ||
                  ReadChoiceItem(:final id, :final correct):
                max++;
                if (s.choices[id] == correct) points++;
              case final FormItem f:
                max += f.fields.length;
                points += MockScoring.formPoints(
                  f,
                  s.fields[f.id] ?? const {},
                  Grader.normalizeGerman,
                );
              case final SpeakChecklistItem sp:
                max += sp.checklist.length;
                points += (s.ticks[sp.id] ?? const {}).length;
            }
          }
          return PartScore(skill: p.skill, points: points, max: max);
        }(),
    ];
    final result = MockResult(
      parts: scores,
      passPercent: s.exam.passPercent,
      exam: s.exam.exam,
    );
    _emit(s.copyWith(result: result));
    await ref
        .read(assessmentRepositoryProvider)
        .save(
          AssessmentResult(
            kind: AssessmentKind.mockExam,
            level: s.exam.exam,
            takenAt: ref.read(clockProvider).now(),
            skills: [
              for (final p in scores)
                SkillRange(
                  skill: Skill.values.byName(p.skill.name),
                  low: p.percent >= s.exam.passPercent
                      ? s.exam.exam
                      : 'Pre-${s.exam.exam}',
                  high: s.exam.exam,
                  percent: p.percent,
                ),
            ],
          ),
        );
  }
}

final AsyncNotifierProvider<MockExamViewModel, MockState>
mockExamViewModelProvider =
    AsyncNotifierProvider.autoDispose<MockExamViewModel, MockState>(
      MockExamViewModel.new,
    );
