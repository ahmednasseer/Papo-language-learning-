import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/admin_service.dart';

final class AdminLoadError implements Exception {
  const new(this.failure);
  final AppFailure failure;
}

/// The Papo team approves or rejects teachers (ADR-0035). The server is the
/// gate; this only lists and decides.
class AdminViewModel extends AsyncNotifier<List<TeacherApplicationView>> {
  @override
  Future<List<TeacherApplicationView>> build() async =>
      switch (await ref.watch(adminServiceProvider).applications()) {
        Ok(:final value) => value,
        Err(:final failure) => throw AdminLoadError(failure),
      };

  Future<Result<void>> decide(
    String userId, {
    required bool approve,
    String note = '',
  }) async {
    final r = await ref
        .read(adminServiceProvider)
        .decide(userId, approve: approve, note: note);
    if (r is Ok<void>) ref.invalidateSelf();
    return r;
  }
}

final adminViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      AdminViewModel,
      List<TeacherApplicationView>
    >(AdminViewModel.new);

/// Whether to show the admin door in settings: only when the server says so.
class AdminDoor extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(adminServiceProvider).isAdmin();
}

final adminDoorProvider = AsyncNotifierProvider.autoDispose<AdminDoor, bool>(
  AdminDoor.new,
);
