import 'dart:convert';

import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/db/app_database.dart';

/// Why the learner studies German («5 أسئلة بالكتير»).
enum LearnReason { familyVisa, work, study, goetheExam, self }

/// How the learner wants to be addressed («select على النوع»). `other` is
/// neutral.
enum Addressing { female, male, other }

/// Answers from onboarding: 5 questions at most («5 أسئلة بالكتير»).
final class LearnerProfile {
  const new({
    this.goalLevel = 'A1',
    this.reason,
    this.experience = 0,
    this.dailyMinutes = 10,
    this.routineAnchor,
    this.examDate,
    this.addressing = Addressing.other,
    this.firstOpen,
    this.adultConfirmed = false,
  });

  factory fromJson(Map<String, Object?> j) => LearnerProfile(
    goalLevel: j['goalLevel'] as String? ?? 'A1',
    reason: LearnReason.values.asNameMap()[j['reason']],
    experience: j['experience'] as int? ?? 0,
    dailyMinutes: j['dailyMinutes'] as int? ?? 10,
    routineAnchor: j['routineAnchor'] as String?,
    examDate: DateTime.tryParse(j['examDate'] as String? ?? ''),
    addressing:
        Addressing.values.asNameMap()[j['addressing']] ?? Addressing.other,
    firstOpen: DateTime.tryParse(j['firstOpen'] as String? ?? ''),
    adultConfirmed: j['adultConfirmed'] as bool? ?? false,
  );

  /// Self-declared 18+, asked only before free-text chat or Papo AI
  /// («أمان الرسايل», «أمان Papo AI لكل الأعمار»).
  final bool adultConfirmed;

  final String goalLevel;
  final LearnReason? reason;

  /// 0 = never, 1 = a few words, 2 = studied before.
  final int experience;

  /// «5 أسئلة بالكتير» default 10 minutes.
  final int dailyMinutes;

  /// «خطة لما أعمل»: "لما أعمل [حاجة يومية]، هعمل درس".
  final String? routineAnchor;
  final DateTime? examDate;
  final Addressing addressing;

  /// First app open, for the first-two-weeks feature schedule («المميزات
  /// بالتدريج»).
  final DateTime? firstOpen;

  LearnerProfile copyWith({
    String? goalLevel,
    LearnReason? reason,
    int? experience,
    int? dailyMinutes,
    String? routineAnchor,
    DateTime? examDate,
    bool clearExamDate = false,
    Addressing? addressing,
    DateTime? firstOpen,
    bool? adultConfirmed,
  }) => LearnerProfile(
    adultConfirmed: adultConfirmed ?? this.adultConfirmed,
    goalLevel: goalLevel ?? this.goalLevel,
    reason: reason ?? this.reason,
    experience: experience ?? this.experience,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    routineAnchor: routineAnchor ?? this.routineAnchor,
    examDate: clearExamDate ? null : (examDate ?? this.examDate),
    addressing: addressing ?? this.addressing,
    firstOpen: firstOpen ?? this.firstOpen,
  );

  Map<String, Object?> toJson() => {
    'goalLevel': goalLevel,
    'reason': reason?.name,
    'experience': experience,
    'dailyMinutes': dailyMinutes,
    'routineAnchor': routineAnchor,
    'examDate': examDate?.toIso8601String(),
    'addressing': addressing.name,
    'firstOpen': firstOpen?.toIso8601String(),
    'adultConfirmed': adultConfirmed,
  };
}

/// One notification kind the learner can switch on or off («تحكم في كل إشعار»).
enum NotificationKind { dailyReminder, wordOfDay, liveClass, friends, weekly }

/// App settings. Everything has a calm default.
final class AppSettings {
  const new({
    this.soundOn = true,
    this.hapticsOn = true,
    this.fewerCelebrations = false,
    this.extraSpacing = false,
    this.darkMode = false,
    this.reminderMinutes,
    this.streakGoalDays,
    this.notifications = const {
      NotificationKind.dailyReminder: true,
      NotificationKind.wordOfDay: false,
      NotificationKind.liveClass: true,
      NotificationKind.friends: false,
      NotificationKind.weekly: true,
    },
    this.dailyLimitMinutes,
    this.leagueOn = false,
    this.onboardingDone = false,
    this.streakPaused = false,
    this.vacationMode = false,
    this.weekendProtection = true,
    this.mutedUntil,
  });

  factory fromJson(Map<String, Object?> j) {
    const d = AppSettings();
    final n = (j['notifications'] as Map?)?.cast<String, Object?>() ?? {};
    return AppSettings(
      soundOn: j['soundOn'] as bool? ?? d.soundOn,
      hapticsOn: j['hapticsOn'] as bool? ?? d.hapticsOn,
      fewerCelebrations: j['fewerCelebrations'] as bool? ?? false,
      extraSpacing: j['extraSpacing'] as bool? ?? false,
      darkMode: j['darkMode'] as bool? ?? false,
      reminderMinutes: j['reminderMinutes'] as int?,
      streakGoalDays: j['streakGoalDays'] as int?,
      notifications: {
        for (final k in NotificationKind.values)
          k: n[k.name] as bool? ?? d.notifications[k]!,
      },
      dailyLimitMinutes: j['dailyLimitMinutes'] as int?,
      leagueOn: j['leagueOn'] as bool? ?? false,
      onboardingDone: j['onboardingDone'] as bool? ?? false,
      streakPaused: j['streakPaused'] as bool? ?? false,
      vacationMode: j['vacationMode'] as bool? ?? false,
      weekendProtection: j['weekendProtection'] as bool? ?? true,
      mutedUntil: DateTime.tryParse(j['mutedUntil'] as String? ?? ''),
    );
  }

  /// «تحكم في كل إشعار»: "اكتم أسبوع" in one tap.
  final DateTime? mutedUntil;

  final bool soundOn;

  /// «3 أنماط اهتزاز»: own switch, apart from sound.
  final bool hapticsOn;

  /// «احتفال قصير»: "احتفالات قليلة".
  final bool fewerCelebrations;

  /// «اختيار التباعد»: more letter, word and line spacing instead of a dyslexia
  /// font.
  final bool extraSpacing;

  /// «الوضع الفاتح والإتاحة»: light by default, dark is a full option.
  final bool darkMode;

  /// Minutes after midnight for the one daily reminder; `null` = not chosen,
  /// so the system permission is never asked («الصلاحية في وقتها»).
  final int? reminderMinutes;

  /// The streak goal the learner promised in «رحلة الالتزام» (7, 14, 30 or
  /// 50 days); `null` = none chosen.
  final int? streakGoalDays;
  final Map<NotificationKind, bool> notifications;

  /// «حدود المتعلم لنفسه»: a limit the learner sets for themself.
  final int? dailyLimitMinutes;

  /// «الدوري اختياري»، «دوري آمن»: the league is opt-in and can be switched off
  /// in one tap.
  final bool leagueOn;
  final bool onboardingDone;

  /// «سلسلة بتسامح»، «حماية السلسلة»: streak controls, all free.
  final bool streakPaused;
  final bool vacationMode;
  final bool weekendProtection;

  AppSettings copyWith({
    bool? soundOn,
    bool? hapticsOn,
    bool? fewerCelebrations,
    bool? extraSpacing,
    bool? darkMode,
    int? reminderMinutes,
    int? streakGoalDays,
    bool clearReminder = false,
    Map<NotificationKind, bool>? notifications,
    int? dailyLimitMinutes,
    bool clearLimit = false,
    bool? leagueOn,
    bool? onboardingDone,
    bool? streakPaused,
    bool? vacationMode,
    bool? weekendProtection,
    DateTime? mutedUntil,
  }) => AppSettings(
    mutedUntil: mutedUntil ?? this.mutedUntil,
    soundOn: soundOn ?? this.soundOn,
    hapticsOn: hapticsOn ?? this.hapticsOn,
    fewerCelebrations: fewerCelebrations ?? this.fewerCelebrations,
    extraSpacing: extraSpacing ?? this.extraSpacing,
    darkMode: darkMode ?? this.darkMode,
    reminderMinutes: clearReminder
        ? null
        : (reminderMinutes ?? this.reminderMinutes),
    streakGoalDays: streakGoalDays ?? this.streakGoalDays,
    notifications: notifications ?? this.notifications,
    dailyLimitMinutes: clearLimit
        ? null
        : (dailyLimitMinutes ?? this.dailyLimitMinutes),
    leagueOn: leagueOn ?? this.leagueOn,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    streakPaused: streakPaused ?? this.streakPaused,
    vacationMode: vacationMode ?? this.vacationMode,
    weekendProtection: weekendProtection ?? this.weekendProtection,
  );

  Map<String, Object?> toJson() => {
    'soundOn': soundOn,
    'hapticsOn': hapticsOn,
    'fewerCelebrations': fewerCelebrations,
    'extraSpacing': extraSpacing,
    'darkMode': darkMode,
    'reminderMinutes': reminderMinutes,
    'streakGoalDays': streakGoalDays,
    'notifications': {
      for (final e in notifications.entries) e.key.name: e.value,
    },
    'dailyLimitMinutes': dailyLimitMinutes,
    'leagueOn': leagueOn,
    'onboardingDone': onboardingDone,
    'streakPaused': streakPaused,
    'vacationMode': vacationMode,
    'weekendProtection': weekendProtection,
    'mutedUntil': mutedUntil?.toIso8601String(),
  };
}

abstract interface class SettingsRepository {
  Future<Result<AppSettings>> settings();
  Future<Result<void>> saveSettings(AppSettings settings);
  Future<Result<LearnerProfile>> profile();
  Future<Result<void>> saveProfile(LearnerProfile profile);
}

class LocalSettingsRepository implements SettingsRepository {
  new({required this._db, required this._logger});

  final AppDatabase _db;
  final AppLogger _logger;

  static const String _settingsKey = 'settings.v1';
  static const String _profileKey = 'profile.v1';

  AppFailure _storage(Object e) {
    _logger.error('settings', {'failure': '${e.runtimeType}'});
    return const StorageFailure();
  }

  Future<Map<String, Object?>> _read(String key) async {
    final row = await (_db.select(
      _db.keyValues,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return const {};
    return (jsonDecode(row.value) as Map).cast<String, Object?>();
  }

  Future<void> _write(String key, Map<String, Object?> value) => _db
      .into(_db.keyValues)
      .insertOnConflictUpdate(
        KeyValuesCompanion.insert(key: key, value: jsonEncode(value)),
      );

  @override
  Future<Result<AppSettings>> settings() => Result.guard(
    () async => AppSettings.fromJson(await _read(_settingsKey)),
    onError: _storage,
  );

  @override
  Future<Result<void>> saveSettings(AppSettings settings) => Result.guard(
    () => _write(_settingsKey, settings.toJson()),
    onError: _storage,
  );

  @override
  Future<Result<LearnerProfile>> profile() => Result.guard(
    () async => LearnerProfile.fromJson(await _read(_profileKey)),
    onError: _storage,
  );

  @override
  Future<Result<void>> saveProfile(LearnerProfile profile) => Result.guard(
    () => _write(_profileKey, profile.toJson()),
    onError: _storage,
  );
}
