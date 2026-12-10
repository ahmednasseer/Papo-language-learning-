import 'package:flutter/material.dart';
import 'package:papo/ui/lesson_end/lesson_end_view_model.dart';
import 'package:papo/ui/lesson_end/widgets/end_step_pages.dart';

/// One screen of the lesson-end series.
final class EndStep {
  const new({required this.id, required this.build, this.onBrand = false});

  /// Stable name, for keys and tests (`done`, `title`, `numbers`...).
  final String id;
  final WidgetBuilder build;

  /// Drawn on the brand colour, with light ink (the first screen).
  final bool onBrand;
}

/// The series in order («سلسلة احتفال نهاية الدرس»):
/// 1 خلصت · 2 لقبك · 3 أرقامك · 4 بقيت تقدر · 5 السلسلة, then the summary,
/// which carries step 6 (the league place and «الجاي؟»).
///
/// A step is listed only when it has something true to say. To add one (for
/// example a chest or a flame), add one entry here at its place; the series
/// frame, dots and tests follow the list. Six screens at most, summary
/// included.
List<EndStep> endStepsFor(LessonEndUiState s) {
  final r = s.result;
  final lesson = s.lesson;
  final title = s.title;
  return [
    EndStep(
      id: 'done',
      onBrand: true,
      build: (_) => EndDonePage(state: s),
    ),
    if (title != null)
      EndStep(
        id: 'title',
        build: (_) => EndTitlePage(title: title),
      ),
    EndStep(
      id: 'numbers',
      build: (_) => EndNumbersPage(result: r),
    ),
    if (lesson != null)
      EndStep(
        id: 'canNow',
        build: (_) => EndCanNowPage(state: s),
      ),
    // Once a day, with the first lesson («السلسلة بدرس واحد»).
    if (r.firstToday && r.streakDays > 0)
      EndStep(
        id: 'streak',
        build: (_) => EndStreakPage(result: r),
      ),
  ];
}
