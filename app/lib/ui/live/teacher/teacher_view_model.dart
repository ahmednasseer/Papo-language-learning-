import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/live_service.dart';

/// Why the teacher screen could not load.
final class TeacherLoadError implements Exception {
  const new(this.failure);
  final AppFailure failure;
}

/// The teacher journey (P13, «مفيش مسار مقطوع»): apply → wait for approval
/// → dashboard → create a class → enter the room → end the class.
class TeacherViewModel extends AsyncNotifier<TeacherState> {
  @override
  Future<TeacherState> build() async =>
      switch (await ref.watch(liveServiceProvider).teacherState()) {
        Ok(:final value) => value,
        Err(:final failure) => throw TeacherLoadError(failure),
      };

  Future<Result<void>> apply({
    required String name,
    required String levels,
    required String kinds,
    required String certificate,
  }) async {
    final r = await ref
        .read(liveServiceProvider)
        .applyAsTeacher(
          name: name,
          levels: levels,
          kinds: kinds,
          certificate: certificate,
        );
    if (r is Ok<void>) {
      state = AsyncData(
        TeacherState(status: TeacherStatus.pending, name: name),
      );
    }
    return r;
  }

  void refresh() => ref.invalidateSelf();

  Future<Result<LiveClass>> createClass(NewClass c) async {
    final r = await ref.read(liveServiceProvider).createClass(c);
    if (r is Ok<LiveClass>) ref.invalidateSelf();
    return r;
  }

  /// The room opens 10 minutes before the class and closes an hour after
  /// it starts (the server checks the same window).
  bool roomOpen(LiveClass c) {
    final now = ref.read(clockProvider).now();
    return !now.isBefore(c.startsAt.subtract(const Duration(minutes: 10))) &&
        now.isBefore(c.startsAt.add(const Duration(minutes: 60)));
  }
}

final teacherViewModelProvider =
    AsyncNotifierProvider.autoDispose<TeacherViewModel, TeacherState>(
      TeacherViewModel.new,
    );
