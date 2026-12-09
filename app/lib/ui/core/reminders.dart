import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/settings_repository.dart';
import 'package:papo/data/services/notification_service.dart';
import 'package:papo/domain/engine/reminder_planner.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/settings_controller.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => DeviceNotificationService(logger: ref.read(loggerProvider)),
);

/// Turns the planner's slots into real Arabic texts and schedules them.
/// Called after the learner changes the reminder, and after each lesson.
class ReminderScheduler {
  new(this._ref);

  final Ref _ref;

  Future<void> reschedule(AppLocalizations l) async {
    final settings = await _ref.read(settingsControllerProvider.future);
    final service = _ref.read(notificationServiceProvider);
    final minutes = settings.reminderMinutes;
    if (minutes == null ||
        settings.streakPaused ||
        !(settings.notifications[NotificationKind.dailyReminder] ?? false)) {
      await service.cancelAll();
      return;
    }
    final profile = await _ref.read(profileControllerProvider.future);
    final progress = await _ref.read(progressRepositoryProvider).snapshot();
    final packs = await _ref.read(lessonRepositoryProvider).packs();
    final due = await _ref.read(learnerRepositoryProvider).dueCount();
    final now = _ref.read(clockProvider).now();
    final words = switch (packs) {
      Ok(:final value) => [for (final p in value) ...p.words],
      Err() => const <VocabWord>[],
    };
    final done = switch (progress) {
      Ok(:final value) => value.completedLessonIds,
      Err() => const <String>{},
    };
    final nextLesson = switch (packs) {
      Ok(:final value) => [
        for (final p in value)
          for (final id in p.path)
            if (!done.contains(id) && p.lessons[id] != null)
              p.lessons[id]!.titleAr,
      ].firstOrNull,
      Err() => null,
    };
    final plan = const ReminderPlanner().plan(
      now: now,
      minutesAfterMidnight: minutes,
      firstOpen: profile.firstOpen ?? now,
      lastActive: switch (progress) {
        Ok(:final value) when value.todayLessonIds.isNotEmpty => now,
        _ => null,
      },
      ignoredInARow: 0,
      dueWords: switch (due) {
        Ok(:final value) => value,
        Err() => 0,
      },
      examDate: profile.examDate,
      mutedUntil: settings.mutedUntil,
    );
    final notices = <LocalNotice>[
      for (final (i, r) in plan.indexed)
        _notice(l, r, i, words, nextLesson, switch (due) {
          Ok(:final value) => value,
          Err() => 0,
        }),
    ];
    await service.replaceAll(notices);
  }

  LocalNotice _notice(
    AppLocalizations l,
    PlannedReminder r,
    int i,
    List<VocabWord> words,
    String? nextLesson,
    int due,
  ) {
    final word = words.isEmpty ? null : words[(r.at.day + i) % words.length];
    final body = switch (r.kind) {
      ReminderKind.wordOfDay when word != null => l.ntfWordOfDay(
        word.display,
        word.ar,
      ),
      ReminderKind.phraseOfDay => l.ntfPhrase('${r.variant}'),
      ReminderKind.dueWords => l.ntfDueWords(due),
      ReminderKind.todaysLesson when nextLesson != null => l.ntfTodaysLesson(
        nextLesson,
      ),
      ReminderKind.newSituation when nextLesson != null => l.ntfNewSituation(
        nextLesson,
      ),
      ReminderKind.comeBackWarm => l.ntfComeBack('${r.variant}'),
      ReminderKind.examSoon => l.ntfExamSoon('${r.variant}'),
      _ => l.ntfPhrase('${r.variant}'),
    };
    return LocalNotice(id: 1000 + i, at: r.at, title: l.appTitle, body: body);
  }
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  ReminderScheduler.new,
);
