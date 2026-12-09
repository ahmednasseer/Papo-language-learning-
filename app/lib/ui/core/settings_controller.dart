import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/settings_repository.dart';

/// App-wide settings. Screens read it; only this notifier writes it.
class SettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final result = await ref.watch(settingsRepositoryProvider).settings();
    final settings = switch (result) {
      Ok(:final value) => value,
      // Settings are never worth blocking the app for: calm defaults.
      Err() => const AppSettings(),
    };
    ref.read(audioServiceProvider).muted = !settings.soundOn;
    return settings;
  }

  /// Returns false when the change could not be saved, so the screen can
  /// say so («أخطاء AppFailure») instead of silently showing a value that is
  /// not stored.
  Future<bool> change(AppSettings Function(AppSettings) edit) async {
    final next = edit(state.value ?? const AppSettings());
    final saved = await ref.read(settingsRepositoryProvider).saveSettings(next);
    if (saved is Err<void>) return false;
    ref.read(audioServiceProvider).muted = !next.soundOn;
    state = AsyncData(next);
    return true;
  }
}

/// «مسح الحساب»: server data first (and the processors behind it), then the
/// Firebase account, then everything on the device.
Future<Result<void>> deleteEverything(Ref ref) async {
  final server = await ref.read(syncServiceProvider).deleteMyData();
  if (server is Err<void>) return server;
  final auth = ref.read(authServiceProvider);
  if (auth.currentUser != null) {
    final r = await auth.deleteAccount();
    if (r is Err<void>) return r;
  }
  await ref.read(databaseProvider).wipeLearnerData();
  return const Ok(null);
}

final deleteEverythingProvider = Provider<Future<Result<void>> Function()>(
  (ref) =>
      () => deleteEverything(ref),
);

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );

/// The learner's onboarding answers.
class ProfileController extends AsyncNotifier<LearnerProfile> {
  @override
  Future<LearnerProfile> build() async {
    final result = await ref.watch(settingsRepositoryProvider).profile();
    return switch (result) {
      Ok(:final value) => value,
      Err() => const LearnerProfile(),
    };
  }

  Future<bool> change(LearnerProfile Function(LearnerProfile) edit) async {
    final next = edit(state.value ?? const LearnerProfile());
    final saved = await ref.read(settingsRepositoryProvider).saveProfile(next);
    if (saved is Err<void>) return false;
    state = AsyncData(next);
    return true;
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, LearnerProfile>(
      ProfileController.new,
    );
