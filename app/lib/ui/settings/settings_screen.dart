import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/settings_repository.dart';
import 'package:papo/domain/engine/study_plan.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/admin/admin_view_model.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/reminders.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/onboarding/sign_in_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

/// Settings (P4). Every limit is the learner's own («حدود المتعلم لنفسه»);
/// every kind of
/// notification has its own switch and a one-tap week of quiet («تحكم في كل
/// إشعار»).
class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  static final Uri deleteAccountPage = Uri.parse(
    'https://papo.app/delete-account',
  );
  static final Uri privacyPage = Uri.parse('https://papo.app/privacy');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final s =
        ref.watch(settingsControllerProvider).value ?? const AppSettings();
    final profile =
        ref.watch(profileControllerProvider).value ?? const LearnerProfile();
    final ctrl = ref.read(settingsControllerProvider.notifier);
    final auth = ref.watch(authServiceProvider);
    final user = auth.currentUser;

    Future<void> save(
      AppSettings Function(AppSettings) edit, {
      bool reschedule = false,
    }) async {
      final ok = await ctrl.change(edit);
      if (!context.mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.failureStorage)));
        return;
      }
      if (reschedule) await ref.read(reminderSchedulerProvider).reschedule(l);
    }

    final kinds = [
      (NotificationKind.dailyReminder, l.ntfKindDaily),
      (NotificationKind.wordOfDay, l.ntfKindWord),
      (NotificationKind.liveClass, l.ntfKindLive),
      (NotificationKind.friends, l.ntfKindFriends),
      (NotificationKind.weekly, l.ntfKindWeekly),
    ];

    return Scaffold(
      appBar: PapoTopBar(title: l.settingsTitle, onBack: () => context.pop()),
      body: ListView(
        padding: EdgeInsetsDirectional.all(m.space4),
        children: [
          SectionTitle(l.settingsAccount),
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(user?.email ?? l.accountGuest),
            subtitle: Text(
              user == null ? l.settingsNotSignedIn : l.settingsSignedIn,
            ),
            trailing: user == null
                ? TextButton(
                    onPressed: () => showSignInSheet(context),
                    child: Text(l.settingsSignIn),
                  )
                : TextButton(
                    onPressed: auth.signOut,
                    child: Text(l.settingsSignOut),
                  ),
          ),
          const Divider(),
          SectionTitle(l.settingsLearning),
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(l.settingsDailyGoal),
            trailing: DropdownButton<int>(
              icon: const PapoIcon(PapoIcons.chevronDown),
              value: profile.dailyMinutes,
              items: [
                for (final mins in StudyPlan.dailyMinuteOptions)
                  DropdownMenuItem(
                    value: mins,
                    child: Text(l.onbMinutes(mins)),
                  ),
              ],
              onChanged: (v) => ref
                  .read(profileControllerProvider.notifier)
                  .change((p) => p.copyWith(dailyMinutes: v)),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(l.settingsDailyLimit),
            subtitle: Text(l.settingsDailyLimitSub),
            trailing: DropdownButton<int?>(
              icon: const PapoIcon(PapoIcons.chevronDown),
              value: s.dailyLimitMinutes,
              items: [
                DropdownMenuItem(child: Text(l.settingsNoLimit)),
                for (final mins in const [20, 30, 45, 60])
                  DropdownMenuItem(
                    value: mins,
                    child: Text(l.onbMinutes(mins)),
                  ),
              ],
              onChanged: (v) => save(
                (x) => v == null
                    ? x.copyWith(clearLimit: true)
                    : x.copyWith(dailyLimitMinutes: v),
              ),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(l.settingsQuietHours),
            subtitle: Text(l.settingsQuietHoursSub),
          ),
          ToggleRow(
            title: l.streakVacation,
            subtitle: l.settingsVacationSub,
            value: s.vacationMode,
            onChanged: (v) => save((x) => x.copyWith(vacationMode: v)),
          ),
          const Divider(),
          SectionTitle(l.settingsNotifications),
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            title: Text(l.settingsReminderTime),
            subtitle: Text(
              s.reminderMinutes == null
                  ? l.settingsReminderNone
                  : TimeOfDay(
                      hour: s.reminderMinutes! ~/ 60,
                      minute: s.reminderMinutes! % 60,
                    ).format(context),
            ),
            trailing: TextButton(
              onPressed: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 18, minute: 0),
                );
                if (t == null) return;
                await save(
                  (x) => x.copyWith(reminderMinutes: t.hour * 60 + t.minute),
                  reschedule: true,
                );
                await ref.read(notificationServiceProvider).requestPermission();
              },
              child: Text(l.settingsChange),
            ),
          ),
          for (final (kind, label) in kinds)
            ToggleRow(
              title: label,
              value: s.notifications[kind] ?? false,
              onChanged: (v) => save(
                (x) => x.copyWith(notifications: {...x.notifications, kind: v}),
                reschedule: true,
              ),
            ),
          TextButton(
            onPressed: () async {
              await save(
                (x) => x.copyWith(
                  mutedUntil: DateTime.now().add(const Duration(days: 7)),
                ),
                reschedule: true,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l.settingsMutedWeek)));
              }
            },
            child: Text(l.settingsMuteWeek),
          ),
          const Divider(),
          SectionTitle(l.settingsLook),
          ToggleRow(
            title: l.settingsSound,
            value: s.soundOn,
            onChanged: (v) => save((x) => x.copyWith(soundOn: v)),
          ),
          ToggleRow(
            title: l.settingsHaptics,
            subtitle: l.settingsHapticsSub,
            value: s.hapticsOn,
            onChanged: (v) => save((x) => x.copyWith(hapticsOn: v)),
          ),
          ToggleRow(
            title: l.settingsFewerCelebrations,
            value: s.fewerCelebrations,
            onChanged: (v) => save((x) => x.copyWith(fewerCelebrations: v)),
          ),
          ToggleRow(
            title: l.settingsSpacing,
            subtitle: l.settingsSpacingSub,
            value: s.extraSpacing,
            onChanged: (v) => save((x) => x.copyWith(extraSpacing: v)),
          ),
          ToggleRow(
            title: l.settingsDarkMode,
            subtitle: l.settingsDarkModeSub,
            value: s.darkMode,
            onChanged: (v) => save((x) => x.copyWith(darkMode: v)),
          ),
          const Divider(),
          SectionTitle(l.settingsPrivacy),
          NavRow(
            icon: PapoIcons.shield,
            title: l.settingsPrivacyPolicy,
            onTap: () => launchUrl(privacyPage),
          ),
          // The admin door shows only when the server says this account
          // reviews teachers (ADR-0035).
          if (ref.watch(adminDoorProvider).value ?? false)
            NavRow(
              icon: PapoIcons.shield,
              title: l.adminTitle,
              onTap: () => context.push('/admin'),
            ),
          SizedBox(height: m.space3),
          // «مسح الحساب»: delete in 3 taps at most: this, confirm, done.
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.wrongInk),
            onPressed: () => _deleteAccount(context, ref),
            child: Text(l.settingsDeleteAccount),
          ),
          Text(
            l.settingsDeleteWeb,
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.settingsDeleteTitle),
        content: Text(l.settingsDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.shopNotNow),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.settingsDeleteConfirm),
          ),
        ],
      ),
    );
    if (!(ok ?? false)) return;
    final result = await ref.read(deleteEverythingProvider)();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l.settingsDeleted,
          Err(:final failure) => failureMessage(l, failure),
        }),
      ),
    );
    if (result is Ok<void>) context.go('/onboarding');
  }
}
